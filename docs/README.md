# Working on Live Wallpapers

## Add a scene

Give each scene its own folder beside [`blue-ridge-workshop/`](../blue-ridge-workshop/). Use the same lowercase, hyphenated name for its folder and installer ID. Keep the scene description, downloads and lighting schedule in its README.

| Folder | Contents |
| --- | --- |
| `artwork/` | Source illustrations and notes about how they were made |
| `preview/` | An inline animation, a still for reduced motion and the full preview |
| `macos/` | Native HEIC files and build instructions |

Add `omarchy/` or `iphone/` inside the scene when those editions are ready. Keep the [collection README](../) focused on previews and installation.

For a macOS release, commit `<id>/macos/<id>-solar.heic` and `<id>/macos/<id>-clock.heic` first. In a second commit, append a row to `catalog()` in [install.sh](../install.sh) with the ID, display title, full artwork commit, then the Solar and Clock SHA-256 hashes in that order. Keep the first row in place so existing shortcuts keep selecting Blue Ridge Workshop. The menu appears automatically when it has a second scene.

Run these checks on macOS. The tests use a temporary home folder, local files and a stand-in for the display setter.

```sh
./tests/installer.sh
shellcheck install.sh tests/installer.sh
```

After both commits are public, verify a new scene with `sh install.sh <id> download` and `sh install.sh <id> clock download`. Neither command changes the desktop.

## Replay the install

[asciinema](https://asciinema.org/) recorded the terminal output and timing of a guided Solar download in a temporary home folder. The demo selects **Download only**. Playing the [recording](install.cast?raw=true) runs no commands.

```sh
asciinema play docs/install.cast
```

The README uses a GIF rendered with [agg](https://docs.asciinema.org/manual/agg/) and a still of the last frame for readers who prefer reduced motion. To render the animation again, run this from the repository root with JetBrains Mono installed.

```sh
agg --font-size 24 --line-height 1.30 --fps-cap 25 --last-frame-duration 3 \
  --theme '101b20,f2e8d5,101b20,d76262,b6d579,f0ae69,7aaad5,ae97cc,83b3b5,e8e0d5,53615c,e9968a,bed99a,ffd496,92c2eb,ddb8da,a4d4d5,fff8ed' \
  docs/install.cast docs/install.gif
```

For the mobile version, pass `--cols 52 --rows 24` and write to `docs/install-mobile.gif`. The narrower terminal wraps the command onto two lines.
