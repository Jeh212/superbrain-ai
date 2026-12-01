# docs/ARCHITECTURE.md

Arquitetura **real** instalada no `superbrain-MS-7C52` (2026-12-01).

## Visão geral
```mermaid
flowchart TB
  subgraph dev["Dispositivos (tailnet tailc1c531.ts.net)"]
    mac["Mac / iPhone"]
  end

  subgraph host["Superbrain (Ubuntu 26.04)"]
    ollama["Ollama 0.33.2<br/>127.0.0.1:11434<br/>Vulkan/RADV (RX 580)"]
    serve["tailscale serve :8444<br/>(nó do host)"]
    subgraph netns["Rede do sidecar (containers do lab)"]
      ts["tailscale sidecar<br/>nó: superbrain-ai<br/>serve 443"]
      owui["open-webui<br/>127.0.0.1:8080<br/>(auth)"]
      proxy["nginx ollama-proxy<br/>127.0.0.1:11435<br/>reescreve Host: localhost"]
    end
    nexum["Nexum (frontend/backend)<br/>Funnel 443 — separado"]
  end

  mac -->|"https://superbrain-ai...ts.net"| ts
  ts --> owui
  owui -->|"http://127.0.0.1:11435"| proxy
  proxy -->|"https :8444 (Host: localhost)"| serve
  serve --> ollama
```

## Por que assim
- **1 nó Tailscale dedicado** (`superbrain-ai`) dá URL limpa sem porta e isola o lab do nó do host.
- **open-webui + proxy compartilham a rede do sidecar** → nada exposto na LAN/host; saída só pela tailnet.
- **Proxy reescreve `Host: localhost`** porque o Ollama recusa (403) Host != loopback; a rota serve `:8444`
  roteia por porta, então o override funciona — **sem alterar o Ollama**.
- **Ollama no host com Vulkan** serve todos os modelos locais (um por vez; 8 GiB VRAM).

## Componentes e portas
| Componente | Bind | Exposição |
|---|---|---|
| Ollama | `127.0.0.1:11434` | loopback (+ serve :8444 tailnet) |
| ollama-proxy (nginx) | `127.0.0.1:11435` (rede do sidecar) | interna |
| open-webui | `127.0.0.1:8080` (rede do sidecar) | via sidecar 443 |
| tailscale sidecar | 443 (tailnet) | `https://superbrain-ai.tailc1c531.ts.net` |

Preservados e intocados: Nexum (3000/3001, Funnel), Portainer (9000), openclaw, serve do host.

Ver também: `docs/GPU-CONFIGURATION.md`, `docs/OLLAMA.md`, `docs/OPEN-WEBUI.md`, `docs/TAILSCALE.md`.
