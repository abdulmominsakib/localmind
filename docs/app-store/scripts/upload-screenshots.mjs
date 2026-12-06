import fs from 'node:fs/promises';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';

const execute = promisify(execFile);
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const copy = JSON.parse(await fs.readFile(path.join(root, 'docs/app-store/localizations.json'), 'utf8'));
const assets = path.join(root, 'docs/store-assets/app-store-localized');
const receipts = path.join(assets, 'receipts/spacing-revision');
const types = ['IPHONE_67', 'IPHONE_65', 'IPAD_PRO_3GEN_129'];
await fs.mkdir(receipts, { recursive: true });
const run = async args => JSON.parse((await execute('asc', [...args, '--output', 'json'], { cwd: root, maxBuffer: 32 * 1024 * 1024 })).stdout);

const pending = types.flatMap(type => Object.keys(copy.locales).map(locale => ({ type, locale })));
const validations = [];
await Promise.all(Array.from({ length: 4 }, async () => {
  while (pending.length) {
    const { type, locale } = pending.shift();
    const result = await run(['screenshots', 'validate', '--path', path.join(assets, type, locale), '--device-type', type]);
    if (result.errorCount || result.warningCount || result.readyFiles !== 7) throw new Error(`Invalid screenshot set: ${type}/${locale}`);
    validations.push({ type, locale, ...result });
  }
}));
await fs.writeFile(path.join(assets, 'validation.json'), JSON.stringify(validations, null, 2) + '\n');
console.log(`Validated ${validations.length} screenshot sets before remote changes`);

for (const type of types) {
  const args = ['screenshots', 'upload', '--app', copy.appId, '--version-id', copy.versionId, '--path', path.join(assets, type), '--device-type', type];
  const plan = await run([...args, '--replace', '--dry-run']);
  await fs.writeFile(path.join(receipts, `${type}-plan.json`), JSON.stringify(plan, null, 2) + '\n');
  if (plan.localizations.length !== Object.keys(copy.locales).length) throw new Error(`${type}: unexpected locale count in upload plan`);
  console.log(`Replacing ${type}: 119 screenshots across 17 locales`);
  const result = await run([...args, '--replace', '--confirm', '--concurrency', '8']);
  await fs.writeFile(path.join(receipts, `${type}-upload.json`), JSON.stringify(result, null, 2) + '\n');
  const images = result.localizations.flatMap(locale => locale.results);
  if (images.length !== 119 || images.some(image => image.state !== 'COMPLETE')) throw new Error(`${type}: incomplete upload`);
  console.log(`${type}: 119 screenshots COMPLETE`);
}
