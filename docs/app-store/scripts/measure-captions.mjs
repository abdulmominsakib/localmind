import fs from 'node:fs/promises';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const require = createRequire(path.join(root, 'docs/screenshot-studio/package.json'));
const { chromium } = require('playwright');
const project = JSON.parse(await fs.readFile(path.join(root, 'docs/app-store/studio-project.json'), 'utf8'));
const browser = await chromium.launch({ channel: 'chrome', headless: true });
try {
  const page = await browser.newPage();
  await page.goto(process.env.STUDIO_URL || 'http://127.0.0.1:3000', { waitUntil: 'networkidle' });
  await page.locator('[data-placeholder="Headline goes here"]').first().waitFor();
  const results = await page.evaluate(async project => {
    await document.fonts.ready;
    const font = getComputedStyle(document.querySelector('[data-placeholder="Headline goes here"]')).fontFamily;
    const results = [];
    for (const [device, width] of [['iphone', 1320], ['ipad', 2064]]) {
      for (const [index, slide] of project.slidesByDevice[device].entries()) {
        for (const locale of project.locales) {
          const box = slide.transforms.caption;
          const holder = document.createElement('div');
          Object.assign(holder.style, { position: 'absolute', left: '-10000px', width: `${box.width}px`, fontFamily: font });
          const label = document.createElement('div');
          label.textContent = slide.label[locale];
          Object.assign(label.style, { fontSize: `${width * .028 * slide.typography.labelScale}px`, fontWeight: '600', letterSpacing: `${width * .0015 * slide.typography.labelScale}px`, textTransform: 'uppercase', whiteSpace: 'nowrap', marginBottom: `${width * .018}px`, minHeight: `${width * .03}px` });
          const headline = document.createElement('div');
          const size = width * .092 * slide.typography.headlineScale * project.scene.headlineScale;
          headline.textContent = slide.headline[locale];
          headline.dir = 'auto';
          Object.assign(headline.style, { fontSize: `${size}px`, fontWeight: `${project.scene.headlineWeight}`, lineHeight: '.96', letterSpacing: `${-width * .001 * slide.typography.headlineScale}px`, whiteSpace: 'pre-wrap' });
          holder.append(label, headline);
          document.body.append(holder);
          const height = holder.getBoundingClientRect().height;
          const lines = Math.round(headline.getBoundingClientRect().height / (size * .96));
          const labelOverflow = label.scrollWidth > box.width;
          const gap = slide.layout === 'device-top' ? box.y - (slide.transforms.device.y + slide.transforms.device.height) : slide.transforms.device.y - box.y - height;
          results.push({ device, slide: index + 1, locale, lines, height: Math.round(height), gap: Math.round(gap), labelOverflow, text: headline.textContent });
          holder.remove();
        }
      }
    }
    return results;
  }, project);
  await fs.writeFile(path.join(root, 'docs/store-assets/app-store-localized/caption-measurements.json'), JSON.stringify(results, null, 2) + '\n');
  const issues = results.filter(row => row.gap < 60 || row.labelOverflow || row.lines > 2);
  console.log(JSON.stringify({ captions: results.length, issues }, null, 2));
} finally { await browser.close(); }
