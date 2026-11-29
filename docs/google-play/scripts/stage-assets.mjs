import fs from "node:fs/promises";
import path from "node:path";
import { createHash } from "node:crypto";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const studio = path.join(root, "docs/screenshot-studio");
const require = createRequire(path.join(studio, "package.json"));
const sharp = require("sharp");
const source = JSON.parse(await fs.readFile(path.join(root, "docs/google-play/localizations.json"), "utf8"));
const exported = path.join(studio, "exports/google-play-localized/rendered/android");
const destination = path.join(root, "docs/store-assets/google-play-localized");
const icon = process.argv[2];
if (!icon) throw new Error("Usage: node stage-assets.mjs <backed-up Play icon.png>");
const manifest = { packageName: "pro.momin.localmind", locales: Object.keys(source.locales), files: [] };
for (const [locale, text] of Object.entries(source.locales)) {
  const target = path.join(destination, locale);
  await fs.mkdir(target, { recursive: true });
  for (const file of ["title.txt", "short_description.txt", "full_description.txt"]) {
    await fs.copyFile(path.join(root, "docs/google-play/metadata", locale, file), path.join(target, file));
  }
  const phoneSource = path.join(exported, "android/1080x1920", text.studioLocale);
  const files = (await fs.readdir(phoneSource)).filter(file => file.endsWith(".png")).sort();
  if (files.length !== 7) throw new Error(`${locale}: expected seven phone screenshots`);
  const phoneTarget = path.join(target, "images/phoneScreenshots");
  await fs.mkdir(phoneTarget, { recursive: true });
  for (const file of files) await fs.copyFile(path.join(phoneSource, file), path.join(phoneTarget, file));
  if (locale !== "en-GB") {
    const graphicSource = path.join(exported, "feature-graphic/1024x500", text.studioLocale);
    const graphic = (await fs.readdir(graphicSource)).find(file => file.endsWith(".png"));
    if (!graphic) throw new Error(`${locale}: missing feature graphic`);
    await fs.copyFile(path.join(graphicSource, graphic), path.join(target, "images/featureGraphic.png"));
    await fs.copyFile(icon, path.join(target, "images/icon.png"));
  }
  const images = [...files.map(file => path.join(phoneTarget, file)), ...(locale === "en-GB" ? [] : [path.join(target, "images/featureGraphic.png"), path.join(target, "images/icon.png")])];
  for (const file of images) {
    const data = await fs.readFile(file);
    const metadata = await sharp(data).metadata();
    const type = file.includes("phoneScreenshots") ? "phoneScreenshots" : path.basename(file, ".png");
    const expected = type === "phoneScreenshots" ? [1080, 1920] : type === "featureGraphic" ? [1024, 500] : [512, 512];
    if (metadata.width !== expected[0] || metadata.height !== expected[1]) throw new Error(`Wrong dimensions: ${file}`);
    if (type !== "icon" && metadata.hasAlpha) throw new Error(`Alpha channel: ${file}`);
    if (data.length > 8 * 1024 * 1024) throw new Error(`File larger than 8 MB: ${file}`);
    manifest.files.push({ locale, type, file: path.relative(destination, file), width: metadata.width, height: metadata.height, bytes: data.length, sha256: createHash("sha256").update(data).digest("hex") });
  }
}
await fs.writeFile(path.join(destination, "asset-manifest.json"), `${JSON.stringify(manifest, null, 2)}\n`);
console.log(`Staged ${manifest.locales.length} listings and ${manifest.files.length} images in ${destination}`);
