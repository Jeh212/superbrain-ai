#!/usr/bin/env bash
# Gera benchmarks/BENCHMARK-REPORT.md a partir do JSONL mais recente (ou do arquivo passado).
# Só agrega números medidos. Qualidade (PT/EN, correção) fica como revisão humana dos outputs.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="$LAB/benchmarks/results"
JSONL="${1:-$(ls -t "$OUT_DIR"/bench-*.jsonl 2>/dev/null | head -1)}"
REPORT="$LAB/benchmarks/BENCHMARK-REPORT.md"
[ -f "$JSONL" ] || { echo "Sem JSONL em $OUT_DIR"; exit 1; }

# Resumo por modelo (fase warm) -> JSON array
SUM=$(jq -s '
  def avg(f): (map(f)|map(select(.!=null))) as $v | if ($v|length)>0 then ($v|add/length) else null end;
  group_by(.model) | map(
    (.[0].model) as $m |
    (map(select(.phase=="warm"))) as $w |
    (map(select(.phase=="cold"))) as $c |
    (map(select(.phase=="ctx8192"))) as $x |
    ($w | map(select(.task=="07_idempotency_payments_en"))) as $w07 |
    {
      model: $m,
      cold_load_ms: ($c|map(.load_ms)|map(select(.!=null))|if length>0 then .[0] else null end),
      gen_tps_avg: ($w|avg(.gen_tps)),
      prompt_tps_avg: ($w|avg(.prompt_tps)),
      ttft_ms_avg: ($w|avg(.ttft_ms)),
      total_ms_avg: ($w|avg(.total_ms)),
      vram_gib_max: ($w|map(.vram_gib)|map(select(.!=null))|if length>0 then max else null end),
      gpu_proc: ($w|map(.gpu_proc)|map(select(.!=null and .!=""))|if length>0 then .[0] else "n/a" end),
      ctx4096_gen_tps: ($w07|avg(.gen_tps)),
      ctx4096_vram: ($w07|map(.vram_gib)|map(select(.!=null))|if length>0 then max else null end),
      ctx8192_gen_tps: ($x|avg(.gen_tps)),
      ctx8192_vram: ($x|map(.vram_gib)|map(select(.!=null))|if length>0 then max else null end)
    }
  )' "$JSONL")

f2(){ [ "$1" = "null" ] && echo "n/a" || printf "%.1f" "$1"; }

{
echo "# BENCHMARK-REPORT.md — Superbrain AI Lab"
echo
echo "> Fonte: \`$(basename "$JSONL")\` · Gerado: $(date -Is)"
echo "> Hardware: Ryzen 5 2600X · RX 580 8 GiB (Vulkan) · 15 GiB RAM. Backend GPU: Vulkan/RADV."
echo "> Métricas vindas da API do Ollama (\`/api/generate\`). num_predict=512, temperature=0."
echo "> **Qualidade (PT/EN e correção) NÃO é pontuada automaticamente** — ver outputs em \`results/outputs/\` para revisão humana."
echo
echo "## Resumo por modelo (fase *warm*, contexto 4096)"
echo
echo "| Modelo | Gen tok/s (média) | Prompt tok/s | TTFT médio (ms) | Carga cold (ms) | VRAM pico (GiB) | Processor |"
echo "|---|---:|---:|---:|---:|---:|---|"
echo "$SUM" | jq -r '.[] | [.model,
   (.gen_tps_avg|if .==null then "n/a" else (.*10|round/10|tostring) end),
   (.prompt_tps_avg|if .==null then "n/a" else (.*10|round/10|tostring) end),
   (.ttft_ms_avg|if .==null then "n/a" else (.|round|tostring) end),
   (.cold_load_ms|if .==null then "n/a" else tostring end),
   (.vram_gib_max|if .==null then "n/a" else (.*100|round/100|tostring) end),
   .gpu_proc] | "| "+join(" | ")+" |"'
echo
echo "## Contexto 4096 vs 8192 (tarefa idempotency)"
echo
echo "| Modelo | 4096 gen tok/s | 4096 VRAM | 8192 gen tok/s | 8192 VRAM |"
echo "|---|---:|---:|---:|---:|"
echo "$SUM" | jq -r '.[] | [.model,
   (.ctx4096_gen_tps|if .==null then "n/a" else (.*10|round/10|tostring) end),
   (.ctx4096_vram|if .==null then "n/a" else (.*100|round/100|tostring) end),
   (.ctx8192_gen_tps|if .==null then "n/a" else (.*10|round/10|tostring) end),
   (.ctx8192_vram|if .==null then "n/a" else (.*100|round/100|tostring) end)] | "| "+join(" | ")+" |"'
echo
echo "## Vencedores (quantitativos, medidos)"
echo
echo "- **Mais rápido (geração tok/s):** $(echo "$SUM" | jq -r 'max_by(.gen_tps_avg // 0) | "\(.model) — \((.gen_tps_avg//0)*10|round/10) tok/s"')"
echo "- **Menor VRAM:** $(echo "$SUM" | jq -r 'map(select(.vram_gib_max!=null)) | min_by(.vram_gib_max) | "\(.model) — \(.vram_gib_max) GiB"')"
echo "- **Carga cold mais rápida:** $(echo "$SUM" | jq -r 'map(select(.cold_load_ms!=null)) | min_by(.cold_load_ms) | "\(.model) — \(.cold_load_ms) ms"')"
echo "- **Melhor prompt processing:** $(echo "$SUM" | jq -r 'map(select(.prompt_tps_avg!=null)) | max_by(.prompt_tps_avg) | "\(.model) — \((.prompt_tps_avg)*10|round/10) tok/s"')"
echo
echo "## Recomendações de uso (combinar com revisão de qualidade dos outputs)"
echo
echo "- **Programação / Code Reviewer:** \`qwen2.5-coder:7b\` (especializado em código) — confirmar qualidade nos outputs 02/03/04."
echo "- **Estudos / System Design / raciocínio:** \`deepseek-r1:8b\` (reasoning) — confirmar nos outputs 01/05/06/07."
echo "- **Generalista rápido:** \`qwen3:8b\`; **mais leve/rápido:** \`qwen3:4b\`."
echo "- \`qwen3-coder:30b\` **não** foi incluído: 18 GB não cabem em 8 GB de VRAM (offload CPU, lento)."
echo
echo "## Limitações"
echo "- Geração limitada a 512 tokens (num_predict) para runtime previsível."
echo "- Temperatura da GPU (\`edge\`) pode aparecer como n/a em baixa carga (sensor RX 580)."
echo "- Qualidade textual é subjetiva: avaliar manualmente os arquivos em \`results/outputs/\`."
} > "$REPORT"
echo "Relatório gerado: $REPORT"
