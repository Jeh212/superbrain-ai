#!/usr/bin/env bash
# Backup do Superbrain AI Lab.
# Inclui: dados do Open WebUI (conversas, KBs, usuários), estado do nó Tailscale,
# e todas as configs/prompts/docs/evals. NÃO inclui pesos de modelos (rebaixáveis).
#
# Uso:
#   scripts/backup.sh            # backup CONSISTENTE (para o open-webui, arquiva, religa)
#   scripts/backup.sh --hot      # arquiva com o container no ar (mais rápido, pode ser levemente inconsistente)
#
# Retenção: mantém os últimos $RETENTION backups (padrão 7). Nunca sobrescreve; só remove os mais antigos.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
BK="$LAB/backups"; mkdir -p "$BK"
COMPOSE="docker compose -f $LAB/infrastructure/docker/docker-compose.yml --env-file $LAB/.env"
RETENTION="${RETENTION:-7}"
MODE="${1:-cold}"
TS="$(date +%Y%m%d-%H%M%S)"
NAME="sblab-$TS"
ARCHIVE="$BK/$NAME.tar.gz"

echo "== Backup $TS (modo: ${MODE#--}) =="

# manifesto (versões reais no momento do backup)
MAN="$LAB/.backup-manifest.txt"
{
  echo "backup: $NAME"; echo "date: $(date -Is)"; echo "host: $(hostname)"
  echo "ollama: $(ollama --version 2>/dev/null | head -1)"
  echo "images:"; grep -E 'image:' "$LAB/infrastructure/docker/docker-compose.yml" | sed 's/^/  /'
  echo "models:"; ollama list 2>/dev/null | tail -n +2 | awk '{print "  "$1" "$3$4}'
} > "$MAN"

stop_needed=0
if [ "$MODE" != "--hot" ]; then
  if docker ps --filter name=superbrain-open-webui --format '{{.Names}}' | grep -q .; then
    echo "  parando open-webui para consistência..."; $COMPOSE stop open-webui >/dev/null 2>&1; stop_needed=1
  fi
fi

# Monta a lista apenas com caminhos existentes (evita erro do tar com arquivos ausentes).
CANDIDATES=(
  ./.backup-manifest.txt
  ./infrastructure/docker/open-webui-data
  ./infrastructure/docker/tailscale-data
  ./infrastructure/docker/docker-compose.yml
  ./infrastructure/docker/ollama-proxy.conf
  ./infrastructure/docker/tailscale-serve.json
  ./configs ./prompts ./docs ./evaluations
  ./benchmarks/prompts ./benchmarks/BENCHMARK-REPORT.md
  ./PROGRESS.md ./README.md ./INFRASTRUCTURE-AUDIT.md
  ./.env ./.env.example ./.gitignore
)
INCLUDE=(); for p in "${CANDIDATES[@]}"; do [ -e "$LAB/${p#./}" ] && INCLUDE+=("$p"); done

# Arquiva via container (root) para evitar problemas de permissão nos bind mounts.
docker run --rm -v "$LAB":/lab -w /lab alpine:3.20 \
  tar czf "/lab/backups/$NAME.tar.gz" "${INCLUDE[@]}"
rc=$?

if [ "$stop_needed" = "1" ]; then echo "  religando open-webui..."; $COMPOSE start open-webui >/dev/null 2>&1; fi
rm -f "$MAN"

[ $rc -eq 0 ] && [ -s "$ARCHIVE" ] || { echo "FALHA ao criar o arquivo"; exit 1; }

# Integridade
sha256sum "$ARCHIVE" | awk '{print $1}' > "$ARCHIVE.sha256"
SIZE=$(du -h "$ARCHIVE" | awk '{print $1}')
echo "  OK: $ARCHIVE ($SIZE)"
echo "  sha256: $(cat "$ARCHIVE.sha256")"

# Retenção
mapfile -t olds < <(ls -1t "$BK"/sblab-*.tar.gz 2>/dev/null | tail -n +$((RETENTION+1)))
for f in "${olds[@]:-}"; do [ -n "$f" ] && { rm -f "$f" "$f.sha256"; echo "  retenção: removido $(basename "$f")"; }; done
echo "== Concluído =="
