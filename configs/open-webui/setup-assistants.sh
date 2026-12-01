#!/usr/bin/env bash
# Cria os 4 assistentes (model presets) no Open WebUI via API, usando os system prompts de prompts/.
# Precisa de uma API key da SUA conta admin:
#   Open WebUI -> Settings -> Account -> API Keys -> Create.  Guarde sem passar pelo histórico:
#     cd ~/superbrain-ai-lab && read -rsp 'OW API key: ' K && echo "OW_API_KEY=$K" >> .env && unset K
# Uso: configs/open-webui/setup-assistants.sh
set -uo pipefail
LAB="$(cd "$(dirname "$0")/../.." && pwd)"
set -a; [ -f "$LAB/.env" ] && . "$LAB/.env"; set +a
: "${OW_API_KEY:?defina OW_API_KEY no .env (ver cabeçalho)}"
BASE="${OW_BASE:-https://superbrain-ai.tailc1c531.ts.net}"
A=(-sS -H "Authorization: Bearer $OW_API_KEY" -H 'content-type: application/json')

# id | nome | base_model | arquivo de prompt
ASSIST=(
  "superbrain-ai-tutor|AI Engineering Tutor|deepseek-r1:8b|$LAB/prompts/ai-tutor.md"
  "superbrain-sw-engineer|Senior Software Engineer|qwen2.5-coder:7b|$LAB/prompts/software-engineer.md"
  "superbrain-sysdesign|System Design Mentor|deepseek-r1:8b|$LAB/prompts/system-design-mentor.md"
  "superbrain-code-reviewer|Code Reviewer|qwen2.5-coder:7b|$LAB/prompts/code-reviewer.md"
)

# extrai só o corpo do system prompt (após a linha "## System prompt")
sysprompt(){ awk 'f{print} /^## System prompt/{f=1}' "$1" | sed '/^$/{1d}'; }

for row in "${ASSIST[@]}"; do
  IFS='|' read -r id name base file <<< "$row"
  sp="$(sysprompt "$file")"
  payload=$(jq -n --arg id "$id" --arg name "$name" --arg base "$base" --arg sp "$sp" \
    '{id:$id, base_model_id:$base, name:$name, meta:{description:$name, capabilities:{}}, params:{system:$sp}}')
  code=$(curl "${A[@]}" -o /tmp/ow-resp.json -w '%{http_code}' -X POST "$BASE/api/v1/models/create" -d "$payload")
  if [ "$code" = 200 ]; then echo "✓ criado: $name ($base)";
  else echo "✗ $name -> HTTP $code: $(head -c 200 /tmp/ow-resp.json)"; fi
done
echo "Pronto. Confira em Open WebUI -> Workspace -> Models."
