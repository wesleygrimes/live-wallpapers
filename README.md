# Live Wallpapers

For days when you’d rather be in the mountains, working with your hands.

[Install on macOS](#install-on-macos) · [Download Solar](blue-ridge-workshop/macos/blue-ridge-workshop-solar.heic?raw=true) · [Download Clock](blue-ridge-workshop/macos/blue-ridge-workshop-clock.heic?raw=true)

<picture>
  <source media="(prefers-reduced-motion: reduce)" srcset="blue-ridge-workshop/preview/light-study.jpg">
  <img src="blue-ridge-workshop/preview/day.webp" alt="A day in Blue Ridge Workshop. Morning sun comes through the windows and crosses the bench. At night a single lamp lights the hand tools.">
</picture>

**[Blue Ridge Workshop](blue-ridge-workshop/)** · 3840 × 2400 · macOS Dynamic Desktop

The morning sun catches the curls of wood on the bench. By evening, the ridges outside the window turn blue. Stay a little longer and you’ll be working by lamplight.

The preview fits a day into 15 seconds. On your Mac, the light changes in [16 stages throughout the day](https://github.com/wesleygrimes/live-wallpapers/tree/main/blue-ridge-workshop#lighting-schedule). macOS handles the timing without a background app.

## Install on macOS

Paste this into Terminal.

```sh
curl -fsSL https://github.com/wesleygrimes/live-wallpapers/raw/HEAD/install.sh | sh
```

Choose **Solar** for local sunrise and sunset or **Clock** for a fixed schedule. Then pick **Main display**, **All displays**, or **Download only**. Press Return twice for Solar on your main display, or type `q` to cancel.

<picture>
  <source media="(max-width: 600px) and (prefers-reduced-motion: reduce)" srcset="docs/install-mobile.png">
  <source media="(max-width: 600px)" srcset="docs/install-mobile.gif">
  <source media="(prefers-reduced-motion: reduce)" srcset="docs/install-static.png">
  <img src="docs/install.gif" alt="A terminal replay of the guided installer. Choose 1 for Solar and 3 for Download only. The installer verifies the file and leaves the desktop unchanged.">
</picture>

<sub>Recorded with <a href="https://asciinema.org/">asciinema</a> · <a href="https://github.com/wesleygrimes/live-wallpapers/tree/main/docs#replay-the-install">Replay it in your terminal</a></sub>

The [installer](install.sh) saves one HEIC in `~/Pictures/Live Wallpapers/` and verifies its SHA-256 checksum. No `sudo` or developer tools required.

<details>
<summary>Skip the prompts</summary>

For Solar on all displays, run this command.

```sh
curl -fsSL https://github.com/wesleygrimes/live-wallpapers/raw/HEAD/install.sh | sh -s all
```

For other options, replace the part after the pipe (`|`).

| Action | Solar | Clock |
| --- | --- | --- |
| Set the main display | `sh -s solar` | `sh -s clock` |
| Set all displays | `sh -s all` | `sh -s clock all` |
| Save without applying | `sh -s download` | `sh -s clock download` |

</details>

<details>
<summary>Install by hand or remove the wallpaper</summary>

Save [Solar](blue-ridge-workshop/macos/blue-ridge-workshop-solar.heic?raw=true) or [Clock](blue-ridge-workshop/macos/blue-ridge-workshop-clock.heic?raw=true) in Pictures. Drag the file onto the thumbnail in **System Settings → Wallpaper**. If the scene stays still, select **Dynamic**.

To remove it, choose another wallpaper and delete the HEIC.

</details>

## The collection

Blue Ridge Workshop is the first scene. Omarchy and iPhone editions are planned.

[Explore the artwork](blue-ridge-workshop/artwork/) · [Build the macOS files](blue-ridge-workshop/macos/) · [Add a scene](https://github.com/wesleygrimes/live-wallpapers/tree/main/docs#add-a-scene)
