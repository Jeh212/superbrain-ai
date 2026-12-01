# docs/EVALUATIONS.md — AI Engineering Evaluation Lab

Laboratório simples para aplicar conceitos de avaliação (determinística + revisão humana).

## Estrutura
- `evaluations/datasets/eval-v1.json` — ~20 casos, 8 categorias (programming, technical_explanation,
  system_design, rag_retrieval, groundedness, structured_output, hallucination, insufficient_context).
- `evaluations/scripts/run-evals.ts` — runner TypeScript.
- `evaluations/results/` — saídas por execução (git-ignored).

## Cada caso tem
`id`, `category`, `input`, `expected_behavior`, `checks` (determinísticos), `forbidden_claims`,
`rubric` (revisão humana) e `source_documents` (para RAG/groundedness).

## Checks determinísticos
- `contains_all` / `contains_any` / `contains_none` (case/acentos-insensível)
- `json_valid` — a saída contém JSON parseável
- `json_schema` — validação Zod (`name_age`, `skills_array`, `intent`)
- `forbidden_claims` — frases que **não** podem aparecer

Critérios subjetivos **não** são pontuados automaticamente (não tratamos outro LLM como juiz confiável
nesta fase). Ficam marcados como `HUMAN` para revisão.

## Rodar
```bash
cd evaluations/scripts && npm install
MODEL=qwen2.5-coder:7b npx tsx run-evals.ts
MODEL=deepseek-r1:8b   npx tsx run-evals.ts   # comparar
```
Cada execução grava um JSON com: modelo, base_url, timestamps, latência por caso, pass/fail e saída (trunc).

## Baseline reprodutível e comparação
Guarde o JSON de uma execução como baseline. Após mudar **modelo**, **prompt**, **documentos**,
**chunking**, **embeddings** ou **retrieval**, rode de novo e compare o `auto_pass_rate` e os casos que
mudaram de PASS↔FAIL. Metadados (modelo/dataset/config/timestamp) ficam no próprio arquivo.

## Baseline (2026-12-01)
`qwen2.5-coder:7b` · eval-v1 · **19/20** checks automáticos (0.95). O único FAIL (`sd-01`) foi falso-negativo
do check (exigia o termo em inglês; o modelo respondeu correto em PT) — corrigido no dataset. Casos `HUMAN`
(rubric) ficam para revisão manual dos outputs. JSON completo em `evaluations/results/`.

> Não é uma plataforma completa de evals (de propósito). É o núcleo reprodutível para os experimentos.
