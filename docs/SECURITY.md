# docs/SECURITY.md

## Princípios aplicados
- **Nada do lab é público.** Única exposição pública do host é o Nexum (Funnel), fora deste projeto.
- Open WebUI só acessível pela **tailnet** (`https://superbrain-ai.tailc1c531.ts.net`), com **autenticação**
  e **auto-registro desligado** após criar o admin.
- Ollama escuta só em **loopback**; não é tratado como API pública (recusa Host != loopback, sem auth).
- Containers do lab **não expõem portas** na LAN/host (compartilham a rede do sidecar; saída pela tailnet).
- Serviços existentes (Nexum, Portainer, openclaw, Ollama) **preservados**, sem alterações destrutivas.

## Segredos
- `.env` (git-ignored, chmod 600): `WEBUI_SECRET_KEY`, `TS_AUTHKEY`, futura `MOONSHOT_API_KEY`, `OW_API_KEY`.
- Entrada de segredos sem passar pelo histórico: `read -rsp ... >> .env`.
- Backups incluem `.env` → manter `backups/` privado; não enviar a serviços externos sem criptografar.

## Rede
- Sem Funnel para o lab; sem port-forward no roteador.
- Acesso dev ao Ollama via **túnel SSH** (`-L 11434:127.0.0.1:11434`), não por porta aberta.

## Pendências de hardening (precisam de sudo → `!`-handoff)
- **UFW**: status ainda não verificado. Recomendado: `! sudo ufw status verbose`. (Indício de que está
  ativo com deny-incoming: containers no bridge não alcançam serviços presos ao gateway do host.)
- Rotação de logs (`logs/`) se crescerem.

## Privacidade de dados
- Knowledge bases e conversas ficam **no host** (embeddings locais; nada enviado à nuvem).
- Kimi/Moonshot (Phase 10) é **opt-in** e desligado por padrão; nenhum dado privado é enviado sem autorização.
- Não fazer scraping de conteúdo protegido (Educative) nem contornar paywalls.
