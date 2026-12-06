import fs from "node:fs/promises";
import path from "node:path";
import { execFile } from "node:child_process";
import { promisify } from "node:util";
import { fileURLToPath } from "node:url";

const execute = promisify(execFile);
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const edit = process.argv[2];
if (!edit) throw new Error("Usage: node verify-play.mjs <edit-id>");
const directory = path.join(root, "docs/store-assets/google-play-localized");
const manifest = JSON.parse(await fs.readFile(path.join(directory, "asset-manifest.json"), "utf8"));
const source = JSON.parse(await fs.readFile(path.join(root, "docs/google-play/localizations.json"), "utf8"));
const base = ["--package", "pro.momin.localmind", "--edit", edit];
async function run(args) {
  const { stdout } = await execute("gplay", [...args, ...base], { maxBuffer: 8 * 1024 * 1024 });
  return JSON.parse(stdout);
}
const listingResult = await run(["listings", "list"]);
const listings = listingResult.listings || [];
const failures = [];
for (const [locale, local] of Object.entries(source.locales)) {
  const remote = listings.find(listing => listing.language === locale);
  if (!remote) { failures.push(`${locale}: missing listing`); continue; }
  for (const [key, expected] of Object.entries({ title: source.title, shortDescription: local.shortDescription, fullDescription: local.fullDescription })) {
    if (remote[key]?.trim() !== expected.trim()) failures.push(`${locale}: ${key} differs`);
  }
}
const groups = new Map();
for (const file of manifest.files) {
  const key = `${file.locale}/${file.type}`;
  if (!groups.has(key)) groups.set(key, []);
  groups.get(key).push(file);
}
const queue = [...groups.entries()];
const checked = [];
let next = 0;
async function worker() {
  while (next < queue.length) {
    const [key, files] = queue[next++];
    const [locale, type] = key.split("/");
    const result = await run(["images", "list", "--locale", locale, "--type", type]);
    const images = result.images || [];
    const expected = files.map(file => file.sha256);
    const actual = images.map(image => image.sha256);
    const matches = expected.length === actual.length && expected.every((hash, index) => hash === actual[index]);
    if (!matches) failures.push(`${key}: count, order or SHA-256 differs`);
    checked.push({ locale, type, count: images.length, matches });
    console.log(`${key}: ${images.length} ${matches ? "verified" : "MISMATCH"}`);
  }
}
await Promise.all(Array.from({ length: 4 }, () => worker()));
const report = { packageName: manifest.packageName, editId: edit, checkedAt: new Date().toISOString(), listingCount: listings.length, verifiedImages: checked.reduce((total, group) => total + group.count, 0), checks: checked.sort((a, b) => `${a.locale}/${a.type}`.localeCompare(`${b.locale}/${b.type}`)), failures };
await fs.writeFile(path.join(directory, `verification-${edit}.json`), `${JSON.stringify(report, null, 2)}\n`);
if (failures.length) throw new Error(failures.join("\n"));
console.log(`Verified ${manifest.locales.length} listing texts and ${report.verifiedImages} images, including screenshot order and SHA-256`);
