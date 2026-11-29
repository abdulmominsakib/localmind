import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const studio = path.join(root, 'docs/screenshot-studio');
const require = createRequire(path.join(studio, 'package.json'));
const sharp = require('sharp');
const copy = JSON.parse(await fs.readFile(path.join(root, 'docs/app-store/localizations.json'), 'utf8'));
const destination = path.join(root, 'docs/store-assets/app-store-localized');
const configurations = [
  { type: 'IPHONE_67', device: 'iphone', dimensions: '1320x2868' },
  { type: 'IPHONE_65', device: 'iphone', dimensions: '1284x2778' },
  { type: 'IPAD_PRO_3GEN_129', device: 'ipad', dimensions: '2064x2752' },
];
const manifest = { appId: copy.appId, versionId: copy.versionId, version: copy.version, screenshots: [] };
for (const config of configurations) {
  for (const locale of Object.keys(copy.locales)) {
    const input = path.join(studio, 'exports/app-store-localized/rendered/ios', config.device, config.dimensions, locale);
    const files = (await fs.readdir(input)).filter(file => file.endsWith('.png')).sort();
    if (files.length !== 7) throw new Error(`${config.type}/${locale}: expected seven screenshots`);
    const output = path.join(destination, config.type, locale);
    await fs.mkdir(output, { recursive: true });
    for (const file of files) {
      const data = await fs.readFile(path.join(input, file));
      const metadata = await sharp(data).metadata();
      if (`${metadata.width}x${metadata.height}` !== config.dimensions || metadata.hasAlpha) throw new Error(`${locale}/${file}: wrong dimensions or transparency`);
      await fs.writeFile(path.join(output, file), data);
      manifest.screenshots.push({ type: config.type, locale, file, dimensions: config.dimensions, bytes: data.length, md5: crypto.createHash('md5').update(data).digest('hex'), sha256: crypto.createHash('sha256').update(data).digest('hex') });
    }
  }
}
await fs.writeFile(path.join(destination, 'manifest.json'), JSON.stringify(manifest, null, 2) + '\n');
console.log(`Staged ${manifest.screenshots.length} opaque screenshots in ${configurations.length} Apple display slots`);
