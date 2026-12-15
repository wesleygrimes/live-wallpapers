# Build Blue Ridge Workshop for macOS

If you only want the wallpaper, [download Solar or Clock](https://github.com/wesleygrimes/live-wallpapers/tree/main/blue-ridge-workshop#choose-a-schedule).

To rebuild it, use a Mac with Xcode Command Line Tools, libpng, and pkg-config. Allow about 1.5 GB of temporary space. With Homebrew installed, run these commands from the repository root.

```sh
brew install libpng pkgconf
./blue-ridge-workshop/macos/build.sh
```

The build writes two HEIC files and the MP4 preview to `blue-ridge-workshop/macos/build/`. It leaves the published files alone.

## Change the light

- [align.cpp](src/align.cpp) uses the edges of the morning scene to line up the [12 illustrations](../artwork/). It preserves the linework when it upscales them.
- [compose.cpp](src/compose.cpp) blends the light around the lamp, windows, and back wall to produce 16 frames.
- [pack.swift](src/pack.swift) sets the clock times, sun angles, and light and dark stills. Frame 0 is the morning thumbnail. Frame 10 is lamplight.
- [validate.swift](src/validate.swift) walks both schedules and checks each decoded HEIC frame against its source. If you change the night hours or scene order, update these checks and the [schedule](https://github.com/wesleygrimes/live-wallpapers/tree/main/blue-ridge-workshop#lighting-schedule).
- [preview.mm](src/preview.mm) creates a 20-second video from the decoded frames and checks all 600 video frames.

The installer verifies the published HEIC bytes. If you publish a new build, update the pinned commit and hashes in [the installer](../../install.sh).
