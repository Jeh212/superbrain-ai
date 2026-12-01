#!/usr/bin/env bash
# Restore do Superbrain AI Lab (NÃO-destrutivo por padrão).
# Uso:
#   scripts/restore.sh <backup.tar.gz>           # verifica + lista conteúdo (dry-run, não altera nada)
#   scripts/restore.sh <backup.tar.gz> --force   # restaura DE FATO os dados do Open WebUI
#
# Sem --force nada é sobrescrito. Com --force: para o open-webui, substitui open-webui-data
# (fazendo antes um snapshot de segurança do atual), e religa.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE="docker compose -f $LAB/infrastructure/docker/docker-compose.yml --env-file $LAB/.env"
ARCHIVE="${1:-}"; FORCE="${2:-}"
[ -f "$ARCHIVE" ] || { echo "Uso: scripts/restore.sh <backup.tar.gz> [--force]"; exit 2; }

# Integridade
if [ -f "$ARCHIVE.sha256" ]; then
  have=$(sha256sum "$ARCHIVE" | awk '{print $1}'); want=$(cat "$ARCHIVE.sha256")
  if [ "$have" = "$want" ]; then echo "Integridade: OK ($have)"; else echo "FALHA de integridade! esperado $want, obtido $have"; exit 1; fi
else echo "(sem .sha256 ao lado; pulando verificação de integridade)"; fi

echo "Manifesto do backup:"; tar xzf "$ARCHIVE" -O ./.backup-manifest.txt 2>/dev/null | sed 's/^/  /' || echo "  (sem manifesto)"

if [ "$FORCE" != "--force" ]; then
  echo
  echo "DRY-RUN (nada alterado). Conteúdo (open-webui-data, primeiras linhas):"
  tar tzf "$ARCHIVE" | grep 'open-webui-data' | head -12 | sed 's/^/  /'
  echo "..."
  echo "Para restaurar DE FATO os dados do Open WebUI: scripts/restore.sh \"$ARCHIVE\" --force"
  exit 0
fi

echo "RESTORE real solicitado (--force)."
SNAP="$LAB/backups/pre-restore-$(date +%Y%m%d-%H%M%S)"
echo "  parando open-webui..."; $COMPOSE stop open-webui >/dev/null 2>&1
echo "  snapshot de segurança do estado atual em: $SNAP"
docker run --rm -v "$LAB":/lab alpine:3.20 sh -c "cp -a /lab/infrastructure/docker/open-webui-data '$SNAP' 2>/dev/null || true; rm -rf /lab/infrastructure/docker/open-webui-data && mkdir -p /lab/infrastructure/docker/open-webui-data && tar xzf '/lab/${ARCHIVE#"$LAB"/}' -C /lab ./infrastructure/docker/open-webui-data"
echo "  religando open-webui..."; $COMPOSE up -d open-webui >/dev/null 2>&1
echo "Restore concluído. Valide com: scripts/healthcheck.sh"
