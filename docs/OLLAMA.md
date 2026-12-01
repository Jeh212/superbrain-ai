# docs/OLLAMA.md

## Instalação atual
- Ollama **0.33.2**, binário `/usr/local/bin/ollama`, serviço systemd `ollama.service` (User/Group=`ollama`).
- Modelos em `/usr/share/ollama/.ollama/models`.
- API em `http://127.0.0.1:11434` (loopback). Exposto à tailnet via `tailscale serve :8444` (ver `docs/TAILSCALE.md`).

## Modelos instalados (2026-12-01)
| Modelo | Tamanho | Uso | GPU |
|---|---|---|---|
| `qwen2.5-coder:7b` | 4.7 GB | código (TS/JS), refactor, testes | cabe |
| `deepseek-r1:8b` | 5.2 GB | raciocínio, estudos, system design | cabe |
| `qwen3:8b` | 5.2 GB | generalista | cabe |
| `qwen3:4b` | 2.5 GB | rápido / leve | cabe folgado |
| `nomic-embed-text` | 274 MB | embeddings (RAG) | — |
| `qwen3-coder:30b` | 18 GB | tarefas grandes (lento, offload CPU) | não cabe |

## Parâmetros de runtime recomendados
Aplicados por requisição ou via override do serviço (precisa sudo → `!`-handoff):
- `OLLAMA_MAX_LOADED_MODELS=1` — 1 modelo generativo por vez.
- `OLLAMA_NUM_PARALLEL=1` — baixa concorrência.
- `OLLAMA_KEEP_ALIVE=5m` (padrão) — ajustável.
- `num_ctx=4096` inicial; testar `8192` com benchmark.

### Override systemd (quando aprovado) — rodar você mesmo com `!`:
```bash
! sudo systemctl edit ollama
# adicionar em [Service]:
#   Environment="OLLAMA_MAX_LOADED_MODELS=1"
#   Environment="OLLAMA_NUM_PARALLEL=1"
! sudo systemctl restart ollama
```
> Observação: o serviço já usa `OLLAMA_VULKAN=true`. Não removê-lo.

## Comandos úteis
```bash
ollama list            # modelos
ollama ps              # modelos carregados + PROCESSOR (GPU/CPU)
ollama pull <modelo>   # baixar
ollama run <modelo>    # chat interativo
curl http://127.0.0.1:11434/api/tags          # API: listar
curl http://127.0.0.1:11434/v1/models         # API OpenAI-compat
```
