# Rusty Teams Dev for macOS

This experimental branch uses the theme-file work by pbaekgaard in [PR #992](https://github.com/danieldaeschle/rusty-teams/pull/992) at 7c21a19d. The background idea is tracked separately in [issue #1169](https://github.com/danieldaeschle/rusty-teams/issues/1169). The maintainer has not approved this branch for release.

Run `scripts/build-ribbon-dev.sh` on macOS with the upstream build prerequisites, then open `~/Applications/Rusty Teams Dev.app`. The ad-hoc signed app defaults to fictional demo data and reserves the named account `ribbon-dev`. Use demo mode for all screenshots, logs and contributions. Do not use the regular build with that account name. Sign-in is untested and requires explicitly setting RUSTY_TEAMS_DEV_SIGN_IN=1 at launch.

## Theme files

Create `~/Library/Application Support/Rusty Teams Dev/themes/ribbon.toml` with the following contents or use the separate Ribbon Studio exporter.

```toml
name = "Ribbon Studio"
mode = "dark"
background = "#080616"
foreground = "#FAF8FF"
accent = "#FFC1DF"
```

Add an optional pre-dimmed local PNG named `ribbon.png` beside that file. The reader accepts a regular file up to 24 MiB and 4096 pixels per side. The Ribbon Studio exporter flattens the selected PNG or JPEG against the base color with Window tint and scales it to at most 2560 pixels per side. No image path is embedded in the color scheme.

The app selects the Ribbon Studio scheme at launch if present. If added after launch, select it in Settings → Appearance. Choose a different scheme or High contrast to hide the image. Remove the PNG for solid colors. The wallpaper fills the main window and each pop-out chat. Translucent panels reveal a continuous image across the title bar, navigation, sidebar and conversation. Message bubbles use translucent gradients, highlights and shadows. Menus and critical status indicators keep their original surfaces. Anyone who sees your window can see the image, including during screen shares.

Changes developed with OpenAI Codex (GPT-6).
