#!/usr/bin/env bash
# Resumo legível do estado do Superbrain AI Lab. Somente leitura.
set -uo pipefail
LAB="$(cd "$(dirname "$0")/.." && pwd)"
C(){ printf '\033[%sm%s\033[0m' "$1" "$2"; }
hr(){ printf '%s\n' "────────────────────────────────────────────────────────"; }

echo; echo "$(C '1;36' 'SUPERBRAIN AI LAB — STATUS')  $(date '+%F %T')"; hr

echo "$(C '1' 'Host')      : $(hostnamectl --static 2>/dev/null) · kernel $(uname -r)"
read -r _ one five rest < /proc/loadavg; echo "$(C '1' 'Load')      : $one (1m) $five (5m)  · CPUs: $(nproc)"
mem=$(free -h | awk '/^Mem:/{print $3" / "$2" usados (livre "$4")"}')
swp=$(free -h | awk '/^Swap:/{print $3" / "$2}')
echo "$(C '1' 'RAM')       : $mem   · Swap: $swp"
echo "$(C '1' 'Disco /')   : $(df -h / | awk 'NR==2{print $3" / "$2" ("$5")  livre "$4}')"

# GPU
vt=$(awk '{printf "%.2f",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_total 2>/dev/null)
vu=$(awk '{printf "%.2f",$1/1073741824}' /sys/class/drm/card0/device/mem_info_vram_used 2>/dev/null)
gt=$(sensors amdgpu-pci-2900 2>/dev/null | awk '/edge/{v=$2;gsub(/[+°C]/,"",v); if(v ~ /^[0-9.]+$/){print v"°C";exit}}'); gt=${gt:-n/a}
ct=$(sensors k10temp-pci-00c3 2>/dev/null | awk '/Tctl/{gsub(/[+°C]/,"",$2);print $2"°C";exit}'); ct=${ct:-n/a}
echo "$(C '1' 'GPU')       : RX 580 · VRAM ${vu:-?}/${vt:-?} GiB · temp $gt   · CPU temp $ct"
hr

# Ollama
if curl -sf --max-time 4 http://127.0.0.1:11434/api/version >/dev/null 2>&1; then
  ver=$(curl -s http://127.0.0.1:11434/api/version | jq -r .version 2>/dev/null)
  echo "$(C '1;32' 'Ollama OK') v$ver  (127.0.0.1:11434)"
  nloaded=$(ollama ps 2>/dev/null | tail -n +2 | grep -c .)
  echo "  Modelos carregados agora: ${nloaded:-0}"
  ollama ps 2>/dev/null | tail -n +2 | sed 's/^/    /'
  echo "  Instalados: $(ollama list 2>/dev/null | tail -n +2 | awk '{print $1}' | paste -sd' ' -)"
else
  echo "$(C '1;31' 'Ollama DOWN')  (127.0.0.1:11434)"
fi
hr

# Containers do lab
echo "$(C '1' 'Containers do lab')"
docker ps -a --filter name=superbrain --format '  {{.Names}}: {{.Status}}' 2>/dev/null
hr

# Tailscale / URL
if docker exec superbrain-ai-ts tailscale status --peers=false >/dev/null 2>&1; then
  fqdn=$(docker exec superbrain-ai-ts tailscale status --json 2>/dev/null | jq -r '.Self.DNSName' 2>/dev/null | sed 's/\.$//')
  echo "$(C '1;32' 'Tailscale OK')  nó: ${fqdn:-superbrain-ai}"
  echo "  Open WebUI: https://${fqdn:-superbrain-ai.tailc1c531.ts.net}"
else
  echo "$(C '1;31' 'Sidecar Tailscale DOWN')"
fi
if curl -sf --max-time 6 https://superbrain-ai.tailc1c531.ts.net/health >/dev/null 2>&1; then
  echo "$(C '1;32' '  Open WebUI /health OK')"
else
  echo "$(C '1;33' '  Open WebUI /health inacessível a partir deste host')"
fi
echo
