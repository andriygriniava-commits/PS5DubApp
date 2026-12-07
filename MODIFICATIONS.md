# Notice of modifications

This repository is a modified version of **iPlay5** (https://github.com/reefbarman/iPlay5),
which is licensed under AGPL-3.0-only and is itself based on chiaki-ng and Chiaki (AGPL-3.0)
and includes Takion v20 support ported from P5M (AGPL-3.0).

The licence texts and copyright notices of the original authors are kept unchanged
(see `LICENSE`, `App/Resources/Licenses` and About > Licences in the app).

## What was changed (first modification dated 2026-12-06)

Changes made by the author of this fork on 2026-12-06 and later. Exact per-line history is in the git log.

- `.github/workflows/build-fork.yml` - added (manual/push unsigned IPA build for this fork).
- `.github/workflows/release.yml` - artifact name changed from `iPlay5.ipa` to `AUREVO.ipa`.
- `project.yml` - app name (AUREVO), product name, permission texts, dependency on the separate package PS5DubKit.
- `Config/Signing.xcconfig`, `scripts/package-ipa.sh` - bundle identifier and output names changed.
- `App/Info.plist` - app display name and permission texts changed.
- `App/Streaming/StreamSession.swift` - each decoded video frame is also passed to PS5DubKit (one added call); an option to keep the game audio muted.
- `App/Simple/*` - new simple user interface (account, console, dubbing screen) replacing the original game screens.
- `App/Resources/*/InfoPlist.strings`, `App/Assets.xcassets` - app name texts (en, uk) and a new app icon.
- Removed the original game screens and their assets (`StreamView`, `SettingsView`, `ConsoleListView`, `ControlsGuideView`, `ControllerTestView`, `ControllerScene`, `ControllerSceneView`, `DualSense.usdz`, `VirtualControlsGuide.png`); the Remote Play engine itself is unchanged.
- `App/Views/AboutViews.swift` (About is a single row opening its own page; a no-warranty sentence added), `App/Views/AddConsoleView.swift`, `App/Views/PSNSignInView.swift`, `App/Models/DeviceLayout.swift` - texts translated (en, uk), neutral wording; source link points to this fork; privacy link points to `docs/privacy.md` of this fork.
- `docs/privacy.md` - paragraph added about subtitle text being sent to Google Gemini when the optional Gemini mode is used.

## Separate code (not copied from the projects above)

Subtitle recognition, translation and voice are in the separate package **PS5DubKit**
(https://github.com/andriygriniava-commits/PS5DubKit), written independently.
It contains no code copied from iPlay5, chiaki-ng, Chiaki or P5M.

## Not affiliated

Not affiliated with or endorsed by Sony Interactive Entertainment, reefbarman (iPlay5), or the chiaki-ng project.
