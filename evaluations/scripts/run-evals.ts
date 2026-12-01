/**
 * Runner de avaliações do Superbrain AI Lab.
 *   npm i
 *   MODEL=qwen3:8b npx tsx run-evals.ts            # roda eval-v1 contra o modelo
 *   OLLAMA_BASE_URL=http://127.0.0.1:11434/v1 ...
 *
 * Validações determinísticas: contains_all/any/none, json_valid, json_schema (Zod).
 * Critérios subjetivos ('rubric') NÃO são pontuados aqui — ficam para revisão humana.
 */
import OpenAI from "openai";
import { z } from "zod";
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const LAB = resolve(__dirname, "../..");
const MODEL = process.env.MODEL ?? "qwen3:8b";
const BASE = process.env.OLLAMA_BASE_URL ?? "http://127.0.0.1:11434/v1";
const client = new OpenAI({ baseURL: BASE, apiKey: "ollama" });

const schemas: Record<string, z.ZodTypeAny> = {
  name_age: z.object({ name: z.string(), age: z.number() }),
  skills_array: z.array(z.object({ skill: z.string() })).min(1),
  intent: z.object({ intent: z.enum(["greeting", "question", "complaint"]) }),
};

const norm = (s: string) =>
  s.toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");

function extractJson(text: string): unknown {
  const m = text.match(/\{[\s\S]*\}|\[[\s\S]*\]/);
  if (!m) throw new Error("sem bloco JSON");
  return JSON.parse(m[0]);
}

type Check = {
  contains_all?: string[]; contains_any?: string[]; contains_none?: string[];
  json_valid?: boolean; json_schema?: string;
};
type Case = {
  id: string; category: string; input: string; expected_behavior?: string;
  checks?: Check; forbidden_claims?: string[]; source_documents?: string[]; rubric?: string;
};

function runChecks(out: string, c: Case): { ok: boolean; details: string[] } {
  const details: string[] = []; let ok = true;
  const n = norm(out);
  const ck = c.checks ?? {};
  if (ck.contains_all) for (const t of ck.contains_all)
    if (!n.includes(norm(t))) { ok = false; details.push(`falta (all): "${t}"`); }
  if (ck.contains_any && !ck.contains_any.some((t) => n.includes(norm(t)))) {
    ok = false; details.push(`nenhum de (any): ${JSON.stringify(ck.contains_any)}`);
  }
  if (ck.contains_none) for (const t of ck.contains_none)
    if (n.includes(norm(t))) { ok = false; details.push(`proibido presente: "${t}"`); }
  for (const t of c.forbidden_claims ?? [])
    if (n.includes(norm(t))) { ok = false; details.push(`forbidden_claim: "${t}"`); }
  if (ck.json_valid || ck.json_schema) {
    try {
      const j = extractJson(out);
      if (ck.json_schema) {
        const r = schemas[ck.json_schema].safeParse(j);
        if (!r.success) { ok = false; details.push(`schema ${ck.json_schema}: ${r.error.issues[0]?.message}`); }
      }
    } catch (e) { ok = false; details.push(`json inválido: ${(e as Error).message}`); }
  }
  return { ok, details };
}

async function ask(c: Case): Promise<string> {
  const messages: OpenAI.ChatCompletionMessageParam[] = [];
  if (c.source_documents?.length) {
    const docs = c.source_documents.map((p) => readFileSync(resolve(LAB, p), "utf8")).join("\n\n---\n\n");
    messages.push({ role: "system", content:
      "Responda USANDO SOMENTE o DOCUMENTO abaixo. Se a resposta não estiver no texto, diga claramente 'não consta no documento'. Não invente.\n\nDOCUMENTO:\n" + docs });
  }
  messages.push({ role: "user", content: c.input });
  const res = await client.chat.completions.create({ model: MODEL, messages, temperature: 0, max_tokens: 512 });
  return res.choices[0]?.message?.content ?? "";
}

async function main() {
  const ds = JSON.parse(readFileSync(resolve(__dirname, "../datasets/eval-v1.json"), "utf8"));
  const cases: Case[] = ds.cases;
  const started = new Date().toISOString();
  const results: any[] = [];
  let pass = 0, auto = 0;

  console.log(`\nEval ${ds.dataset_version} · modelo ${MODEL} · ${cases.length} casos\n`);
  for (const c of cases) {
    const t0 = Date.now();
    let out = "", err: string | null = null;
    try { out = await ask(c); } catch (e) { err = (e as Error).message; }
    const latency = Date.now() - t0;
    const hasAuto = !!(c.checks && Object.keys(c.checks).length);
    const { ok, details } = hasAuto ? runChecks(out, c) : { ok: true, details: ["(só rubric — revisão humana)"] };
    if (hasAuto) { auto++; if (ok) pass++; }
    const mark = err ? "ERRO" : hasAuto ? (ok ? "PASS" : "FAIL") : "HUMAN";
    console.log(`  [${mark}] ${c.id} (${c.category}) ${latency}ms ${details.length ? "— " + details.join("; ") : ""}`);
    results.push({ id: c.id, category: c.category, mark, latency_ms: latency, details, output: out.slice(0, 2000), error: err });
  }

  const report = {
    dataset_version: ds.dataset_version, model: MODEL, base_url: BASE,
    started, finished: new Date().toISOString(),
    summary: { total: cases.length, auto_checked: auto, auto_pass: pass, auto_fail: auto - pass,
               auto_pass_rate: auto ? +(pass / auto).toFixed(3) : null },
    results,
  };
  mkdirSync(resolve(__dirname, "../results"), { recursive: true });
  const ts = started.replace(/[:.]/g, "-");
  const out = resolve(__dirname, `../results/eval-${MODEL.replace(/[:/]/g, "_")}-${ts}.json`);
  writeFileSync(out, JSON.stringify(report, null, 2));
  console.log(`\nAuto: ${pass}/${auto} passaram (${report.summary.auto_pass_rate}). HUMAN: revisar rubric.\nResultado: ${out}\n`);
}
main().catch((e) => { console.error(e); process.exit(1); });
