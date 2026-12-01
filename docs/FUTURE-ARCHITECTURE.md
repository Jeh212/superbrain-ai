# docs/FUTURE-ARCHITECTURE.md — Superbrain AI Gateway (evolução futura)

**Não implementar automaticamente.** Documento de evolução, a decidir depois de validar a infra básica e
aproveitar os resultados de `benchmarks/` e `evaluations/`.

## Objetivo
Um gateway próprio (NestJS) que roteia por complexidade/capacidade entre modelos locais (Ollama) e cloud
(Kimi), com structured outputs, tool calling, RAG, evals contínuas, versionamento de prompt/KB e observabilidade.

## Stack proposta
NestJS · TypeScript · Zod · PostgreSQL · Redis · BullMQ · Ollama · Kimi API · Qdrant (se necessário) ·
Sentry/OpenTelemetry.

## Módulos
```mermaid
flowchart LR
  client --> gw[API Gateway NestJS]
  gw --> router[Model Router]
  router --> mr[Model Registry]
  router --> pr[Provider Registry]
  gw --> prompt[Prompt Registry]
  gw --> intent[Intent Registry]
  gw --> know[Knowledge/Retrieval Service]
  know --> qdrant[(Qdrant)]
  gw --> eval[Evaluation Service] --> worker[Eval Worker]
  gw --> usage[Usage/Cost Tracking]
  gw --> audit[Audit Log]
  gw --> hitl[Human Review]
  router --> ollama[(Ollama local)]
  router --> kimi[(Kimi cloud)]
```

## Capacidades alvo
Roteamento por complexidade · seleção por capacidade · fallback local controlado · structured outputs ·
tool calling · continuous evaluations · prompt/KB versioning · model comparison · human-in-the-loop ·
observabilidade.

## Princípios de decisão (trade-offs)
- Só introduzir Qdrant/Postgres/Redis quando o RAG nativo do Open WebUI ou os evals locais não bastarem.
- Roteamento cloud sempre **opt-in** e auditado (custo/privacidade).
- Reusar os números reais de `BENCHMARK-REPORT.md` para as regras do Model Router.
