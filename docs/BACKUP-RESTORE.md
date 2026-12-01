# docs/BACKUP-RESTORE.md

## O que é salvo
`scripts/backup.sh` gera `backups/sblab-<ts>.tar.gz` (+ `.sha256`) contendo:
- **Dados do Open WebUI** (`open-webui-data/`): usuários, conversas, knowledge bases, uploads, configs.
- **Estado do nó Tailscale** (`tailscale-data/`).
- Configs do stack (compose, nginx, serve json), `prompts/`, `docs/`, `evaluations/`, `benchmarks/prompts`, `BENCHMARK-REPORT.md`, `PROGRESS.md`, `README.md`, `INFRASTRUCTURE-AUDIT.md`, `.env`.
- Manifesto com versões (Ollama, imagens, modelos) no momento do backup.

**Não inclui pesos de modelos** (rebaixáveis com `ollama pull`). Lista no manifesto para re-download.

> ⚠️ O tarball inclui o `.env` (segredos: `WEBUI_SECRET_KEY`, `TS_AUTHKEY`). Mantenha `backups/` privado (já é git-ignored). Não suba para serviços externos sem criptografar.

## Fazer backup
```bash
scripts/backup.sh          # CONSISTENTE: para o open-webui, arquiva, religa (recomendado)
scripts/backup.sh --hot    # com o container no ar (mais rápido; pode ser levemente inconsistente)
```
Integridade: sha256 gravado ao lado. Retenção: mantém os últimos `$RETENTION` (padrão 7); remove só os mais antigos, nunca sobrescreve.

## Restaurar (não-destrutivo por padrão)
```bash
scripts/restore.sh backups/sblab-<ts>.tar.gz           # verifica integridade + dry-run (não altera nada)
scripts/restore.sh backups/sblab-<ts>.tar.gz --force   # restaura DE FATO os dados do Open WebUI
```
Com `--force`: para o open-webui, faz um **snapshot de segurança** do estado atual em `backups/pre-restore-<ts>`, substitui `open-webui-data` pelo backup e religa. Depois valide com `scripts/healthcheck.sh`.

## Recuperação por cenário
| Cenário | Ação |
|---|---|
| Falha do container | `docker compose ... up -d`; dados persistem no bind mount. |
| Falha do runtime Ollama | `! sudo systemctl restart ollama`; modelos continuam em disco. |
| Atualização incompatível do Open WebUI | voltar a tag anterior no compose + `restore.sh ... --force` do último backup. |
| Perda de configuração | restaurar configs do tarball. |
| Reinicialização inesperada | tudo sobe sozinho (Ollama = systemd; containers = `restart: unless-stopped`). |

## Agendamento (opcional)
```bash
# backup diário às 3h (crontab do usuário)
0 3 * * * /home/superbrain/superbrain-ai-lab/scripts/backup.sh >> /home/superbrain/superbrain-ai-lab/logs/backup.log 2>&1
```
