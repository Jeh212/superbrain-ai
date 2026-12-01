# docs/HARDWARE.md

Fonte: medições reais em 2026-12-01 (ver `INFRASTRUCTURE-AUDIT.md`).

| Componente | Valor |
|---|---|
| Host | `superbrain-MS-7C52` (MSI B450) |
| CPU | AMD Ryzen 5 2600X — 6 cores / 12 threads |
| GPU | AMD Radeon RX 580 2048SP (Polaris 20 / gfx803) |
| VRAM | 8.0 GiB |
| Driver GPU | `amdgpu` (kernel) + Mesa 26.0.8 / RADV (Vulkan) |
| RAM | 15 GiB + 4 GiB swap |
| Disco | SSD 218 GB em `/` (129 GB livres no audit) |
| SO | Ubuntu 26.04.1 LTS, kernel 7.0.0 |

## Implicações de capacidade
- **Só 1 modelo generativo carregado por vez.** 8 GiB de VRAM comportam modelos ~7–8B em Q4 (coder:7b ~4.7 GB, deepseek-r1:8b ~5 GB) com janela de contexto moderada.
- `qwen3-coder:30b` (18 GB) **não cabe** na GPU → offload parcial para CPU/RAM, lento; usar só para tarefas tolerantes.
- Embeddings (`nomic-embed-text`, ~300 MB) podem coexistir com um modelo pequeno, mas monitore VRAM.
- Contexto inicial: 4096 tokens; testar 8192 com benchmark antes de adotar.

## Telemetria de GPU
- `radeontop` **não lê registradores** neste host.
- Use `nvtop` (interativo) ou:
  ```bash
  awk '{printf "%.2f GiB\n",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_used
  ```
