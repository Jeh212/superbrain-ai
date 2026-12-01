# docs/MONITORING.md

Monitoramento leve, baseado em ferramentas nativas (sem Prometheus/Grafana). Scripts em `scripts/`.

## Scripts
| Script | O que faz |
|---|---|
| `scripts/status.sh` | Resumo legível: CPU/RAM/swap, VRAM+temp GPU, disco, modelos carregados (`ollama ps`), containers do lab, nó Tailscale e URL, health do Open WebUI. |
| `scripts/healthcheck.sh` | Verifica serviços **obrigatórios**; **exit code ≠ 0** se algum estiver down. Use em cron/automação. `--quiet` para só o código. |
| `scripts/logs.sh [svc] [-f]` | Logs do stack. `svc` ∈ `open-webui`/`tailscale`/`ollama-proxy`; `ollama` lê o journal do host. |
| `scripts/benchmark.sh` | Benchmark reproduzível dos modelos (ver `benchmarks/`). |

## Métricas cobertas
CPU/RAM/swap/disco (procfs), VRAM usada/total e temperatura GPU (`/sys/class/drm` + `sensors`), temperatura CPU (`k10temp`), modelos carregados e distribuição GPU/CPU (`ollama ps`), saúde dos containers (`docker inspect` health), latência/tok-s por request (via `benchmark.sh`), disponibilidade da API e da URL tailnet.

> Telemetria de GPU: `radeontop` não lê registradores neste host; use `nvtop` (interativo) ou `status.sh`.

## Healthcheck automático (opcional, sem sudo)
Rodar a cada 5 min e logar falhas:
```bash
# crontab -e  (do usuário)
*/5 * * * * /home/superbrain/superbrain-ai-lab/scripts/healthcheck.sh --quiet || echo "$(date -Is) lab unhealthy" >> /home/superbrain/superbrain-ai-lab/logs/health.log
```
Rotação de logs: `logs/` é git-ignored; adicionar a `logrotate` se crescer.

## Observação de privacidade
Não logar o conteúdo integral de prompts privados em logs operacionais. O `benchmark.sh` salva saídas em `benchmarks/results/outputs/` (apenas prompts de teste, não dados pessoais).
