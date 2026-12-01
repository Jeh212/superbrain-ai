# docs/ASSISTANTS.md — os 4 assistentes

System prompts versionados em `prompts/`. Modelos definidos pelo benchmark (`benchmarks/BENCHMARK-REPORT.md`).

| Assistente | Modelo base | Prompt |
|---|---|---|
| AI Engineering Tutor | `deepseek-r1:8b` (raciocínio) | `prompts/ai-tutor.md` |
| Senior Software Engineer | `qwen2.5-coder:7b` (código) | `prompts/software-engineer.md` |
| System Design Mentor | `deepseek-r1:8b` (raciocínio) | `prompts/system-design-mentor.md` |
| Code Reviewer | `qwen2.5-coder:7b` (código) | `prompts/code-reviewer.md` |

## Opção A — automático (API)  ⟵ recomendado
1. Open WebUI → **Settings → Account → API Keys → Create**.
2. Guarde a chave no `.env` sem passar pelo histórico:
   ```bash
   cd ~/superbrain-ai-lab && read -rsp 'OW API key: ' K && echo "OW_API_KEY=$K" >> .env && unset K && echo ok
   ```
3. Rode: `configs/open-webui/setup-assistants.sh` → cria os 4 presets.

## Opção B — manual (UI)
Para cada assistente: **Workspace → Models → +**, escolha o **Base Model** da tabela, cole o **System Prompt**
do arquivo correspondente em `prompts/`, salve com o nome indicado.

## Uso
No seletor de modelos do chat, escolha o assistente. Depois de criar as knowledge bases (ver
`docs/KNOWLEDGE-BASE.md`), anexe a coleção relevante a cada assistente para ativar RAG.

> Status: prompts e script prontos. O registro em si é account-scoped → requer sua API key (Opção A) ou
> seus cliques (Opção B). Marcar como validado só após criado e testado na sua conta.
