# Workshop Dynamic Wallpaper

Morning light falls across the workbench, shifts toward the table saw in the afternoon, then fades until the task lamp is the only light in the shop.

[![The workshop in morning light, golden hour, blue hour, and lamplight](preview/workshop.jpg)](preview/Workshop-Preview.mp4?raw=true)

[Watch the 20-second preview](preview/Workshop-Preview.mp4?raw=true) · [See all 16 lighting stages](Workshop-Guide.md#lighting-schedule)

## Choose a wallpaper

Both files contain the same 16 scenes at 3840 × 2400. Each is a native macOS Dynamic Desktop wallpaper and works on its own without a background app.

| Download | When the light changes |
| --- | --- |
| [Workshop Solar](wallpapers/Workshop-Solar.heic?raw=true) | Follows the sun at your location. On short winter days the sun may stay too low for the brightest scenes. |
| [Workshop Clock](wallpapers/Workshop-Clock.heic?raw=true) | Follows a fixed local schedule. The lamp lights the room alone from 8 PM to 5 AM. |

## Set it up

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
