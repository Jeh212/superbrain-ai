# Superbrain AI Lab

Infraestrutura pessoal de IA no servidor **`superbrain-MS-7C52`** (Ubuntu 26.04, Ryzen 5 2600X, RX 580 8 GB VRAM, 15 GiB RAM). Inferência local via **Ollama + Vulkan**, interface web (Open WebUI), base de conhecimento com RAG, acesso privado por **Tailscale**.

> Este workspace é **organizacional e versionável**. Ele não contém segredos, dados privados do Obsidian/Educative, nem pesos de modelos (ver `.gitignore`).

## Estado atual
- ✅ **Phase 0** — auditoria completa: [`INFRASTRUCTURE-AUDIT.md`](./INFRASTRUCTURE-AUDIT.md)
- ✅ **Phase 1** — workspace criado (este diretório)
- ⏳ Próximas fases rastreadas em [`PROGRESS.md`](./PROGRESS.md)

## Estrutura
```
superbrain-ai-lab/
  infrastructure/   docker, ollama, tailscale, monitoring
  configs/          opencode, continue, open-webui, modelfiles
  knowledge/        educative, obsidian, system-design, ai-engineering, software-architecture  (git-ignored p/ dados privados)
  prompts/          system prompts dos 4 assistentes
  evaluations/      datasets, results, scripts (eval lab)
  benchmarks/       resultados de benchmark + relatório
  scripts/          status / healthcheck / benchmark / backup / restore / logs
  backups/          (git-ignored)
  docs/             documentação técnica por tema
  logs/             (git-ignored)
```

## Restrições operacionais deste host
- **sudo** não roda direto (Bash sem TTY): comandos privilegiados são entregues para você rodar com `! <comando>`.
- **Não tocar:** Ollama, openclaw, Nexum (`www/nexum-ops`), Portainer.
- **Nunca** expor serviços de IA via Tailscale **Funnel** (internet); só `tailscale serve` tailnet-only.

## Hardware (resumo)
| | |
|---|---|
| CPU | AMD Ryzen 5 2600X (6c/12t) |
| GPU | AMD RX 580 2048SP — 8 GiB VRAM — Vulkan/RADV |
| RAM | 15 GiB + 4 GiB swap |
| Disco | 218 GB (129 GB livres) |

Detalhes: [`docs/HARDWARE.md`](./docs/HARDWARE.md) · GPU: [`docs/GPU-CONFIGURATION.md`](./docs/GPU-CONFIGURATION.md)

## Documentação
| Tema | Doc |
|---|---|
| Arquitetura (diagrama) | [ARCHITECTURE](./docs/ARCHITECTURE.md) |
| Instalação | [INSTALLATION](./docs/INSTALLATION.md) |
| Hardware / GPU | [HARDWARE](./docs/HARDWARE.md) · [GPU-CONFIGURATION](./docs/GPU-CONFIGURATION.md) |
| Ollama / modelos | [OLLAMA](./docs/OLLAMA.md) · [BENCHMARK-REPORT](./benchmarks/BENCHMARK-REPORT.md) |
| Open WebUI | [OPEN-WEBUI](./docs/OPEN-WEBUI.md) |
| Acesso remoto | [TAILSCALE](./docs/TAILSCALE.md) |
| Assistentes | [ASSISTANTS](./docs/ASSISTANTS.md) |
| RAG / Knowledge | [KNOWLEDGE-BASE](./docs/KNOWLEDGE-BASE.md) · [OBSIDIAN-INTEGRATION](./docs/OBSIDIAN-INTEGRATION.md) |
| Integração dev | [DEVELOPER-INTEGRATION](./docs/DEVELOPER-INTEGRATION.md) |
| Avaliações | [EVALUATIONS](./docs/EVALUATIONS.md) |
| Monitoramento / Backup | [MONITORING](./docs/MONITORING.md) · [BACKUP-RESTORE](./docs/BACKUP-RESTORE.md) |
| Segurança | [SECURITY](./docs/SECURITY.md) |
| Troubleshooting | [TROUBLESHOOTING](./docs/TROUBLESHOOTING.md) |
| Cloud opcional / futuro | [KIMI](./docs/KIMI.md) · [FUTURE-ARCHITECTURE](./docs/FUTURE-ARCHITECTURE.md) |

Progresso por milestone: [`PROGRESS.md`](./PROGRESS.md) · Auditoria: [`INFRASTRUCTURE-AUDIT.md`](./INFRASTRUCTURE-AUDIT.md)
