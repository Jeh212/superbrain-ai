# FINAL-REPORT.md — Superbrain AI Lab

> Gerado em 2026-12-01 · Host `superbrain-MS-7C52`. Ver `PROGRESS.md` para o estado por milestone.

## 1. O que foi instalado
- Open WebUI `v0.13.5` (Docker), sidecar Tailscale `v1.104.7` (nó `superbrain-ai`), proxy nginx `1.27-alpine`.
- Modelos Ollama: `qwen2.5-coder:7b`, `deepseek-r1:8b`, `nomic-embed-text` (novos) + `qwen3:8b`/`:4b` existentes.
- Reusado: Ollama 0.33.2 (host, Vulkan), Docker/Compose, Tailscale.

## 2. O que foi configurado
- GPU Vulkan validada; Open WebUI com auth + RAG local (embeddings `nomic-embed-text`).
- URL tailnet dedicada; proxy que reescreve `Host: localhost` p/ o Ollama.
- Scripts: status/healthcheck/logs/benchmark/api-test/backup/restore. Eval lab (dataset + runner TS).
- 4 system prompts + script de registro. ~18 docs.

## 3. Serviços ativos
`ollama.service` (systemd) · containers `superbrain-ai-ts`, `superbrain-ollama-proxy`, `superbrain-open-webui`
(`restart: unless-stopped` → sobem no boot). Preservados: Nexum, Portainer, openclaw.

## 4. URLs
- **Open WebUI:** `https://superbrain-ai.tailc1c531.ts.net` (tailnet, sem porta).
- Ollama (dev): túnel SSH `-L 11434:127.0.0.1:11434`.

## 5. Modelos disponíveis
coder:7b (código), deepseek-r1:8b (raciocínio), qwen3:8b (generalista), qwen3:4b (rápido),
nomic-embed-text (embeddings), qwen3-coder:30b (grande, lento — offload CPU).

## 6. Benchmarks (reais — `BENCHMARK-REPORT.md`)
Todos rodam **100% GPU**. Geração: qwen3:4b 38.8 tok/s · coder:7b 24.2 · r1:8b 22.2 · qwen3:8b 22.1 tok/s.
Contexto 8192 cabe (VRAM máx ~5.8 GiB). Carga cold: coder:7b ~15.6s.

## 7. Melhor para programação
**`qwen2.5-coder:7b`** — especializado em código, melhor prompt processing (143.9 tok/s), eval 19/20.

## 8. Melhor para estudos / raciocínio
**`deepseek-r1:8b`** — modelo de reasoning; usado por Tutor e System Design Mentor.

## 9. Consumo de recursos
VRAM por modelo: 3–5.8 GiB (cabe nos 8 GiB). RAM total 15 GiB → 1 modelo generativo por vez.
GPU sob carga ~56°C; CPU ~45–49°C.

## 10. Limitações de hardware
15 GiB RAM e 8 GiB VRAM limitam a modelos ≤8B em Q4. `qwen3-coder:30b` não cabe na GPU.
Sem ROCm (Polaris) — Vulkan é o caminho. `radeontop` não lê registradores (usar `nvtop`/sysfs).

## 11. Problemas encontrados
- Premissas do plano erradas: RAM 15 GiB (não 24–26), `qwen3.5:9b` inexistente.
- Ollama recusa (403) Host != loopback; containers no bridge não alcançam o gateway do host (provável UFW).
- `extra_hosts` incompatível com `network_mode: service:`.

## 12. Soluções aplicadas
- Seleção de modelos ajustada à RAM/VRAM reais.
- Proxy nginx reescrevendo `Host: localhost` sobre a rota serve `:8444` (sem tocar no Ollama).
- Proxy dentro da rede do sidecar (sai pela tailnet, não pelo bridge).

## 13. Como usar os assistentes
`docs/ASSISTANTS.md` — registrar via API (`configs/open-webui/setup-assistants.sh` com API key) ou UI.

## 14. Como adicionar material da Educative
`docs/OBSIDIAN-INTEGRATION.md` + template `knowledge/obsidian/_template-estudo.md`; subir na coleção
"Educative" (`docs/KNOWLEDGE-BASE.md`). Só suas anotações/resumos (sem scraping/paywall).

## 15. Como conectar IDEs
`docs/DEVELOPER-INTEGRATION.md` — OpenCode (`configs/opencode/opencode.example.json`), Continue
(`configs/continue/config.example.yaml`), SDK OpenAI (`configs/examples/`). Mac via túnel SSH.

## 16. Como acessar pelo iPhone
App Tailscale conectado → abrir `https://superbrain-ai.tailc1c531.ts.net` no Safari, login.

## 17. Backups
`scripts/backup.sh` (consistente) → tar.gz + sha256 + retenção. Restore não-destrutivo `scripts/restore.sh`.
Ver `docs/BACKUP-RESTORE.md`.

## 18. Atualizar a infraestrutura
Trocar tag no compose + `docker compose ... pull && up -d` (backup antes). Modelos: `ollama pull`.

## 19. Pendente (ação sua / validação)
- Registrar os 4 assistentes (API key ou cliques).
- Subir documentos nas knowledge bases e validar RAG ponta a ponta.
- Aplicar config no OpenCode do Mac.
- Verificar UFW (`! sudo ufw status verbose`).
- (Opcional) Kimi; evals subjetivos (rubric) — revisão humana.

## 20. Recomendações futuras
Rodar o eval comparando modelos ao trocar prompt/chunking; considerar Qdrant só se o RAG nativo limitar;
evoluir para o gateway NestJS (`docs/FUTURE-ARCHITECTURE.md`) usando os números reais do benchmark.
