# Notice of modifications

This repository is a modified version of **iPlay5** (https://github.com/reefbarman/iPlay5),
which is licensed under AGPL-3.0-only and is itself based on chiaki-ng and Chiaki (AGPL-3.0)
and includes Takion v20 support ported from P5M (AGPL-3.0).

The licence texts and copyright notices of the original authors are kept unchanged
(see `LICENSE`, `App/Resources/Licenses` and Settings > About > Licences in the app).

## What was changed (first modification dated 2026-12-06)

Changes made by the author of this fork on 2026-12-06 and later. Exact per-line history is in the git log.

- `.github/workflows/build-fork.yml` - added (manual/push unsigned IPA build for this fork).
- `.github/workflows/release.yml` - artifact name changed from `iPlay5.ipa` to `PS5DubApp.ipa`.
- `project.yml` - app display name, product name, permission texts, dependency on the separate package PS5DubKit.
- `Config/Signing.xcconfig`, `scripts/package-ipa.sh` - bundle identifier and output names changed.
- `App/Info.plist` - app display name and permission texts changed.
- `App/Streaming/StreamSession.swift` - each decoded video frame is also passed to PS5DubKit (one added call).
- `App/Views/StreamView.swift` - subtitle frame overlay from PS5DubKit added (one added view).
- `App/Views/SettingsView.swift` - "Dubbing" settings entry added.
- `App/Views/ConsoleListView.swift`, `App/Views/AboutViews.swift`, `App/Models/DeviceLayout.swift` - app name in titles and texts; source link points to this fork; privacy link points to `docs/privacy.md` of this fork.
- `docs/privacy.md` - paragraph added about subtitle text being sent to Google Gemini when the optional Gemini mode is used.

## Separate code (not copied from the projects above)

Subtitle recognition, translation and voice are in the separate package **PS5DubKit**
(https://github.com/andriygriniava-commits/PS5DubKit), written independently.
It contains no code copied from iPlay5, chiaki-ng, Chiaki or P5M.

## Not affiliated

Not affiliated with or endorsed by Sony Interactive Entertainment, reefbarman (iPlay5), or the chiaki-ng project.
