#!/usr/bin/env bash
# Logs do Superbrain AI Lab.
# Uso:
#   scripts/logs.sh                 # últimas linhas de todos os containers do lab
#   scripts/logs.sh -f              # segue (tail -f) todos
#   scripts/logs.sh open-webui -f   # um serviço específico (open-webui|tailscale|ollama-proxy)
#   scripts/logs.sh ollama          # journal do serviço ollama do host
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
COMPOSE="docker compose -f $LAB/infrastructure/docker/docker-compose.yml --env-file $LAB/.env"

svc="${1:-}"; shift || true
case "$svc" in
  ollama)
    echo "== journal do serviço ollama (host) =="
    journalctl -u ollama --no-pager -n 100 "$@" 2>/dev/null || echo "(sem permissão para journal; use: ! sudo journalctl -u ollama -f)"
    ;;
  ""|-f|--follow)
    $COMPOSE logs --tail=80 ${svc:+$svc} "$@"
    ;;
  open-webui|tailscale|ollama-proxy)
    $COMPOSE logs --tail=120 "$svc" "$@"
    ;;
  *)
    echo "serviço desconhecido: $svc  (use: open-webui | tailscale | ollama-proxy | ollama)"; exit 2
    ;;
esac
