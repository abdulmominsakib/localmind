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
const copy = JSON.parse(await fs.readFile(path.join(root, "docs/google-play/localizations.json"), "utf8"));
const output = path.join(studio, "exports/google-play-localized");
await fs.mkdir(output, { recursive: true });
const browser = await chromium.launch({ headless: true, channel: "chrome" });
try {
  const page = await browser.newPage({ viewport: { width: 1700, height: 1100 }, acceptDownloads: true });
  page.on("pageerror", error => console.error(`Studio: ${error.message}`));
  await page.goto(process.env.STUDIO_URL || "http://127.0.0.1:3000", { waitUntil: "networkidle", timeout: 60000 });
  await page.getByRole("combobox", { name: "Locale", exact: true }).waitFor();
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
  const phone = await exportDevice("Android Phone", "phone.zip");
  const graphics = await exportDevice("Feature Graphic", "feature-graphics.zip");
  const phoneFiles = Object.values(phone.files).filter(file => !file.dir && file.name.endsWith(".png"));
  const graphicFiles = Object.values(graphics.files).filter(file => !file.dir && file.name.endsWith(".png"));
  if (phoneFiles.length !== Object.keys(copy.locales).length * 7) throw new Error(`Unexpected phone export count: ${phoneFiles.length}`);
  if (graphicFiles.length !== Object.keys(copy.locales).length) throw new Error(`Unexpected feature graphic count: ${graphicFiles.length}`);
  await fs.rm(path.join(output, "rendered"), { recursive: true, force: true });
  for (const archive of [phone, graphics]) {
    for (const file of Object.values(archive.files).filter(file => !file.dir)) {
      const target = path.join(output, "rendered", file.name);
      await fs.mkdir(path.dirname(target), { recursive: true });
      await fs.writeFile(target, await file.async("nodebuffer"));
    }
  }
  for (const [locale, text] of Object.entries(copy.locales)) {
    const prefix = `android/android/1080x1920/${text.studioLocale}/`;
    const files = phoneFiles.filter(file => file.name.startsWith(prefix)).sort((a, b) => a.name.localeCompare(b.name));
    const tiles = await Promise.all(files.map(async (file, index) => ({
      input: await sharp(await file.async("nodebuffer")).resize(216, 384).png().toBuffer(),
      left: index * 224, top: 32,
    })));
    await sharp({ create: { width: 1568, height: 432, channels: 3, background: "#888888" } })
      .composite(tiles).png().toFile(path.join(output, `${locale}-contact.png`));
  }
  await page.getByRole("combobox", { name: "Device", exact: true }).click();
  const restored = page.waitForResponse(response => {
    if (!response.url().endsWith("/api/project") || response.request().method() !== "POST") return false;
    return response.request().postDataJSON()?.device === "android";
  }, { timeout: 10000 });
  await page.getByRole("option", { name: "Android Phone", exact: true }).click();
  if (!(await restored).ok()) throw new Error("Could not save the restored Android editor view");
  console.log(`Complete: ${phoneFiles.length} phone images and ${graphicFiles.length} feature graphics`);
} finally { await browser.close(); }
