#!/usr/bin/env bash
# Testa a API local do Ollama (nativa + OpenAI-compat). Uso: scripts/api-test.sh [modelo]
set -uo pipefail
B="${OLLAMA_BASE:-http://127.0.0.1:11434}"
M="${1:-qwen2.5-coder:7b}"   # modelo sem 'thinking' p/ ver a resposta direta
EMB="nomic-embed-text"
pass(){ printf '  \033[32m✓\033[0m %s\n' "$1"; }
fail(){ printf '  \033[31m✗\033[0m %s\n' "$1"; }
code(){ curl -s -o /dev/null -w '%{http_code}' "$@"; }

echo "Ollama API @ $B  (modelo: $M)"

[ "$(code $B/api/version)" = 200 ] && pass "GET  /api/version $(curl -s $B/api/version | jq -r .version)" || fail "/api/version"
[ "$(code $B/api/tags)" = 200 ] && pass "GET  /api/tags ($(curl -s $B/api/tags | jq '.models|length') modelos)" || fail "/api/tags"
[ "$(code $B/v1/models)" = 200 ] && pass "GET  /v1/models (OpenAI-compat)" || fail "/v1/models"

echo "  POST /api/generate ..."
curl -s $B/api/generate -d "$(jq -n --arg m "$M" '{model:$m,prompt:"Diga apenas: pong",stream:false,options:{num_predict:32}}')" \
  | jq -r '"  → "+(.response|gsub("\n";" "))' 2>/dev/null || fail "/api/generate"

echo "  POST /api/chat ..."
curl -s $B/api/chat -d "$(jq -n --arg m "$M" '{model:$m,messages:[{role:"user",content:"Responda com uma palavra: cor do céu?"}],stream:false,options:{num_predict:32}}')" \
  | jq -r '"  → "+(.message.content|gsub("\n";" "))' 2>/dev/null || fail "/api/chat"

echo "  POST /v1/chat/completions (OpenAI-compat) ..."
curl -s $B/v1/chat/completions -H 'content-type: application/json' \
  -d "$(jq -n --arg m "$M" '{model:$m,messages:[{role:"user",content:"say pong"}],max_tokens:8}')" \
  | jq -r '"  → "+(.choices[0].message.content|gsub("\n";" "))' 2>/dev/null || fail "/v1/chat/completions"

echo "  POST /api/embed ($EMB) ..."
dim=$(curl -s $B/api/embed -d "$(jq -n --arg m "$EMB" '{model:$m,input:"teste de embedding"}')" | jq '.embeddings[0]|length' 2>/dev/null)
[ -n "$dim" ] && [ "$dim" != "null" ] && pass "/api/embed (dim=$dim)" || fail "/api/embed"
echo "Done."
