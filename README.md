# 🧠 Superbrain AI Lab

Infraestrutura pessoal de **IA local** rodando no servidor `superbrain-MS-7C52` (Ubuntu 26.04): um
"ChatGPT privado" com modelos locais acelerados por GPU, interface web, base de conhecimento com RAG,
laboratório de avaliação e acesso remoto privado — **sem depender de APIs pagas** para as tarefas locais.

> Projeto de infraestrutura/documentação. **Não contém segredos nem dados privados** — `.env`, volumes,
> backups, logs e conversas ficam fora do versionamento (ver [`.gitignore`](./.gitignore)).

---

## ✨ O que este projeto entrega

- 🤖 **Inferência local** via Ollama com aceleração **GPU (Vulkan/RADV)** numa AMD RX 580.
- 💬 **Open WebUI** (interface tipo ChatGPT) com autenticação, histórico e upload de documentos.
- 🔒 **Acesso remoto privado** por um **nó Tailscale dedicado** — URL limpa, sem porta, sem exposição pública.
- 📚 **RAG local** (embeddings `nomic-embed-text`) para uma base de conhecimento pessoal.
- 🎓 **4 assistentes** especializados (Tutor de AI, Software Engineer, System Design, Code Reviewer).
- 📊 **Benchmark reproduzível** dos modelos + **laboratório de avaliação** (dataset + runner TypeScript).
- 🛠️ **Scripts operacionais**: status, healthcheck, logs, backup/restore, teste de API.
- 📖 **Documentação completa** por tema (19 docs + relatório final).

---

## 🏗️ Arquitetura

```mermaid
flowchart TB
  subgraph dev["Dispositivos (tailnet)"]
    mac["Mac / iPhone"]
  end
  subgraph host["Superbrain (Ubuntu 26.04)"]
    ollama["Ollama 0.33.2<br/>127.0.0.1:11434<br/>GPU Vulkan (RX 580)"]
    serve["tailscale serve :8444<br/>(nó do host)"]
    subgraph netns["Rede do sidecar (lab)"]
      ts["tailscale sidecar<br/>nó: superbrain-ai · serve 443"]
      owui["open-webui<br/>127.0.0.1:8080 (auth)"]
      proxy["nginx proxy<br/>127.0.0.1:11435<br/>reescreve Host: localhost"]
    end
  end
  mac -->|https URL dedicada| ts --> owui -->|:11435| proxy -->|:8444 Host:localhost| serve --> ollama
```

