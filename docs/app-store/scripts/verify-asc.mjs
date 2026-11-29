import fs from 'node:fs/promises';
import path from 'node:path';
import { execFile } from 'node:child_process';
import { promisify } from 'node:util';
import { fileURLToPath } from 'node:url';

const exec = promisify(execFile);
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const directory = path.join(root, 'docs/app-store');
const copy = JSON.parse(await fs.readFile(path.join(directory, 'localizations.json'), 'utf8'));
const manifest = JSON.parse(await fs.readFile(path.join(root, 'docs/store-assets/app-store-localized/manifest.json'), 'utf8'));
const run = async args => JSON.parse((await exec('asc', [...args, '--output', 'json'], { maxBuffer: 32 * 1024 * 1024 })).stdout);
const [version, appInfo, screenshots, versionState] = await Promise.all([
  run(['localizations', 'list', '--version', copy.versionId, '--paginate']),
  run(['localizations', 'list', '--app', copy.appId, '--type', 'app-info', '--app-info', copy.appInfoId, '--paginate']),
  run(['screenshots', 'list', '--version-id', copy.versionId]),
  run(['versions', 'view', '--version-id', copy.versionId]),
]);
await fs.writeFile(path.join(root, 'docs/store-assets/app-store-localized/remote-screenshots.json'), JSON.stringify(screenshots, null, 2) + '\n');
const errors = [];
const locales = [];
for (const [locale, expected] of Object.entries(copy.locales)) {
  const appResource = appInfo.data.find(resource => resource.attributes.locale === locale);
  const versionResource = version.data.find(resource => resource.attributes.locale === locale);
  for (const [scope, resource, values] of [['app-info', appResource, expected.appInfo], ['version', versionResource, expected.version]]) {
    if (!resource) { errors.push(`${scope}/${locale}: missing`); continue; }
    for (const [field, value] of Object.entries(values)) if (resource.attributes[field] !== value) errors.push(`${scope}/${locale}/${field}: mismatch`);
  }
  const media = screenshots.localizations?.find(resource => resource.locale === locale);
  let count = 0;
  for (const type of ['IPHONE_67', 'IPHONE_65', 'IPAD_PRO_3GEN_129']) {
    const planned = manifest.screenshots.filter(image => image.locale === locale && image.type === type);
    const remote = media?.sets.find(set => set.set.attributes.screenshotDisplayType === `APP_${type}`)?.screenshots ?? [];
    if (remote.length !== planned.length) errors.push(`${locale}/${type}: ${remote.length} screenshots, expected ${planned.length}`);
    planned.forEach((image, index) => {
      const resource = remote[index]?.attributes;
      if (!resource) return;
      if (resource.sourceFileChecksum?.toLowerCase() !== image.md5) errors.push(`${locale}/${type}/${index + 1}: checksum or ordering mismatch`);
      if (resource.assetDeliveryState?.state !== 'COMPLETE') errors.push(`${locale}/${type}/${index + 1}: ${resource.assetDeliveryState?.state}`);
      if (`${resource.imageAsset?.width}x${resource.imageAsset?.height}` !== image.dimensions) errors.push(`${locale}/${type}/${index + 1}: dimensions mismatch`);
      count++;
    });
  }
  locales.push({ locale, screenshots: media?.sets.reduce((sum, set) => sum + set.screenshots.length, 0) ?? 0, comparedScreenshots: count });
}
const report = { checkedAt: new Date().toISOString(), appId: copy.appId, appInfoId: copy.appInfoId, version: copy.version, versionId: copy.versionId, versionState: versionState.state, metadataFieldsChecked: Object.values(copy.locales).reduce((sum, locale) => sum + Object.keys(locale.appInfo).length + Object.keys(locale.version).length, 0), localeCount: locales.length, screenshotCount: locales.reduce((sum, locale) => sum + locale.screenshots, 0), displaySetCount: screenshots.localizations.reduce((sum, locale) => sum + locale.sets.length, 0), capturedInterfaceLanguage: 'English', locales, valid: !errors.length, errors };
await fs.writeFile(path.join(directory, 'publish-report.json'), JSON.stringify(report, null, 2) + '\n');
console.log(JSON.stringify(report, null, 2));
if (errors.length) process.exitCode = 1;
