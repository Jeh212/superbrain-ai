# INFRASTRUCTURE-AUDIT.md — Superbrain AI Lab

> Phase 0 — Infrastructure Discovery
> Host: `superbrain-MS-7C52` · Data da auditoria: **2026-12-01**
> Executado on-box (não via SSH a partir do Mac). Apenas inspeções não-destrutivas.

---

## 1. Hardware identificado

| Componente | Valor real medido |
|---|---|
| Fabricante / modelo | Micro-Star International (MSI) **MS-7C52** (B450 chipset) |
| CPU | **AMD Ryzen 5 2600X** — 6 cores / 12 threads, base ~3.6 GHz |
| RAM | **15 GiB total** (~13 GiB disponíveis em idle) + **4 GiB swap** |
| GPU | **AMD Radeon RX 580 2048SP** (Polaris 20, `[1002:6fdf]`, RADV `POLARIS10`) |
| VRAM | **8.0 GiB** (`mem_info_vram_total` = 8 GiB) |
| Driver GPU | `amdgpu` (kernel), Mesa **26.0.8** / RADV (Vulkan) |
| Disco | SSD `sda` 223.6 GB → `/dev/sda2` **218 GB** (`/`), **129 GB livres** (39% usados) |
| Boot | `/boot/efi` 1 GB (sda1) |
| SO | **Ubuntu 26.04.1 LTS**, kernel `7.0.0-44-generic`, x86-64 |

> ⚠️ **Correção de premissa do documento original:** a RAM real é **15 GiB**, não 24–26 GB. Isso é a restrição mais importante do projeto e dimensiona toda a seleção de modelos.

## 2. Software instalado (verificado)

| Software | Versão | Observação |
|---|---|---|
| Ollama | **0.33.2** (`/usr/local/bin/ollama`) | serviço systemd `ollama.service`, roda como user `ollama` |
| Docker | **29.1.3** | `superbrain` ∈ grupo `docker` → sem sudo |
| Docker Compose | **2.40.3** (plugin) | |
| Tailscale | **1.104.7** | conectado, tailnet `tailc1c531.ts.net`, IP `100.106.74.25` |
| Vulkan | API 1.4.335, Mesa RADV | backend de GPU ativo do Ollama |
| radeontop / nvtop | presentes | `radeontop` **não lê registradores sem privilégio**; usar `nvtop` |
| Node.js | v24.20.0 (nvm) | |
| openclaw | `~/.nvm/.../bin/openclaw` | infra de tooling — **não tocar** |
| opencode | `~/.opencode/bin/opencode` | integração de dev prevista na Phase 9 |
| llama.cpp (`llama-server`) | **ausente** | documento previa como fallback; não instalado |
| Caddy | **ausente** (serviço `inactive`, binário não encontrado) | reverse proxy hoje é feito via `tailscale serve`, não Caddy |
| ROCm / rocm-smi / rocminfo | **ausentes** | Polaris não é suportado por ROCm recente — correto não instalar |

### Modelos Ollama já presentes
| Modelo | Tamanho | Nota |
|---|---|---|
| `qwen3-coder:30b` | 18 GB (Q4_K_M, MoE 30.5B, ctx 262k) | **não cabe** em 8 GB VRAM nem confortavelmente em 15 GB RAM → offload parcial p/ CPU, lento |
| `qwen3:8b` | 5.2 GB | cabe na GPU |
| `qwen3:4b` | 2.5 GB | cabe folgado |

## 3. Serviços ativos (systemd)

| Serviço | Estado |
|---|---|
| `ollama` | **active** (Vulkan habilitado) |
| `tailscaled` | **active** |
| `docker` | **active** |
| `caddy` | inactive (não instalado) |

Containers Docker em execução:
| Container | Imagem | Portas |
|---|---|---|
| `nexum-dev-frontend-1` | `ghcr.io/jeh212/nexum` | `127.0.0.1:3000->3000` (healthy) |
| `nexum-dev-backend-1` | `ghcr.io/jeh212/flowcore-api` | `127.0.0.1:3001->3001` (healthy) |
| `portainer-portainer-1` | `portainer/portainer-ce:lts` | `127.0.0.1:9000->9000` |

Volumes Docker: `nexum-dev_backend_uploads`, `portainer_portainer_data`, 1 anônimo. **Nenhum será tocado.**

## 4. Portas em uso (não reutilizar)

| Porta | Bind | Serviço |
|---|---|---|
| 22 | `0.0.0.0` | SSH |
| 53 | loopback | systemd-resolved |
| 631 | loopback | CUPS |
| 3000 | `127.0.0.1` | Nexum frontend |
| 3001 | `127.0.0.1` | Nexum backend |
| 9000 | `127.0.0.1` + tailscale | Portainer |
| **11434** | `127.0.0.1` | **Ollama** |
| 443 / 8443 / 8444 | tailscale0 | `tailscale serve`/funnel (ver §6) |
| 39083 / 40607 / 62706 | tailscale/loopback | tailscaled internos / openclaw |

