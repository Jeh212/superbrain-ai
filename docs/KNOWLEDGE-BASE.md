# docs/KNOWLEDGE-BASE.md — RAG local

Usa os recursos nativos de **Knowledge** do Open WebUI + embeddings locais (`nomic-embed-text`, dim 768,
via Ollama). Nada sai do host. Não instalamos Qdrant nesta fase (reavaliar depois se necessário).

## Configuração de embeddings (já aplicada no compose)
```
RAG_EMBEDDING_ENGINE=ollama
RAG_EMBEDDING_MODEL=nomic-embed-text
RAG_OLLAMA_BASE_URL=http://127.0.0.1:11435   # via proxy (Host rewrite)
```
Parâmetros de chunking/top-k ficam em **Admin → Settings → Documents**. Começar conservador:
- Chunk size: **1000**, overlap: **100**
- Top-K: **4** (subir p/ 6 se faltar contexto)
- Hybrid search: opcional (liga BM25 + vetorial)

## Coleções sugeridas (criar em Workspace → Knowledge)
- **Educative — AI Product Engineering** (intent, structured outputs, tool calling, RAG, evals, fine-tuning…)
- **System Design** (distributed systems, Kafka, caching, DB, API design, failure recovery)
- **Software Engineering** (TypeScript, NestJS, React, DDD, Clean Arch, testing)
- **Personal — Obsidian** (suas anotações)
- **Projetos** (coleções separadas por projeto: Nexum, PodSync… — não misturar)

## Ingestão
Formatos: Markdown, TXT, PDF com texto, JSON, CSV, exemplos de código. Suba os arquivos na coleção.
Só materiais que você tem autorização para armazenar. **Não** fazer scraping de conteúdo protegido da
Educative nem contornar paywalls — importe suas próprias anotações/resumos manualmente.

## Validar o RAG
1. Suba `knowledge/system-design/sample-kafka-consumer-groups.md` numa coleção de teste.
2. Anexe a coleção a um chat (ícone de documentos) ou ao assistente.
3. Pergunte algo respondido pelo doc (ex.: "o que acontece se houver mais consumidores que partições?").
4. Verifique: a resposta cita a fonte e bate com o texto. Pergunte algo **fora** do doc e confira se o
   assistente diz que **não encontrou** (os system prompts pedem isso explicitamente).

## Testar separadamente
- **Retrieval**: os chunks certos voltam? (olhe as citações)
- **Geração**: resposta coerente com os chunks?
- **Groundedness**: a resposta está fundamentada no doc, sem invenção?
- **Insufficient context**: quando não há base, o assistente avisa?

## Reindexação
Ao trocar embeddings/chunking, reindexe a coleção (Open WebUI reprocessa os documentos).
