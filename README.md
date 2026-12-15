# Workshop Dynamic Wallpaper

Morning light falls across the workbench, shifts toward the table saw in the afternoon, then fades until the task lamp is the only light in the shop.

## Install on macOS

Paste this into Terminal to install **Workshop Solar** and set it on your primary display.

```sh
curl -fsSL https://raw.githubusercontent.com/wesleygrimes/workshop-dynamic-wallpaper/main/install.sh | sh
```

Prefer fixed hours? This version switches to lamplight at 8 PM and starts the morning at 5 AM.

```sh
curl -fsSL https://raw.githubusercontent.com/wesleygrimes/workshop-dynamic-wallpaper/main/install.sh | sh -s -- --clock
```

The [installer](install.sh) downloads one HEIC to `~/Pictures/Workshop/`, checks its SHA-256, then asks macOS to apply it. It reuses a matching file and leaves a different file at the same path alone. No `sudo`, developer tools, or background app required.

To set every connected display, end the command with `| sh -s -- --all-displays`. To save the file without changing your desktop, use `| sh -s -- --download-only`. Either option can follow `--clock`.

If macOS shows a still, select **Dynamic** in **System Settings → Wallpaper**. To uninstall, select another wallpaper and delete the downloaded HEIC.

## Preview

[![The workshop in morning light, golden hour, blue hour, and lamplight](preview/workshop.jpg)](preview/Workshop-Preview.mp4?raw=true)

[Watch the 20-second preview](preview/Workshop-Preview.mp4?raw=true) · [See all 16 lighting stages](Workshop-Guide.md#lighting-schedule)

## Manual installation

Both files contain the same 16 scenes at 3840 × 2400. Each is a native macOS Dynamic Desktop wallpaper and works on its own without a background app.

| Download | When the light changes |
| --- | --- |
| [Workshop Solar](wallpapers/Workshop-Solar.heic?raw=true) | Follows the sun at your location. On short winter days the sun may stay too low for the brightest scenes. |
| [Workshop Clock](wallpapers/Workshop-Clock.heic?raw=true) | Follows a fixed local schedule. The lamp lights the room alone from 8 PM to 5 AM. |

1. Save one HEIC in a permanent folder, such as Pictures.
2. Open **System Settings → Wallpaper** and drag the HEIC onto the wallpaper thumbnail.
3. If a style menu appears, choose **Dynamic**.

The video compresses the day into 20 seconds. On the desktop, macOS selects a still scene for each part of the day. The [guide](Workshop-Guide.md) covers installation, the full schedule, and the original lighting prompts.

## Rebuild on macOS

The [artwork](artwork/) directory contains the 12 relit illustrations. The build aligns them, blends the intermediate lighting, upscales the frames, and encodes both HEICs and the video preview. It needs Xcode Command Line Tools, libpng, and pkg-config.

With Homebrew and the command line tools installed, run these commands from the repository root.

```sh
brew install libpng pkgconf
./build.sh
```

The script writes to `build/` and leaves the checked-in downloads untouched. Allow about 1.5 GB of temporary disk space. The script checks the schedules, decodes and compares all 16 frames in each HEIC, and verifies all 600 frames of the preview.

To adjust timing, edit the clock entries or solar thresholds in [pack.swift](src/pack.swift). The [validation checks](src/validate.swift) expect the scene order and overnight hours shown in the guide.
