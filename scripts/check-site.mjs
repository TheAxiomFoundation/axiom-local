/**
 * Check the finished site in serve/local, before it can go live: the browser
 * engine starts, and the corpus is whole. scripts/build-site.sh runs this last.
 */
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { moduleUrl, resolveClosure } from "../src/lib/corpus.ts";

const site = resolve(import.meta.dir, "../serve/local");
const read = (path) => readFileSync(`${site}/${path}`);

// The page loads the engine as these two files (src/lib/engine/load.ts).
const engine = await import(`${site}/engine/axiom_rules_engine_wasm.js`);
engine.initSync({ module: read("engine/axiom_rules_engine_wasm_bg.wasm") });

const manifest = JSON.parse(read("corpus/manifest.json"));
const lock = JSON.parse(readFileSync(resolve(import.meta.dir, "../corpus.lock.json"), "utf8"));
if (JSON.stringify(manifest.sources) !== JSON.stringify(lock.sources)) {
  throw new Error("the manifest and corpus.lock.json name different sources");
}

const { modules } = manifest;
const missing = modules.filter(({ target }) => !existsSync(`${site}${moduleUrl(target)}`));
if (modules.length === 0 || missing.length > 0) {
  throw new Error(`${missing.length} of ${modules.length} law modules are missing`);
}
// SNAP's monthly allotment, with everything it imports.
const snap = "us:regulations/7-cfr/273/10";
resolveClosure(manifest, snap);
if (modules.find(({ target }) => target === snap).headline !== "snap_monthly_allotment") {
  throw new Error(`${snap} has another headline than snap_monthly_allotment`);
}

console.log(`check-site: engine ${engine.engine_version()} starts, ${modules.length} law modules are there`);
