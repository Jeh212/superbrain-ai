# Exemplos de consumo da API local

## TypeScript (SDK OpenAI, streaming)
```bash
cd configs/examples
npm install
MODEL=qwen2.5-coder:7b npx tsx ollama-openai.ts
```
No Mac, primeiro abra o túnel SSH:
```bash
ssh -N -L 11434:127.0.0.1:11434 superbrain@superbrain-ms-7c52.tailc1c531.ts.net
```

## curl rápido
```bash
# chat (OpenAI-compat)
curl http://127.0.0.1:11434/v1/chat/completions -H 'content-type: application/json' \
  -d '{"model":"qwen2.5-coder:7b","messages":[{"role":"user","content":"ola"}],"stream":true}'

# embeddings
curl http://127.0.0.1:11434/api/embed -d '{"model":"nomic-embed-text","input":"texto"}'
```
Ver também `scripts/api-test.sh` (testa todos os endpoints de uma vez).
