#!/usr/bin/env bash
# Superbrain AI Lab — benchmark reproduzível de modelos Ollama.
# Coleta métricas REAIS da API do Ollama (/api/generate, stream=false) + VRAM/temperatura.
# Não inventa números: tudo vem da resposta da API e do sysfs/sensors.
#
# Uso:  scripts/benchmark.sh ["modelo1 modelo2 ..."]
# Saída: benchmarks/results/bench-<ts>.jsonl  e  outputs/<modelo>__<task>.txt
set -uo pipefail

LAB="$(cd "$(dirname "$0")/.." && pwd)"
PROMPT_DIR="$LAB/benchmarks/prompts"
OUT_DIR="$LAB/benchmarks/results"
OUTPUTS="$OUT_DIR/outputs"
mkdir -p "$OUTPUTS"
TS="$(date +%Y%m%d-%H%M%S)"
JSONL="$OUT_DIR/bench-$TS.jsonl"
API="http://127.0.0.1:11434/api/generate"

MODELS="${1:-qwen2.5-coder:7b deepseek-r1:8b qwen3:8b qwen3:4b}"
NUM_PREDICT=512
WARMUP_PROMPT="Responda apenas: OK."

vram_used_gib(){ awk '{printf "%.3f",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_used 2>/dev/null || echo "null"; }
cpu_temp_c(){ sensors k10temp-pci-00c3 2>/dev/null | awk '/Tctl/{gsub(/[+°C]/,"",$2);print $2;exit}'; }
gpu_temp_c(){ sensors amdgpu-pci-2900 2>/dev/null | awk '/edge/{v=$2;gsub(/[+°C]/,"",v); if(v ~ /^[0-9.]+$/){print v;exit}}'; }
gpu_proc_raw(){ local m="$1"; ollama ps 2>/dev/null | awk -v m="$m" '$1==m{$1="";$2="";print;exit}' | sed 's/^ *//;s/ *$//'; }

# Uma execução -> acrescenta 1 linha JSON ao JSONL. Salva o texto de saída se $6 != "".
run(){
  local model="$1" phase="$2" task="$3" lang="$4" ctx="$5" prompt="$6" savefile="${7:-}"
  local t0 resp body
  t0=$(date +%s.%N)
  resp=$(curl -sS "$API" -d "$(jq -n --arg m "$model" --arg p "$prompt" --argjson ctx "$ctx" --argjson np "$NUM_PREDICT" \
          '{model:$m,prompt:$p,stream:false,keep_alive:"5m",options:{num_ctx:$ctx,num_predict:$np,temperature:0}}')" 2>/dev/null)
  local wall; wall=$(awk -v a="$t0" -v b="$(date +%s.%N)" 'BEGIN{printf "%.3f",b-a}')
  # extrai texto e salva
  body=$(printf '%s' "$resp" | jq -r '.response // ""' 2>/dev/null)
  [ -n "$savefile" ] && printf '%s' "$body" > "$OUTPUTS/$savefile"
  local vram; vram=$(vram_used_gib); local ct; ct=$(cpu_temp_c); local gt; gt=$(gpu_temp_c)
  local proc; proc=$(gpu_proc_raw "$model")
  # métricas derivadas (durations em ns -> ms; tps em tokens/s)
  printf '%s' "$resp" | jq -c \
    --arg model "$model" --arg phase "$phase" --arg task "$task" --arg lang "$lang" \
    --argjson ctx "$ctx" --arg wall "$wall" --arg vram "${vram:-null}" \
    --arg ct "${ct:-}" --arg gt "${gt:-}" --arg proc "${proc:-}" '
    {
      model:$model, phase:$phase, task:$task, lang:$lang, num_ctx:$ctx,
      wall_s:($wall|tonumber),
      load_ms:       ((.load_duration // 0)/1e6       | floor),
      prompt_tokens: (.prompt_eval_count // 0),
      prompt_ms:     ((.prompt_eval_duration // 0)/1e6 | floor),
      prompt_tps:    (if (.prompt_eval_duration // 0) > 0 then (.prompt_eval_count / (.prompt_eval_duration/1e9)) else null end),
      ttft_ms:       (((.load_duration // 0)+(.prompt_eval_duration // 0))/1e6 | floor),
      gen_tokens:    (.eval_count // 0),
      gen_ms:        ((.eval_duration // 0)/1e6 | floor),
      gen_tps:       (if (.eval_duration // 0) > 0 then (.eval_count / (.eval_duration/1e9)) else null end),
      total_ms:      ((.total_duration // 0)/1e6 | floor),
      vram_gib:      ($vram|tonumber? // null),
      cpu_temp_c:    ($ct|tonumber? // null),
      gpu_temp_c:    ($gt|tonumber? // null),
      gpu_proc:      $proc,
      error:         (.error // null)
    }' >> "$JSONL" 2>/dev/null || echo "{\"model\":\"$model\",\"phase\":\"$phase\",\"task\":\"$task\",\"error\":\"parse_or_request_failed\"}" >> "$JSONL"
}

echo "== Benchmark $TS =="
echo "Modelos: $MODELS"
echo "Saída: $JSONL"
for model in $MODELS; do
  echo "--- $model ---"
  # garante COLD: descarrega todos os modelos da lista
  for m in $MODELS; do ollama stop "$m" >/dev/null 2>&1; done
  sleep 2
  echo "  [cold] load..."
  run "$model" cold warmup xx 4096 "$WARMUP_PROMPT" ""
  # WARM: 8 tarefas, ctx 4096
  for pf in "$PROMPT_DIR"/*.txt; do
    base="$(basename "$pf" .txt)"
    lang="en"; [[ "$base" == *_pt ]] && lang="pt"
    echo "  [warm 4096] $base"
    run "$model" warm "$base" "$lang" 4096 "$(cat "$pf")" "${model//[:\/]/_}__${base}.txt"
  done
  # CONTEXTO: 1 tarefa representativa em 4096 vs 8192
  rep="$PROMPT_DIR/07_idempotency_payments_en.txt"
  echo "  [ctx 8192] 07_idempotency"
  run "$model" ctx8192 07_idempotency_payments_en en 8192 "$(cat "$rep")" ""
done
echo "== Concluído: $JSONL =="
echo "BENCH_DONE $JSONL"
