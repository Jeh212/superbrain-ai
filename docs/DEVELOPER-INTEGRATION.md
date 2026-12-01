# docs/DEVELOPER-INTEGRATION.md

Como consumir a IA local a partir de ferramentas de desenvolvimento.

## Endpoints (testados em 2026-12-01, Ollama 0.33.2)
| Endpoint | Método | Status |
|---|---|---|
| `/api/version` | GET | ✓ |
| `/api/tags` | GET | ✓ (lista modelos) |
| `/api/generate` | POST | ✓ |
| `/api/chat` | POST | ✓ |
| `/api/embed` | POST | ✓ (nomic-embed-text, dim=768) |
| `/v1/models` | GET | ✓ (OpenAI-compat) |
| `/v1/chat/completions` | POST | ✓ (OpenAI-compat, streaming) |

Teste tudo: `scripts/api-test.sh`.

## Acesso a partir do Mac (sem expor o Ollama)
O Ollama escuta só em `127.0.0.1:11434`. Para usar do Mac, abra um túnel SSH:
```bash
ssh -N -L 11434:127.0.0.1:11434 superbrain@superbrain-ms-7c52.tailc1c531.ts.net
# agora http://127.0.0.1:11434 no Mac fala com o Ollama do servidor
```
> Evite expor o Ollama na tailnet como API pública: ele **não tem autenticação** e recusa Host != loopback.

## OpenCode
Não substitui sua config. Copie o bloco `provider.ollama` de `configs/opencode/opencode.example.json`
para `~/.config/opencode/opencode.json` (merge). Usa `@ai-sdk/openai-compatible` → `http://127.0.0.1:11434/v1`.
Modelos recomendados: `qwen2.5-coder:7b` (código), `deepseek-r1:8b` (raciocínio).

## Continue (IDE)
Copie/adapte `configs/continue/config.example.yaml` para `~/.continue/config.yaml`. Inclui chat, edit,
autocomplete (`tabAutocompleteModel`) e embeddings locais (`nomic-embed-text`) para `@codebase`.

## Claude Code
Permanece **independente** e com sua config atual preservada. Não trocar o backend do Claude Code por
Ollama — não há compatibilidade oficial de runtime/modelos garantida; use o Ollama local como ferramenta à parte.

## Exemplo TypeScript (SDK OpenAI, streaming)
Ver `configs/examples/` (`ollama-openai.ts`). `npm i && npx tsx ollama-openai.ts`.

## Tool calling / agentic coding — ressalva
Nem todo modelo local tem tool calling confiável. `qwen2.5-coder:7b` e `qwen3:8b` suportam function/tool
calling via API, mas a confiabilidade em fluxos agênticos é menor que a de modelos cloud. Se um modelo
falhar em tool calling, use-o só para chat/análise/geração de código assistida.
