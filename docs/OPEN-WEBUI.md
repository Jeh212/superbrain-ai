# docs/OPEN-WEBUI.md

Open WebUI **v0.13.5** em Docker Compose, reutilizando o Ollama do host.

- Compose: `infrastructure/docker/docker-compose.yml`
- Dados persistentes: `infrastructure/docker/open-webui-data/` (bind mount; git-ignored)
- Escuta: **`127.0.0.1:3080`** (loopback — sem exposição na LAN/internet)
- Rede: `network_mode: host` + `HOST=127.0.0.1` → alcança Ollama em `127.0.0.1:11434` sem alterar o serviço ollama
- Segredo: `WEBUI_SECRET_KEY` no `.env` (não versionado)

## Primeiro acesso / criar admin
O container escuta em loopback **no servidor**. Para abrir de outro dispositivo, use SSH tunnel ou `tailscale serve` (ver `docs/TAILSCALE.md`).

1. Abra a interface:
   - No próprio servidor: `http://127.0.0.1:3080`
   - Do Mac via túnel SSH: `ssh -L 3080:127.0.0.1:3080 superbrain@<magicdns>` e abra `http://127.0.0.1:3080` no Mac.
2. A **primeira conta criada vira admin**. Crie-a.
3. **Desligue o auto-registro** depois:
   ```bash
   cd ~/superbrain-ai-lab
   sed -i 's/^ENABLE_SIGNUP=true/ENABLE_SIGNUP=false/' .env
   docker compose -f infrastructure/docker/docker-compose.yml --env-file .env up -d
   ```

## Operação
```bash
cd ~/superbrain-ai-lab
C="docker compose -f infrastructure/docker/docker-compose.yml --env-file .env"
$C up -d          # iniciar
$C down           # parar (mantém dados no bind mount)
$C logs -f        # logs
$C ps             # status
$C pull && $C up -d   # atualizar imagem (ver nota de versão abaixo)
```

## Atualizar de versão
A imagem está **fixada** em `:v0.13.5`. Para atualizar:
1. Faça backup (`scripts/backup.sh`).
2. Edite a tag em `infrastructure/docker/docker-compose.yml`.
3. `docker compose ... pull && docker compose ... up -d`.
4. Valide `/health` e o histórico de conversas.

## Adicionar modelos
Os modelos vêm do Ollama do host: `ollama pull <modelo>` → aparecem no seletor do Open WebUI automaticamente.

## Recuperar dados
Todo o estado (usuários, conversas, knowledge bases, configs) está em `infrastructure/docker/open-webui-data/`. Restaurar = parar o container, repor o diretório a partir do backup, subir de novo (ver `docs/BACKUP-RESTORE.md`).

## Acesso remoto
Ver `docs/TAILSCALE.md` — rota `tailscale serve` **tailnet-only** dedicada (nunca Funnel).
