# Google Play localization

`localizations.json` is the canonical store copy and screenshot-caption source.
The app name retains the existing Ollama and LM Studio product keywords. Short
and full descriptions use localized AI, chat, voice and on-device terminology.
The English description also describes the current on-device features and limits
encryption claims to optional S3 synchronization.

Locales: `en-GB`, `en-US`, `es-ES`, `es-419`, `pt-BR`, `fr-FR`, `de-DE`, `hi-IN`, `bn-BD`,
`ar`, `ja-JP`, `ko-KR`, `ru-RU`, `zh-CN`, `zh-TW`, `it-IT`, `tr-TR`.

US English has its own listing and American English description wording. Its
marketing captions match the UK English captions, so both use the same English
creatives. Both locales are available separately in the studio locale selector.

## Reproduce the assets

Run from the repository root, using the installed screenshot-studio dependencies:

```sh
node docs/google-play/scripts/prepare-localizations.mjs
cd docs/screenshot-studio
bun dev --hostname 127.0.0.1 --port 3000
```

In another terminal at the repository root:

```sh
node docs/google-play/scripts/export-studio.mjs
node docs/google-play/scripts/stage-assets.mjs /path/to/backed-up/icon.png
gplay validate listing --dir docs/google-play/metadata
gplay validate screenshots --dir docs/store-assets/google-play-localized
```

The export script operates the studio's existing **Export bundle** action. It
uses the existing renderer, connected canvas, font handling and RGB PNG encoder.
It exports seven 1080×1920 phone images per locale and a 1024×500 feature graphic.
The staged tree is compatible with `gplay sync import-listings` and
`gplay sync import-images`. The image manifest records dimensions, byte counts
and SHA-256 hashes for comparison with Play.

After importing into a Play edit, run
`node docs/google-play/scripts/verify-play.mjs <edit-id>` to compare every listing
field, image count, screenshot order and image hash with the local sources.
Validate the edit with `gplay edits validate` before committing it. Existing
phone sets need to be backed up and replaced instead of appending another seven
images to the eight-image limit.

## Capture and review notes

Marketing headlines and labels are localized. The underlying app captures remain
English. They are shared Flutter UI captured for the existing studio, cropped to
remove iOS system chrome. The chat panel ends above the native keyboard. The
Android on-device slide uses an app-icon graphic instead of an Apple MLX catalog
capture, because Apple MLX is unavailable on Android. The original Apple assets
and iPhone deck remain available in the studio.

The studio saves its pre-localization state to
`docs/screenshot-studio/exports/before-play-localization.json`. Generated images,
contact sheets, upload staging and remote backups live in the existing ignored
`docs/screenshot-studio/exports/` and `docs/store-assets/` directories. Listing
text under `metadata/` is kept separately for review and version control.

Check every locale's contact sheet before an upload, particularly line breaks,
right-to-left text, Indic-script marks and CJK wrapping. New wording should also
be reviewed for meaning, supported features and provider-cost disclosures.
