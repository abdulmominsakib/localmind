import fs from 'node:fs/promises';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';

const execute = promisify(execFile);
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const assets = path.join(root, 'docs/store-assets/app-store-localized');
const before = JSON.parse(await fs.readFile(path.join(root, 'docs/store-assets/app-store-before-spacing/manifest.json'), 'utf8'));
const next = JSON.parse(await fs.readFile(path.join(assets, 'manifest.json'), 'utf8'));
let consecutiveValidReads = 0;
for (let pass = 1; pass <= 8; pass++) {
  try { await execute(process.execPath, ['docs/app-store/scripts/verify-asc.mjs'], { cwd: root, maxBuffer: 32 * 1024 * 1024 }); }
  catch (error) { if (error.code !== 1) throw error; }
  const report = JSON.parse(await fs.readFile(path.join(root, 'docs/app-store/publish-report.json'), 'utf8'));
  if (report.valid) {
    consecutiveValidReads++;
    console.log(`Verified ${report.screenshotCount} screenshots: clean read ${consecutiveValidReads}/2`);
    if (consecutiveValidReads === 2) {
      await fs.writeFile(path.join(assets, 'receipts/spacing-revision/stable-verification.json'), JSON.stringify({ checkedAt: report.checkedAt, consecutiveValidReads, screenshots: report.screenshotCount }, null, 2) + '\n');
      process.exit(0);
    }
    await new Promise(resolve => setTimeout(resolve, 15000));
    continue;
  }
  consecutiveValidReads = 0;
  const remote = JSON.parse(await fs.readFile(path.join(assets, 'remote-screenshots.json'), 'utf8'));
  const plan = [];
  for (const locale of remote.localizations) for (const set of locale.sets) {
    const type = set.set.attributes.screenshotDisplayType.replace(/^APP_/, '');
    const expected = next.screenshots.filter(image => image.type === type && image.locale === locale.locale);
    for (const image of set.screenshots) {
      if (expected.some(value => value.md5 === image.attributes.sourceFileChecksum)) continue;
      const previous = before.screenshots.find(value => value.type === type && value.locale === locale.locale && value.file === image.attributes.fileName && value.md5 === image.attributes.sourceFileChecksum);
      if (!previous) throw new Error(`Unexpected image ${image.id}; refusing cleanup`);
      plan.push({ id: image.id, locale: locale.locale, type, oldMd5: previous.md5 });
    }
  }
  if (!plan.length) throw new Error(`Verification failed without known old images: ${report.errors.join('; ')}`);
  await fs.writeFile(path.join(assets, `receipts/spacing-revision/reconciliation-${pass}.json`), JSON.stringify(plan, null, 2) + '\n');
  for (const image of plan) {
    const result = JSON.parse((await execute('asc', ['screenshots', 'delete', '--id', image.id, '--confirm', '--output', 'json'])).stdout);
    if (!result.deleted) throw new Error(`Could not remove old image ${image.id}`);
  }
  console.log(`Pass ${pass}: removed ${plan.length} known old images; revised images preserved`);
}
throw new Error('Screenshot verification did not stabilize after eight passes');
