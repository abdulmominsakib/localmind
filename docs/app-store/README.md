# App Store localization

Store listing localization for LocalMind (`6777025480`), prepared with ASC CLI for the iOS **1.9.1 draft**. These listing changes become public with the next approved iOS release. This workflow does not upload a binary or submit the version for review.

## Included

- 17 locales: `en-US`, `en-GB`, `es-ES`, `es-MX`, `pt-BR`, `fr-FR`, `de-DE`, `hi`, `bn-BD`, `ar-SA`, `ja`, `ko`, `ru`, `zh-Hans`, `zh-Hant`, `it`, `tr`.
- Localized descriptions, subtitles, keywords, promotional text, and iOS release notes; the brand name and existing support/privacy URLs are preserved.
- Seven marketing screenshots per locale in each of three existing display slots: `APP_IPHONE_67` (1320×2868), `APP_IPHONE_65` (1284×2778), and `APP_IPAD_PRO_3GEN_129` (2064×2752): **357 screenshots**.
- Native Apple captures rendered through `docs/screenshot-studio`, with translated captions. The captured app interface remains English. The iPad deck uses its actual MCP tool screen in place of the iPhone voice screen.

## Files

- `localizations.json`: combined copy and remote draft identifiers.
- `metadata/app-info/<locale>.json`: canonical ASC app information.
- `metadata/version/1.9.1/<locale>.json`: canonical ASC version metadata.
- `studio-project.json`: reproducible iPhone/iPad studio project.
- `publish-report.json`: remote field, screenshot checksum, order, dimensions, and processing verification.
- `scripts/prepare-localizations.mjs`: adapts the Google Play copy for Apple, writes canonical metadata and the studio project, and checks all text limits. Keywords also fit a conservative 100-byte UTF-8 budget.
- `scripts/export-studio.mjs`: operates the existing editor's Export bundle button with Playwright. Produces 714 PNGs across all studio export sizes and contact sheets for visual review.
- `scripts/stage-assets.mjs`: stages the 357 required PNGs and their MD5/SHA-256 manifest.
- `scripts/verify-asc.mjs`: compares the uploaded metadata and screenshots with local sources.
- `scripts/measure-captions.mjs`: measures all 238 localized iPhone/iPad captions before export. Inspect exported PNGs as well: SVG font fallback can wrap Arabic differently from the editor.
- `scripts/upload-screenshots.mjs`: validates all 51 screenshot sets, previews the replacements, then uploads the three display slots sequentially with eight concurrent image transfers per set.
- `scripts/reconcile-screenshots.mjs`: removes only leftover images matching the preserved old manifest, then requires two clean remote checks 15 seconds apart. This handles old screenshots that remained listed after ASC reported successful replacements.

## Spacing revision

Headings are approximately 28% larger, labels 10% larger, and devices sit closer to the captions. The English iPhone hero gap is approximately 80 canvas pixels (previously 480). The phone is 20% wider; the iPad is 17% wider. Selected translated headlines were shortened to keep the larger text within two lines. Arabic was checked in exported PNGs after correcting font fallback wrapping.

The previous exports and manifest are preserved in `docs/store-assets/app-store-before-spacing/`. Compare `docs/store-assets/app-store-localized/spacing-comparison.png`. Replacement receipts are under `docs/store-assets/app-store-localized/receipts/spacing-revision/`.

After regenerating a complete spacing revision, replace and reconcile with:

```sh
node docs/app-store/scripts/upload-screenshots.mjs
node docs/app-store/scripts/reconcile-screenshots.mjs
```

Reconciliation requires the preserved old manifest and deletes only images matching it. It leaves the revised images intact and fails on unexpected assets.

Large images and backups are intentionally ignored by Git:

- `docs/store-assets/asc-before-localization/`: original live English metadata and all 22 original screenshots.
- `docs/store-assets/asc-draft-before-localization/`: initial draft metadata.
- `docs/store-assets/app-store-localized/`: upload files, validation reports, hashes and remote screenshot records.
- `docs/screenshot-studio/exports/app-store-localized/`: iPhone/iPad ZIPs, rendered images, contact sheets.
- `docs/screenshot-studio/exports/before-app-store-localization.json`: prior Google Play studio state.

## Regenerate

Run from the repository root with Node.js, ASC CLI and Chrome installed. Studio dependencies include Playwright, JSZip and Sharp.

```sh
node docs/app-store/scripts/prepare-localizations.mjs
```

Start the existing studio in a separate terminal:

```sh
cd docs/screenshot-studio
bun dev --hostname 127.0.0.1 --port 3000
```

Then export, stage, and validate:

```sh
node docs/app-store/scripts/export-studio.mjs
node docs/app-store/scripts/stage-assets.mjs
asc metadata validate --dir docs/app-store/metadata
asc screenshots validate --path docs/store-assets/app-store-localized/IPHONE_67/en-US --device-type IPHONE_67
```

Inspect every locale's contact sheets before uploading. The source project uses separate scenes to keep each screenshot understandable when viewed alone.

## Sync the existing draft

Resolve a new editable version and app-info record before reusing this workflow for another release. These commands explicitly select this draft rather than the live app-info record.

```sh
asc metadata push --app 6777025480 --app-info 6034d985-5384-4b3a-bced-bc98e90b806e --version 1.9.1 --platform IOS --dir docs/app-store/metadata --dry-run
asc metadata push --app 6777025480 --app-info 6034d985-5384-4b3a-bced-bc98e90b806e --version 1.9.1 --platform IOS --dir docs/app-store/metadata
```

For each of `IPHONE_67`, `IPHONE_65`, `IPAD_PRO_3GEN_129`, preview the upload with its matching directory. Use `--skip-existing` to resume unchanged assets. A deliberate full replacement uses `--replace --confirm` after preserving the current images.

```sh
asc screenshots upload --app 6777025480 --version-id 8476afb9-81e1-41e7-9eb1-80d40e677717 --path docs/store-assets/app-store-localized/IPHONE_67 --device-type IPHONE_67 --skip-existing --dry-run
asc screenshots upload --app 6777025480 --version-id 8476afb9-81e1-41e7-9eb1-80d40e677717 --path docs/store-assets/app-store-localized/IPHONE_67 --device-type IPHONE_67 --skip-existing --concurrency 4
node docs/app-store/scripts/verify-asc.mjs
```

## Reference

Locale codes were resolved with `asc localizations supported-locales`, and dimensions with `asc screenshots sizes --all`. Apple-specific field guidance: [product page](https://developer.apple.com/app-store/product-page/), [version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information), and [localization](https://developer.apple.com/help/app-store-connect/manage-app-information/localize-app-information/).