Decisões-chave (detalhes em [`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md)):
- **Nó Tailscale dedicado** → URL limpa sem porta, isolada do nó do host.
- **open-webui + proxy compartilham a rede do sidecar** → nada exposto na LAN/host.
- **Proxy reescreve `Host: localhost`** porque o Ollama recusa (403) Host != loopback — **sem alterar o Ollama**.

---

## 🖥️ Hardware

| | |
|---|---|
| CPU | AMD Ryzen 5 2600X (6c/12t) |
| GPU | AMD Radeon RX 580 2048SP — **8 GiB VRAM** — Vulkan/RADV |
| RAM | 15 GiB + 4 GiB swap |
| Disco | SSD 218 GB |
| SO | Ubuntu 26.04.1 LTS |

Implicação: **um modelo generativo por vez**, modelos ≤ 8B em Q4. Detalhes: [`docs/HARDWARE.md`](./docs/HARDWARE.md).

---

## 🧩 Modelos e benchmark

Todos rodam **100% na GPU** (medido — [`benchmarks/BENCHMARK-REPORT.md`](./benchmarks/BENCHMARK-REPORT.md)):

| Modelo | Uso recomendado | Geração |
|---|---|---:|
| `qwen2.5-coder:7b` | **Código** (padrão do dia a dia) | 24.2 tok/s |
| `deepseek-r1:8b` | **Estudos / System Design / raciocínio** | 22.2 tok/s |
| `qwen3:8b` | Generalista | 22.1 tok/s |
| `qwen3:4b` | Chat rápido / leve | 38.8 tok/s |
| `nomic-embed-text` | Embeddings (RAG) | — |

---

## 📂 Estrutura

```
superbrain-ai-lab/
├─ infrastructure/docker/   # compose (3 serviços), nginx proxy, tailscale serve
├─ configs/                 # opencode, continue, open-webui (script de assistentes), exemplos TS
├─ knowledge/               # coleções p/ RAG (obsidian/educative git-ignored)
├─ prompts/                 # system prompts dos 4 assistentes
├─ benchmarks/              # prompts, runner e BENCHMARK-REPORT.md
├─ evaluations/             # dataset + runner TS (eval lab)
├─ scripts/                 # status/healthcheck/logs/backup/restore/benchmark/api-test
├─ docs/                    # 19 docs por tema + FINAL-REPORT.md
├─ INFRASTRUCTURE-AUDIT.md  # auditoria (Phase 0)
└─ PROGRESS.md              # estado por milestone
```

---

## 🚀 Quick start (no servidor)

```bash
cp .env.example .env
echo "WEBUI_SECRET_KEY=$(openssl rand -hex 32)" >> .env
read -rsp 'Tailscale auth key: ' K && echo "TS_AUTHKEY=$K" >> .env && unset K   # login.tailscale.com

C="docker compose -f infrastructure/docker/docker-compose.yml --env-file .env"
$C up -d
scripts/healthcheck.sh
```

Abra `https://superbrain-ai.<tailnet>.ts.net`, crie o admin, depois desligue o auto-registro
(`ENABLE_SIGNUP=false` + `up -d`). Guia completo: [`docs/INSTALLATION.md`](./docs/INSTALLATION.md).

---

## 📅 Uso no dia a dia

- **Chat**: abra a URL no Mac/iPhone (na tailnet) e escolha o modelo (ver tabela acima).
- **Assistentes**: [`docs/ASSISTANTS.md`](./docs/ASSISTANTS.md) (registro via API key ou UI).
- **RAG / Obsidian / Educative**: [`docs/KNOWLEDGE-BASE.md`](./docs/KNOWLEDGE-BASE.md) · [`OBSIDIAN-INTEGRATION`](./docs/OBSIDIAN-INTEGRATION.md).
- **IDEs (OpenCode/Continue) + API local**: [`docs/DEVELOPER-INTEGRATION.md`](./docs/DEVELOPER-INTEGRATION.md).
- **Monitorar / backup**: `scripts/status.sh`, `scripts/backup.sh` · [`MONITORING`](./docs/MONITORING.md) · [`BACKUP-RESTORE`](./docs/BACKUP-RESTORE.md).

---

## 📖 Documentação

| Tema | Doc |
|---|---|
| Arquitetura · Instalação | [ARCHITECTURE](./docs/ARCHITECTURE.md) · [INSTALLATION](./docs/INSTALLATION.md) |
| Hardware · GPU | [HARDWARE](./docs/HARDWARE.md) · [GPU-CONFIGURATION](./docs/GPU-CONFIGURATION.md) |
| Ollama · Benchmark | [OLLAMA](./docs/OLLAMA.md) · [BENCHMARK-REPORT](./benchmarks/BENCHMARK-REPORT.md) |
| Open WebUI · Tailscale | [OPEN-WEBUI](./docs/OPEN-WEBUI.md) · [TAILSCALE](./docs/TAILSCALE.md) |
| Assistentes · RAG · Obsidian | [ASSISTANTS](./docs/ASSISTANTS.md) · [KNOWLEDGE-BASE](./docs/KNOWLEDGE-BASE.md) · [OBSIDIAN](./docs/OBSIDIAN-INTEGRATION.md) |
| Integração dev · Avaliações | [DEVELOPER-INTEGRATION](./docs/DEVELOPER-INTEGRATION.md) · [EVALUATIONS](./docs/EVALUATIONS.md) |
| Monitoramento · Backup · Segurança | [MONITORING](./docs/MONITORING.md) · [BACKUP-RESTORE](./docs/BACKUP-RESTORE.md) · [SECURITY](./docs/SECURITY.md) |
| Troubleshooting · Cloud/Futuro | [TROUBLESHOOTING](./docs/TROUBLESHOOTING.md) · [KIMI](./docs/KIMI.md) · [FUTURE-ARCHITECTURE](./docs/FUTURE-ARCHITECTURE.md) |
| Relatório final · Progresso | [FINAL-REPORT](./docs/FINAL-REPORT.md) · [PROGRESS](./PROGRESS.md) |

---

## 🔐 Segurança

Nada do lab é público; acesso só pela tailnet com autenticação. Ollama só em loopback. Segredos no `.env`
(fora do git). Detalhes e pendências de hardening: [`docs/SECURITY.md`](./docs/SECURITY.md).

---

## 🗺️ Status

Infra base **funcional e validada** (Ollama+GPU, Open WebUI, URL remota, benchmarks, monitoramento, backup,
eval lab, docs). Pendências que dependem de ação do usuário (registrar assistentes, validar RAG, OpenCode no
Mac) estão marcadas em [`PROGRESS.md`](./PROGRESS.md). Evolução futura (gateway NestJS) em
[`docs/FUTURE-ARCHITECTURE.md`](./docs/FUTURE-ARCHITECTURE.md).
