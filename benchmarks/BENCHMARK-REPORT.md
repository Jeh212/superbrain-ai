# BENCHMARK-REPORT.md — Superbrain AI Lab

> Fonte: `bench-20261201-152338.jsonl` · Gerado: 2026-12-01T15:37:29-04:00
> Hardware: Ryzen 5 2600X · RX 580 8 GiB (Vulkan) · 15 GiB RAM. Backend GPU: Vulkan/RADV.
> Métricas vindas da API do Ollama (`/api/generate`). num_predict=512, temperature=0.
> **Qualidade (PT/EN e correção) NÃO é pontuada automaticamente** — ver outputs em `results/outputs/` para revisão humana.

## Resumo por modelo (fase *warm*, contexto 4096)

| Modelo | Gen tok/s (média) | Prompt tok/s | TTFT médio (ms) | Carga cold (ms) | VRAM pico (GiB) | Processor |
|---|---:|---:|---:|---:|---:|---|
| deepseek-r1:8b | 22.2 | 107.4 | 718 | 21886 | 5.23 | 5.6 GB 100% GPU 4096 4 minutes from now |
| qwen2.5-coder:7b | 24.2 | 143.9 | 717 | 15603 | 4.45 | 4.7 GB 100% GPU 4096 4 minutes from now |
| qwen3:4b | 38.8 | 192.5 | 429 | 19651 | 3.01 | 3.2 GB 100% GPU 4096 4 minutes from now |
| qwen3:8b | 22.1 | 107.4 | 776 | 28399 | 5.23 | 5.6 GB 100% GPU 4096 4 minutes from now |

## Contexto 4096 vs 8192 (tarefa idempotency)

| Modelo | 4096 gen tok/s | 4096 VRAM | 8192 gen tok/s | 8192 VRAM |
|---|---:|---:|---:|---:|
| deepseek-r1:8b | 22.1 | 5.23 | 22 | 5.79 |
| qwen2.5-coder:7b | 23.7 | 4.45 | 23.6 | 4.8 |
| qwen3:4b | 38.8 | 3 | 38.8 | 3.64 |
| qwen3:8b | 22.1 | 5.23 | 22.1 | 5.79 |

## Vencedores (quantitativos, medidos)

- **Mais rápido (geração tok/s):** qwen3:4b — 38.8 tok/s
- **Menor VRAM:** qwen3:4b — 3.006 GiB
- **Carga cold mais rápida:** qwen2.5-coder:7b — 15603 ms
- **Melhor prompt processing:** qwen3:4b — 192.5 tok/s

## Recomendações de uso (combinar com revisão de qualidade dos outputs)

- **Programação / Code Reviewer:** `qwen2.5-coder:7b` (especializado em código) — confirmar qualidade nos outputs 02/03/04.
- **Estudos / System Design / raciocínio:** `deepseek-r1:8b` (reasoning) — confirmar nos outputs 01/05/06/07.
- **Generalista rápido:** `qwen3:8b`; **mais leve/rápido:** `qwen3:4b`.
- `qwen3-coder:30b` **não** foi incluído: 18 GB não cabem em 8 GB de VRAM (offload CPU, lento).

## Limitações
- Geração limitada a 512 tokens (num_predict) para runtime previsível.
- Temperatura da GPU (`edge`) pode aparecer como n/a em baixa carga (sensor RX 580).
- Qualidade textual é subjetiva: avaliar manualmente os arquivos em `results/outputs/`.
