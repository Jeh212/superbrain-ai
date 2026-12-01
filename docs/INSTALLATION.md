# docs/INSTALLATION.md

Como reproduzir / operar a instalação. Pré-requisitos já presentes no host: Docker + Compose, Ollama 0.33.2
(Vulkan), Tailscale conectado.

## 1. Workspace
```bash
cd ~ && git clone <repo> superbrain-ai-lab   # ou use o diretório já criado
cd superbrain-ai-lab
cp .env.example .env
```

## 2. Modelos (Ollama no host)
```bash
ollama pull qwen2.5-coder:7b
ollama pull deepseek-r1:8b
ollama pull nomic-embed-text
# qwen3:8b / qwen3:4b opcionais
```

## 3. Segredos no .env
```bash
# segredo de sessão do Open WebUI
echo "WEBUI_SECRET_KEY=$(openssl rand -hex 32)" >> .env
# auth key do Tailscale (login.tailscale.com/admin/settings/keys), sem histórico:
read -rsp 'Tailscale auth key: ' K && echo "TS_AUTHKEY=$K" >> .env && unset K
# 1º boot: criar admin
sed -i 's/^ENABLE_SIGNUP=.*/ENABLE_SIGNUP=true/' .env
```

## 4. Subir o stack
```bash
C="docker compose -f infrastructure/docker/docker-compose.yml --env-file .env"
$C up -d
$C ps
```
Abra `https://superbrain-ai.<tailnet>.ts.net`, crie o admin, depois:
```bash
sed -i 's/^ENABLE_SIGNUP=.*/ENABLE_SIGNUP=false/' .env && $C up -d
```

## 5. Validar
```bash
scripts/healthcheck.sh
scripts/api-test.sh
```

## 6. Assistentes, RAG, dev, evals
Ver `docs/ASSISTANTS.md`, `docs/KNOWLEDGE-BASE.md`, `docs/DEVELOPER-INTEGRATION.md`, `docs/EVALUATIONS.md`.

## Inicialização automática
- Ollama: `ollama.service` (systemd) sobe no boot.
- Containers: `restart: unless-stopped` → sobem com o Docker no boot.
