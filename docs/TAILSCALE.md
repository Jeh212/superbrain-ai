# docs/TAILSCALE.md

## Estado atual (preservar — NÃO rodar `tailscale serve reset`)
```
https://superbrain-ms-7c52.tailc1c531.ts.net        (Funnel ON, PÚBLICO) -> 127.0.0.1:3000  Nexum front
https://superbrain-ms-7c52.tailc1c531.ts.net:8443   (tailnet only)       -> 127.0.0.1:3001  Nexum back
https://superbrain-ms-7c52.tailc1c531.ts.net:8444   (tailnet only)       -> 127.0.0.1:11434 Ollama
https://superbrain-ms-7c52.tailc1c531.ts.net:9000   (tailnet only)       -> 127.0.0.1:9000  Portainer
```
- Tailscale 1.104.7, tailnet `tailc1c531.ts.net`, nó `100.106.74.25`, MagicDNS ativo.
- **Regras:** nunca Funnel para serviços do lab; nunca port-forward no roteador; não resetar serve.

## Open WebUI com URL dedicada (nó Tailscale próprio — SEM porta)
Em vez de uma porta no nó do host, o Open WebUI ganha um **nó Tailscale dedicado**
(`superbrain-ai`) via container sidecar (ver `infrastructure/docker/docker-compose.yml`).
Isso **não toca** no `tailscale serve` do host nem no Nexum, e **não precisa de sudo**.

**URL final:** `https://superbrain-ai.tailc1c531.ts.net` (porta 443 padrão, sem número).

### Setup
1. Gere uma **auth key** em https://login.tailscale.com/admin/settings/keys
   (Reusable recomendado; pode marcar Ephemeral=off para o nó persistir).
2. Grave no `.env` sem passar pelo histórico do shell:
   ```bash
   cd ~/superbrain-ai-lab
   read -rsp 'Tailscale auth key: ' K && echo "TS_AUTHKEY=$K" >> .env && unset K && echo ' salvo'
   ```
3. Suba o stack:
   ```bash
   docker compose -f infrastructure/docker/docker-compose.yml --env-file .env up -d
   ```
4. O nó `superbrain-ai` aparece no admin do Tailscale. Abra a URL no Mac/iPhone (na tailnet)
   e crie a conta admin (primeira conta = admin). Depois desligue o signup (ver `docs/OPEN-WEBUI.md`).

### Como o Ollama é alcançado (sem tocar no Ollama, sem sudo)
O Ollama responde **403 para qualquer `Host` != loopback** (proteção do 0.33.2). A rota serve do host
**:8444** (`https://...:8444` → `127.0.0.1:11434`) roteia **por porta**, então um mini-proxy nginx
(`ollama-proxy`, na mesma rede do sidecar) reescreve `Host: localhost` e repassa para
`https://100.106.74.25:8444` com SNI correto. O `open-webui` consome `http://127.0.0.1:11435`.
Resultado: HTTP 200, nenhuma alteração no serviço Ollama e nenhuma exposição nova.

> Observação de rede: containers no bridge **não** alcançam serviços presos ao gateway do host
> (provável UFW deny-incoming), por isso o proxy fica *dentro da rede do sidecar* e sai pela tailnet.

### Reverter
```bash
docker compose -f infrastructure/docker/docker-compose.yml --env-file .env down
# e remova o nó "superbrain-ai" no admin do Tailscale, se desejar.
```

## Acesso para desenvolvimento (API Ollama) sem expor
Preferir **SSH port-forward** do Mac:
```bash
ssh -N -L 11434:127.0.0.1:11434 superbrain@superbrain-ms-7c52.tailc1c531.ts.net
# agora http://127.0.0.1:11434 no Mac fala com o Ollama do servidor
```
O Ollama já está na tailnet em `:8444`, mas **sem autenticação** — para ferramentas de dev, o túnel SSH é mais seguro que depender só do serve.
