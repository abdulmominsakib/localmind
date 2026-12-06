import fs from "node:fs/promises";
import path from "node:path";
import { createRequire } from "node:module";
import { fileURLToPath } from "node:url";

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "../../..");
const directory = path.join(root, "docs/google-play");
const studio = path.join(root, "docs/screenshot-studio");
const require = createRequire(path.join(studio, "package.json"));
const sharp = require("sharp");
const copy = JSON.parse(await fs.readFile(path.join(directory, "localizations.json"), "utf8"));
const projectFile = path.join(studio, "app-store-screenshots.json");
const original = await fs.readFile(projectFile, "utf8");
const backup = path.join(studio, "exports/before-play-localization.json");
await fs.mkdir(path.dirname(backup), { recursive: true });
try { await fs.writeFile(backup, original, { flag: "wx" }); }
catch (error) { if (error.code !== "EEXIST") throw error; }
const project = JSON.parse(original);
if (project.schemaVersion !== 2) throw new Error("Expected the existing schema 2 studio project");
const entries = Object.entries(copy.locales);
for (const [locale, text] of entries) {
  if (Array.from(copy.title).length > 30) throw new Error("Title exceeds 30 characters");
  if (Array.from(text.shortDescription).length > 80) throw new Error(`${locale}: short description exceeds 80 characters`);
  if (Array.from(text.fullDescription).length > 4000) throw new Error(`${locale}: full description exceeds 4000 characters`);
  if (text.labels.length !== 7 || text.headlines.length !== 7) throw new Error(`${locale}: expected seven slides`);
  if ([...text.labels, ...text.headlines, text.tagline].some(value => !value.trim())) throw new Error(`${locale}: empty copy`);
  const destination = path.join(directory, "metadata", locale);
  await fs.mkdir(destination, { recursive: true });
  for (const [file, value] of Object.entries({
    "title.txt": copy.title,
    "short_description.txt": text.shortDescription,
    "full_description.txt": text.fullDescription,
  })) await fs.writeFile(path.join(destination, file), `${value}\n`);
}

project.locales = entries.map(([, text]) => text.studioLocale);
project.locale = "en";
project.device = "android";
for (const device of ["android", "iphone"]) {
  const slides = project.slidesByDevice[device];
  if (slides.length !== 7) throw new Error(`Expected seven existing ${device} slides`);
  slides.forEach((slide, index) => {
    for (const [, text] of entries) {
      slide.label[text.studioLocale] = text.labels[index];
      slide.headline[text.studioLocale] = text.headlines[index];
    }
  });
}

// Use the shared Flutter app content without the iOS status bar or keyboard.
// The original Apple captures and iPhone deck stay available in the studio.
const sources = {
  "02": path.join(studio, "public/screenshots/apple/iphone/en/02.png"),
  "03": path.join(studio, "public/screenshots/apple/iphone/en/03.png"),
  "05": path.join(studio, "public/screenshots/apple/iphone/en/05.png"),
  "06": path.join(root, "docs/raw_ss/19-temporary-chat-model-selection.png"),
  "07": path.join(studio, "public/screenshots/apple/iphone/en/07.png"),
};
const sourceDir = path.join(studio, "public/screenshots/android/phone/en");
await fs.mkdir(sourceDir, { recursive: true });
for (const [number, source] of Object.entries(sources)) {
  const meta = await sharp(source).metadata();
  const top = Math.round(meta.height * 180 / 2868);
  await sharp(source)
    .extract({ left: 0, top, width: meta.width, height: meta.height - top })
    .resize(1080, 2340, { fit: "contain", background: number === "02" ? "#101014" : "#fafafa" })
    .flatten({ background: "#fafafa" }).removeAlpha().png()
    .toFile(path.join(sourceDir, `${number}.png`));
}
const slides = project.slidesByDevice.android;
slides.forEach((slide, index) => {
  if (index !== 3) slide.screenshot = `/screenshots/android/phone/en/${String(index + 1).padStart(2, "0")}.png`;
});
// The chat crop ends above the native keyboard. Show it as an app panel rather
// than stretching a partial capture into a full phone screen.
await sharp(path.join(root, "docs/raw_ss/01-chat-lfm2-reverse-string.png"))
  .extract({ left: 0, top: 180, width: 1320, height: 1620 })
  .ensureAlpha()
  .composite([{ input: Buffer.from('<svg width="1320" height="1620"><rect width="1320" height="1620" rx="48" fill="white"/></svg>'), blend: "dest-in" }])
  .png().toFile(path.join(sourceDir, "chat-panel.png"));
slides[0].layout = "no-device";
slides[0].screenshot = "";
slides[0].transforms = { caption: { x: 64, y: 150, width: 952, height: 500 } };
slides[0].imageElements = [{
  id: "real-chat-panel", src: "/screenshots/android/phone/en/chat-panel.png", fit: "contain",
  transform: { x: 140, y: 770, width: 800, height: 982, zIndex: 3 },
}];
slides[1].typography = { headlineScale: 0.70 };
slides[1].transforms = {
  caption: { x: 64, y: 120, width: 952, height: 500 },
  device: { x: 260, y: 660, width: 560, height: 1213 },
};
for (const index of [2, 4, 6]) slides[index].transforms = {
  caption: { x: 64, y: 1260, width: 952, height: 570 },
  device: { x: 240, y: -140, width: 600, height: 1300 },
};
slides[5].transforms = {
  caption: { x: 64, y: 130, width: 952, height: 500 },
  device: { x: 230, y: 570, width: 620, height: 1343 },
};
// The former model-catalog capture showed Apple MLX, which Android doesn't offer.
// A typography slide communicates the real on-device feature without that UI.
slides[3].layout = "no-device";
slides[3].screenshot = "";
slides[3].transforms = { caption: { x: 64, y: 430, width: 952, height: 560 } };
slides[3].imageElements = [{
  id: "localmind-app-icon", src: "/app-icon.png", fit: "contain",
  transform: { x: 370, y: 1110, width: 340, height: 340, zIndex: 3 },
}];
const graphic = project.slidesByDevice["feature-graphic"][0];
graphic.headline = Object.fromEntries(entries.map(([, text]) => [text.studioLocale, text.tagline]));
graphic.inverted = true;
await fs.writeFile(projectFile, `${JSON.stringify(project, null, 2)}\n`);
console.log(`Prepared ${entries.length} listings and ${entries.length} studio locales`);
console.log(`Original studio project: ${backup}`);
