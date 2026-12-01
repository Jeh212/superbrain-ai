/**
 * Exemplo: consumir a API local do Ollama via SDK OpenAI, com streaming.
 *
 *   npm i      # instala 'openai'
 *   # localmente no servidor: baseURL http://127.0.0.1:11434/v1
 *   # do Mac: abra um túnel  ssh -N -L 11434:127.0.0.1:11434 superbrain@superbrain-ms-7c52.tailc1c531.ts.net
 *   npx tsx ollama-openai.ts
 */
import OpenAI from "openai";

const client = new OpenAI({
  baseURL: process.env.OLLAMA_BASE_URL ?? "http://127.0.0.1:11434/v1",
  apiKey: "ollama", // Ollama ignora a chave, mas o SDK exige algo não-vazio
});

const MODEL = process.env.MODEL ?? "qwen2.5-coder:7b";

async function main() {
  const stream = await client.chat.completions.create({
    model: MODEL,
    stream: true,
    messages: [
      { role: "system", content: "Você é um Senior Software Engineer. Seja conciso." },
      { role: "user", content: "Escreva uma função TypeScript isEven(n: number): boolean." },
    ],
  });

  process.stdout.write(`\n[${MODEL}] `);
  for await (const chunk of stream) {
    process.stdout.write(chunk.choices[0]?.delta?.content ?? "");
  }
  process.stdout.write("\n");
}

main().catch((err) => {
  console.error("Erro:", err?.message ?? err);
  process.exit(1);
});
