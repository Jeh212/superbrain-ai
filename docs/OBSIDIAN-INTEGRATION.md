# docs/OBSIDIAN-INTEGRATION.md

Usar suas anotações do Obsidian como base de conhecimento — **sem alterar seu vault original**.

## Princípios
- **Nunca** editar o vault original. Trabalhe com uma **cópia de leitura** / diretório de staging.
- Staging: `knowledge/obsidian/` (git-ignored — dados privados não vão para o Git).
- Antes de ingerir, remova arquivos com senhas, tokens, API keys ou dados pessoais/de terceiros.

## Fluxo (manual, incremental)
1. Copie os `.md` desejados para `knowledge/obsidian/<assunto>/`:
   ```bash
   rsync -av --include='*/' --include='*.md' --exclude='*' \
     "/caminho/para/Vault/Estudos/" ~/superbrain-ai-lab/knowledge/obsidian/estudos/
   ```
2. Revise/limpe (remova segredos).
3. Suba os arquivos na coleção **Personal — Obsidian** do Open WebUI (ver `docs/KNOWLEDGE-BASE.md`).
4. Atualização: repita o rsync e reenvie só o que mudou; reindexe a coleção.

## Adicionar um capítulo da Educative à base
1. Crie uma nota a partir do template `knowledge/obsidian/_template-estudo.md`.
2. Preencha com **suas próprias anotações/resumos** (não cole conteúdo protegido/integral da plataforma).
3. Salve em `knowledge/obsidian/educative/` e suba na coleção **Educative — AI Product Engineering**.

> O assistente Tutor (prompt em `prompts/ai-tutor.md`) gera anotações em Markdown já nesse formato.
