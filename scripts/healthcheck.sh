#!/usr/bin/env bash
# Healthcheck do Superbrain AI Lab. Exit code != 0 se algum serviço OBRIGATÓRIO estiver down.
# Uso: scripts/healthcheck.sh [--quiet]
set -uo pipefail
QUIET="${1:-}"
fail=0
ok(){   [ "$QUIET" = "--quiet" ] || printf '  \033[32m✓\033[0m %s\n' "$1"; }
bad(){  printf '  \033[31m✗\033[0m %s\n' "$1"; fail=$((fail+1)); }
warn(){ [ "$QUIET" = "--quiet" ] || printf '  \033[33m!\033[0m %s\n' "$1"; }

[ "$QUIET" = "--quiet" ] || echo "Healthcheck $(date '+%F %T')"

# 1) Ollama API (obrigatório)
if curl -sf --max-time 5 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then ok "Ollama API (11434)"; else bad "Ollama API (11434) indisponível"; fi

# 2) Containers obrigatórios: running + (quando têm healthcheck) healthy
for c in superbrain-ai-ts superbrain-ollama-proxy superbrain-open-webui; do
  st=$(docker inspect -f '{{.State.Status}}' "$c" 2>/dev/null || echo missing)
  hs=$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$c" 2>/dev/null || echo none)
  if [ "$st" != "running" ]; then bad "$c: $st"
  elif [ "$hs" = "unhealthy" ]; then bad "$c: unhealthy"
  elif [ "$hs" = "starting" ]; then warn "$c: health starting"
  else ok "$c: running${hs:+ ($hs)}"; fi
done

# 3) Cadeia open-webui -> proxy -> Ollama (obrigatório)
if docker exec superbrain-ollama-proxy wget -qO- --timeout=6 http://127.0.0.1:11435/api/version >/dev/null 2>&1; then
  ok "Proxy -> Ollama (Host rewrite)"
else bad "Proxy -> Ollama falhou"; fi

# 4) Tailscale sidecar conectado (obrigatório)
if docker exec superbrain-ai-ts tailscale status --peers=false >/dev/null 2>&1; then ok "Tailscale sidecar conectado"; else bad "Tailscale sidecar desconectado"; fi

# 5) URL pública tailnet (informativo — pode falhar se este host não roteia p/ si mesmo)
if curl -sf --max-time 8 https://superbrain-ai.tailc1c531.ts.net/health >/dev/null 2>&1; then ok "URL tailnet /health"; else warn "URL tailnet /health inacessível deste host (não obrigatório)"; fi

[ "$QUIET" = "--quiet" ] || { echo; if [ "$fail" -eq 0 ]; then echo -e "\033[32mTUDO OK\033[0m"; else echo -e "\033[31m$fail verificação(ões) obrigatória(s) falhou(aram)\033[0m"; fi; }
exit $(( fail > 0 ? 1 : 0 ))