**Porta livre sugerida para Open WebUI:** `3080` (loopback) — fora de qualquer faixa usada.

## 5. GPU — estado real da aceleração

**A aceleração por GPU já está funcionando.** Não precisa ser "configurada do zero":

- `ollama.service` roda com `OLLAMA_VULKAN:true`.
- Log de descoberta (`journalctl -u ollama`):
  `inference compute ... library=Vulkan ... description="AMD Radeon RX 580 2048SP (RADV POLARIS10)" total="8.0 GiB" available="8.0 GiB"`
- Caminho correto confirmado: **Vulkan (RADV)**, não ROCm — Polaris 20 (gfx803) está fora do suporte ROCm moderno.
- `/dev/dri/renderD128` pertence ao grupo `render`, e o user `ollama` está em `render` e `video` → tem acesso ao device.

Validação pendente (milestone M02): confirmar offload real **durante inferência** com `ollama ps` (coluna PROCESSOR deve mostrar GPU/VRAM) + `nvtop`, pois `radeontop` não consegue ler registradores neste ambiente.

## 6. Rede / Tailscale (estado atual — preservar)

```
https://superbrain-ms-7c52.tailc1c531.ts.net            (Funnel ON, PÚBLICO) -> 127.0.0.1:3000  (Nexum front)
https://superbrain-ms-7c52.tailc1c531.ts.net:8443       (tailnet only)       -> 127.0.0.1:3001  (Nexum back)
https://superbrain-ms-7c52.tailc1c531.ts.net:8444       (tailnet only)       -> 127.0.0.1:11434 (Ollama)
https://superbrain-ms-7c52.tailc1c531.ts.net:9000       (tailnet only)       -> 127.0.0.1:9000  (Portainer)
```

- **MagicDNS** ativo. Único endpoint **público (Funnel)** é o Nexum frontend na 443.
- Ollama (8444) está exposto **apenas à tailnet**, não à internet — ok, mas **sem autenticação** (ver riscos).
- Open WebUI (quando instalado) deverá ganhar uma rota `tailscale serve` **tailnet-only** própria (porta livre, p.ex. 8445), sem Funnel.

## 7. Problemas / observações identificados

1. **RAM de 15 GiB** é o gargalo central. Modelos ≥ ~9B em Q4 competem por VRAM e RAM; só 1 modelo generativo por vez é viável.
2. `qwen3-coder:30b` (18 GB) não cabe na GPU → roda majoritariamente em CPU + swap. Útil só para tarefas tolerantes a lentidão.
3. `radeontop` sem leitura de registradores → telemetria de GPU precisa vir de `nvtop` ou `/sys/class/drm/.../mem_info_vram_used`.
4. Operações privilegiadas (apt, systemd, UFW, sshd, `tailscale serve`) **não rodam direto** (Bash sem TTY, `sudo -n` falha) → entregues ao usuário via `! <comando>`.
5. Firewall (**UFW**) status ainda desconhecido (precisa sudo) — a verificar antes de qualquer exposição.
6. Tailscale **Funnel está ON** no 443 — já expõe o Nexum à internet (decisão pré-existente, fora do escopo deste lab; **não mexer**).

## 8. Riscos

| Risco | Severidade | Mitigação |
|---|---|---|
| Expor Ollama/Open WebUI à internet por engano | Alta | nunca usar Funnel para o lab; só `tailscale serve` tailnet-only; auth no Open WebUI |
| OOM / swap pesado com modelos grandes | Média | 1 modelo por vez, ctx inicial 4096, não carregar 30b junto com embeddings |
| Colisão de porta com Nexum/Portainer | Média | usar portas livres (3080/8445) |
| Quebrar serviços existentes (Nexum, openclaw, Ollama) | Alta | nenhuma alteração destrutiva; backup antes de editar configs; não reiniciar serviços alheios |
| Vazamento de segredos no Git | Média | `.gitignore` + `.env` fora do versionamento |

## 9. Recomendações

1. **Manter Vulkan** como backend de GPU do Ollama (já ótimo para Polaris). Não instalar ROCm.
2. **Seleção de modelos realista** p/ 8 GB VRAM + 15 GB RAM (ver plano): `qwen2.5-coder:7b`, `deepseek-r1:8b`, reaproveitar `qwen3:8b`, `nomic-embed-text`. Substituir o inexistente `qwen3.5:9b`.
3. **Open WebUI** em Docker Compose, rede `extra_hosts host-gateway` apontando p/ Ollama no host (sem expor 11434 em 0.0.0.0), porta loopback 3080, auth ligada.
4. **Acesso remoto** via `tailscale serve` tailnet-only dedicado + SSH port-forward 11434 para dev.
5. Telemetria de GPU por `nvtop` + leitura de `/sys`.

## 10. Plano de implementação

Ver `PROGRESS.md` (milestones M01–M12). M01 (discovery) concluído por este documento. Próximos passos aguardam aprovação do usuário nos pontos com custo de recurso ou instalação (download de modelos, Open WebUI, mudanças no Tailscale).
