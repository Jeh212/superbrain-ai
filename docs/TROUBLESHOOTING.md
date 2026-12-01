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
