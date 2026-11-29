import fs from "node:fs/promises";
import path from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const studio = path.join(root, "docs/screenshot-studio");
const require = createRequire(path.join(studio, "package.json"));
const { chromium } = require("playwright");
const JSZip = require("jszip");
const sharp = require("sharp");
const copy = JSON.parse(await fs.readFile(path.join(root, "docs/app-store/localizations.json"), "utf8"));
const selectedLocales = process.env.STUDIO_LOCALES?.split(",").filter(Boolean);
const projectFile = path.join(studio, "app-store-screenshots.json");
const originalProject = selectedLocales ? await fs.readFile(projectFile, "utf8") : null;
if (selectedLocales) {
  for (const locale of selectedLocales) if (!copy.locales[locale]) throw new Error(`Unknown locale: ${locale}`);
  copy.locales = Object.fromEntries(selectedLocales.map(locale => [locale, copy.locales[locale]]));
  const project = JSON.parse(originalProject);
  project.locales = selectedLocales;
  project.locale = selectedLocales[0];
  await fs.writeFile(projectFile, JSON.stringify(project, null, 2) + "\n");
}
const output = process.env.STUDIO_OUTPUT_DIR ? path.resolve(process.env.STUDIO_OUTPUT_DIR) : path.join(studio, "exports/app-store-localized");
await fs.mkdir(output, { recursive: true });
const browser = await chromium.launch({ headless: true, channel: "chrome" });
try {
  const page = await browser.newPage({ viewport: { width: 1700, height: 1100 }, acceptDownloads: true });
  page.on("pageerror", error => console.error(`Studio: ${error.message}`));
  await page.goto(process.env.STUDIO_URL || "http://127.0.0.1:3000", { waitUntil: "networkidle", timeout: 60000 });
  await page.getByRole("combobox", { name: "Device", exact: true }).waitFor();
  await page.screenshot({ path: path.join(output, "editor-preview.png") });

  async function exportDevice(label, filename) {
    const device = page.getByRole("combobox", { name: "Device", exact: true });
    if (!(await device.innerText()).includes(label)) {
      await device.click();
      await page.getByRole("option", { name: label, exact: true }).click();
    }
    let last = "";
    const timer = setInterval(async () => {
      try {
        const progress = (await page.getByRole("button").allTextContents()).find(text => /^(\d+\/\d+|Preparing…|Bundling…)$/.test(text));
        if (progress && progress !== last) { console.log(`${label}: ${progress}`); last = progress; }
      } catch { /* browser may be closing */ }
    }, 15000);
    try {
      const download = page.waitForEvent("download", { timeout: 900000 });
      await page.getByRole("button", { name: "Export bundle", exact: true }).click();
      const file = await download;
      await file.saveAs(path.join(output, filename));
      await page.getByRole("button", { name: "Export bundle", exact: true }).waitFor({ timeout: 30000 });
      const warnings = await page.locator('[data-sonner-toast][data-type="error"], [data-sonner-toast][data-type="warning"]').allTextContents();
      if (warnings.length) throw new Error(warnings.join("\n"));
      console.log(`${label}: saved ${filename}`);
      return await JSZip.loadAsync(await fs.readFile(path.join(output, filename)));
    } finally { clearInterval(timer); }
  }
  for (const [device, label, sizes, contactSize] of [
    ["iphone", "iPhone", 4, [198, 430]],
    ["ipad", "iPad", 2, [264, 352]],
  ]) {
    const archive = await exportDevice(label, `${device}.zip`);
    const files = Object.values(archive.files).filter(file => !file.dir && file.name.endsWith(".png"));
    const expected = Object.keys(copy.locales).length * 7 * sizes;
    if (files.length !== expected) throw new Error(`Expected ${expected} ${device} images, got ${files.length}`);
    for (const file of files) {
      const target = path.join(output, "rendered", file.name);
      await fs.mkdir(path.dirname(target), { recursive: true });
      await fs.writeFile(target, await file.async("nodebuffer"));
    }
    for (const locale of Object.keys(copy.locales)) {
      const prefix = `ios/${device}/${device === "iphone" ? "1320x2868" : "2064x2752"}/${locale}/`;
      const selected = files.filter(file => file.name.startsWith(prefix)).sort((a, b) => a.name.localeCompare(b.name));
      if (selected.length !== 7) throw new Error(`Missing ${locale} ${device} screenshots`);
      const [width, height] = contactSize;
      const tiles = await Promise.all(selected.map(async (file, index) => ({
        input: await sharp(await file.async("nodebuffer")).resize(width, height).png().toBuffer(),
        left: index * (width + 8), top: 28,
      })));
      await sharp({ create: { width: 7 * (width + 8), height: height + 48, channels: 3, background: "#888888" } })
        .composite(tiles).png().toFile(path.join(output, `${locale}-${device}-contact.png`));
    }
    console.log(`${label}: extracted ${files.length} PNG files and ${Object.keys(copy.locales).length} contact sheets`);
  }
} finally {
  await browser.close();
  if (originalProject) await fs.writeFile(projectFile, originalProject);
}
