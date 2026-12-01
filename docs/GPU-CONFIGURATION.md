# docs/GPU-CONFIGURATION.md

## Resumo
A GPU AMD RX 580 (Polaris 20 / gfx803) é acelerada via **Vulkan (RADV)**, **não ROCm**. ROCm moderno não suporta Polaris; não instalar.

A aceleração **já está ativa e validada**:
- `ollama.service` roda com `OLLAMA_VULKAN:true`.
- Log de descoberta: `library=Vulkan ... "AMD Radeon RX 580 2048SP (RADV POLARIS10)" total="8.0 GiB"`.
- Validação em inferência (2026-12-01): `qwen3:4b` carregou **`100% GPU`** (`ollama ps`), VRAM usada ~3 GiB.

## Como validar o offload
```bash
# carrega um modelo e verifica a coluna PROCESSOR
curl -s http://127.0.0.1:11434/api/generate \
  -d '{"model":"qwen2.5-coder:7b","prompt":"ping","stream":false}' >/dev/null
ollama ps     # PROCESSOR deve mostrar "100% GPU" (ou "NN% GPU / NN% CPU" em modelos grandes)
awk '{printf "%.2f GiB\n",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_used
```
Regra: **não considerar a GPU "configurada" só porque o SO a detecta** — confirme `PROCESSOR=GPU` durante a inferência.

## Pré-requisitos de acesso ao device (já satisfeitos)
- `/dev/dri/renderD128` pertence ao grupo `render`; o user `ollama` está em `render` e `video`.

## O que NÃO fazer
- Não instalar ROCm/`HSA_OVERRIDE_GFX_VERSION` para forçar Polaris.
- Não trocar o driver `amdgpu` sem autorização.
