# docs/TROUBLESHOOTING.md

## Diagnóstico rápido
```bash
scripts/status.sh        # panorama geral
scripts/healthcheck.sh   # exit != 0 se algo obrigatório caiu
scripts/logs.sh open-webui
```

## Open WebUI não abre pela URL tailnet
- Dispositivo está na tailnet? (app Tailscale conectado). `tailscale status` deve listar `superbrain-ai`.
- Sidecar ok? `docker inspect -f '{{.State.Health.Status}}' superbrain-ai-ts`.
- Nó registrado? `docker exec superbrain-ai-ts tailscale status`.
- Recriar: `docker compose -f infrastructure/docker/docker-compose.yml --env-file .env up -d`.

## "Not authenticated" / não vê modelos
- Precisa logar (auth ligada). Após login, os modelos do Ollama aparecem no seletor.
- Cadeia Ollama: `docker exec superbrain-ollama-proxy wget -qO- http://127.0.0.1:11435/api/version`.

## Ollama responde 403
- Esperado para `Host` != loopback. O `ollama-proxy` reescreve `Host: localhost`. Se falhar, ver
  `infrastructure/docker/ollama-proxy.conf` e `docs/ARCHITECTURE.md`.

## "No models available" / seletor vazio
O Open WebUI **persiste** a URL do Ollama no banco (`webui.db`, tabela `config`, chave `ollama.base_urls`)
e passa a **ignorar** a env var depois disso. Se a URL salva estiver errada (ex.: `:11434` em vez do
proxy `:11435`), não aparece modelo. Sintoma nos logs: `Cannot connect to host 127.0.0.1:11434`.
Correção (com o container parado):
```bash
C="docker compose -f infrastructure/docker/docker-compose.yml --env-file .env"
$C stop open-webui
docker run --rm --entrypoint python3 -v "$PWD/infrastructure/docker/open-webui-data":/data \
  ghcr.io/open-webui/open-webui:v0.13.5 -c "
import sqlite3,json; c=sqlite3.connect('/data/webui.db')
c.execute('update config set value=? where key=?',(json.dumps(['http://127.0.0.1:11435']),'ollama.base_urls'))
c.execute('update config set value=? where key=?',(json.dumps('http://127.0.0.1:11435'),'rag.ollama.base_url'))
c.execute('update config set value=? where key=?',(json.dumps(False),'openai.enable'))
c.commit()"
$C up -d open-webui
```
Ou pela UI: **Admin → Settings → Connections → Ollama API** = `http://127.0.0.1:11435`.

## Resposta vem como JSON de tool call (ex.: {"name":"create_calendar_event",...})
O Open WebUI v0.13.5 traz **calendar** e **automations** ligados por padrão, que injetam ferramentas
nativas no contexto. Modelos locais não fazem tool-calling nativo confiável → o modelo "responde" com a
chamada da ferramenta e o JSON vaza como texto. Desligue:
```bash
C="docker compose -f infrastructure/docker/docker-compose.yml --env-file .env"
$C stop open-webui
docker run --rm --entrypoint python3 -v "$PWD/infrastructure/docker/open-webui-data":/data \
  ghcr.io/open-webui/open-webui:v0.13.5 -c "
import sqlite3,json; c=sqlite3.connect('/data/webui.db')
for k in ['calendar.enable','automations.enable','automations.webhooks.enable']:
    c.execute('update config set value=? where key=?',(json.dumps(False),k))
c.commit()"
$C up -d open-webui
```
(ou **Admin → Settings** desligar Calendar/Automations). Para fluxos agênticos, prefira um modelo cloud.

## Modelo lento / usando CPU
- `ollama ps` → coluna PROCESSOR. Se não for `100% GPU`, o modelo pode não caber em 8 GiB (ex.: 30b).
- VRAM: `awk '{printf "%.2f GiB\n",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_used`.
- Use modelos ≤ 8B em Q4. Um modelo generativo por vez.

## Resposta vazia em modelo "thinking" (qwen3/deepseek-r1)
- Com `num_predict` baixo, o modelo gasta tudo no raciocínio (campo `thinking`), deixando `response` vazio.
  Aumente `num_predict` ou use `qwen2.5-coder:7b` para saídas diretas.

## Sidecar não autentica (TS_AUTHKEY)
- Key expirada/single-use já consumida: gere nova em login.tailscale.com e atualize `.env`; o estado do nó
  persiste em `tailscale-data/` (reauth só se o estado sumir).

## Container reiniciando
- `scripts/logs.sh <svc>`; `docker inspect <container> --format '{{json .State.Health}}'`.
- Última opção: restaurar dados do último backup (`scripts/restore.sh ... --force`).

## OOM / swap alto
- 15 GiB de RAM: evite carregar 30b + embeddings juntos. `OLLAMA_MAX_LOADED_MODELS=1`.
