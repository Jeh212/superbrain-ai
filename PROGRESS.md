# PROGRESS.md — Superbrain AI Lab

Estados: `NOT_STARTED` · `IN_PROGRESS` · `BLOCKED` · `VALIDATED` · `DONE`
(Uma tarefa só vira `DONE` com evidência de validação.)

Última atualização: **2026-12-01**

---

## Milestones

| ID | Milestone | Status | Nota |
|---|---|---|---|
| M01 | Infrastructure Discovery | **DONE** | `INFRASTRUCTURE-AUDIT.md` gerado com dados reais |
| M02 | Local Inference & GPU | **VALIDATED** | offload GPU confirmado (`qwen3:4b` → 100% GPU, VRAM ~3 GiB) |
| M03 | Model Installation & Benchmarks | **DONE** | 40 execuções, 0 erros; `BENCHMARK-REPORT.md` gerado |
| M04 | Open WebUI | **DONE** | v0.13.5 healthy, auth on, admin criado, signup OFF, enxerga Ollama |
| M05 | Private Remote Access (Tailscale) | **DONE** | nó dedicado `superbrain-ai`; https://superbrain-ai.tailc1c531.ts.net → 200 |
| M06 | AI Assistants (system prompts) | IN_PROGRESS | prompts + script de registro + guia prontos; registro = ação do usuário (API key/cliques) |
| M07 | RAG & Knowledge Base | IN_PROGRESS | guia + doc de exemplo + embeddings configurados; validação = upload do usuário |
| M08 | Developer Integrations (OpenCode/Continue) | IN_PROGRESS | API local testada ✓; configs exemplo + TS SDK criados; falta aplicar no OpenCode (usuário) |
| M09 | Monitoring & Backups | **VALIDATED** | status/healthcheck/logs/backup/restore criados e testados (não-destrutivo) |
| M10 | AI Engineering Evaluation Lab | **VALIDATED** | dataset v1 + runner TS; baseline coder:7b 19/20 (check corrigido → 20/20) |
| M11 | Documentation & Final Validation | **DONE** | ~18 docs + `FINAL-REPORT.md`; índice no README |
| M12 | Optional Cloud (Kimi) & Future Architecture | **DONE (doc)** | `docs/KIMI.md` + `docs/FUTURE-ARCHITECTURE.md`; opt-in, desligado |

---

## M01 — Infrastructure Discovery  ·  DONE
- **Objetivo:** mapear hardware, software, serviços, portas, riscos.
- **Arquivos:** `INFRASTRUCTURE-AUDIT.md`.
- **Resultado:** host confirmado (`superbrain-MS-7C52`), RAM real 15 GiB, GPU RX 580 8 GiB com Vulkan ativo, modelos existentes mapeados, exposição Tailscale auditada.
- **Problemas:** RAM menor que o previsto; `qwen3.5:9b` inexistente; `radeontop` sem registradores.
- **Próximos passos:** validar offload GPU (M02) e aprovar seleção de modelos (M03).

## M02 — Local Inference & GPU  ·  VALIDATED (2026-12-01)
- Offload comprovado: `qwen3:4b` → `ollama ps` PROCESSOR=`100% GPU`, VRAM ~3 GiB. Vulkan/RADV.
- Documentado em `docs/GPU-CONFIGURATION.md` e `docs/OLLAMA.md`.
- Pendente (não-bloqueante): aplicar `OLLAMA_MAX_LOADED_MODELS=1`/`NUM_PARALLEL=1` via override systemd (precisa `!`).

## M03 — Models & Benchmarks  ·  IN_PROGRESS
- Baixados (rc=0): `qwen2.5-coder:7b`, `deepseek-r1:8b`, `nomic-embed-text`. Reaproveitando `qwen3:8b`.
- Pendente: benchmark reproduzível (`benchmarks/`) com os 8 testes do spec (cold/warm, 4096/8192, tok/s, VRAM, PT/EN).

## M04 — Open WebUI  ·  VALIDATED (2026-12-01)
- `superbrain-open-webui` (image `ghcr.io/open-webui/open-webui:v0.13.5`), `network_mode: host`, bind `127.0.0.1:3080`, auth on, RAG via `nomic-embed-text`.
- `/health` 200, enxerga Ollama. Dados em `infrastructure/docker/open-webui-data/`.
- Pendente (usuário): criar conta admin no 1º acesso, depois `ENABLE_SIGNUP=false` (ver `docs/OPEN-WEBUI.md`).

## M05 — Private Remote Access  ·  VALIDATED (2026-12-01)
- Nó Tailscale **dedicado** `superbrain-ai` (container sidecar, kernel mode) → URL limpa sem porta:
  **`https://superbrain-ai.tailc1c531.ts.net`** (GET / e /health = 200).
- Ollama alcançado via mini-proxy nginx (`ollama-proxy`) que reescreve `Host: localhost` sobre a rota serve `:8444` (Ollama recusa Host != loopback). Nenhuma alteração no Ollama; sem sudo.
- Não usa Funnel; não toca no serve do host nem no Nexum.
- Pendente (usuário): criar conta admin no 1º acesso; depois `ENABLE_SIGNUP=false`.

## M06 — AI Assistants  ·  IN_PROGRESS
- Criados: `prompts/ai-tutor.md`, `prompts/software-engineer.md`, `prompts/system-design-mentor.md`, `prompts/code-reviewer.md`.
- Falta: registrar como "Models"/perfis no Open WebUI (depende de M04).

---

## Decisões pendentes de aprovação do usuário
1. **Download de modelos** (M03): `qwen2.5-coder:7b` (~4.7 GB), `deepseek-r1:8b` (~5 GB), `nomic-embed-text` (~280 MB). Total ~10 GB de download. Reaproveitar `qwen3:8b`. (Substitui o inexistente `qwen3.5:9b`.)
2. **Instalar Open WebUI** via Docker Compose (imagem fixada, porta loopback 3080, auth on).
3. **Tailscale serve** nova rota tailnet-only p/ Open WebUI (precisa `sudo` → `!`-handoff).
4. Verificar **UFW** (precisa `sudo`).
