# docs/KIMI.md — Integração opcional Kimi (Moonshot AI)

**Opt-in, desligado por padrão.** Um modelo cloud de maior capacidade para tarefas que os modelos locais
não resolvem bem (repos grandes, arquiteturas complexas, raciocínio avançado).

> ⚠️ Antes de usar: validar o **model id oficial atual**, endpoint, context window, tool calling, streaming,
> preços e limites na documentação da Moonshot. **Não** assumir que um nome comercial = model id válido.
> Nenhuma chamada paga sem sua autorização. Nenhum dado privado/knowledge base enviado sem autorização.

## Ativar (quando quiser)
1. Crie a API key na Moonshot e grave sem histórico:
   ```bash
   cd ~/superbrain-ai-lab
   read -rsp 'Moonshot API key: ' K && echo "MOONSHOT_API_KEY=$K" >> .env && unset K
   sed -i 's/^KIMI_ENABLED=.*/KIMI_ENABLED=true/' .env
   ```
2. A API da Moonshot é **OpenAI-compatible**. No Open WebUI: **Admin → Settings → Connections → +**,
   base URL `https://api.moonshot.ai/v1`, a API key, e selecione o model id validado.
3. Seleção **manual** entre modelos locais e Kimi (sem fallback automático para a nuvem).

## Variáveis (.env)
```
KIMI_ENABLED=false
MOONSHOT_API_KEY=
MOONSHOT_BASE_URL=https://api.moonshot.ai/v1
# MOONSHOT_MODEL=<validar na doc oficial>
```

## Regras
- Não implementar fallback automático para a nuvem.
- Não enviar documentos da knowledge base, código privado ou dados pessoais ao Kimi sem autorização explícita.
- Deixe desligado quando não estiver usando (evita custo acidental).
