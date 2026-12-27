<div align="center">

<img src="docs/images/icon.png" width="128" alt="Kudzu icon">

# Kudzu

**See what is taking up space on your Mac, what has grown, and what is safe to delete.**

![macOS 14+](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)
![Swift 6](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-blue)](LICENSE)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/overview-dark.png">
  <img src="docs/images/overview-light.png" alt="Overview: free space, what the home folder consists of and how much can be freed up">
</picture>

</div>

Kudzu is a native SwiftUI app with no third-party dependencies. It makes no network requests: everything it learns about
your files stays on your Mac. The interface is available in English and Russian.

The name comes from a vine that quietly grows over everything it can reach, much like caches and forgotten folders do.

## Features

### Folder map

Tile area shows the share of a folder, color shows its absolute size: green is under 100 MB, red is 20 GB and up.
Click a folder to go inside.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/folders-dark.png">
  <img src="docs/images/folders-light.png" alt="Folder map: a treemap colored by size next to a list of folders">
</picture>

### What has grown

Scans are saved as snapshots, one per day for up to 30 days of scanning, so you can compare a folder with an earlier day
and see where the space went.
Folders you add to favorites show their change right in the sidebar.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/growth-dark.png">
  <img src="docs/images/growth-light.png" alt="What has grown: folders sorted by how much they grew since an earlier scan">
</picture>

### Cleanup

Caches, logs and project dependencies are collected in one list. Items that apps and tools recreate on their own can be
selected with one click; everything else is marked for manual review.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/cleanup-dark.png">
  <img src="docs/images/cleanup-light.png" alt="Cleanup: caches, developer data and items to review manually">
</picture>

### Large files

The 200 largest files of the scanned folder in a table you can search and sort.

## What it can clean up

| Group | Examples | Selected by “Select safe items” |
| --- | --- | :---: |
| Caches and logs | `~/Library/Caches`, `~/Library/Logs` | Yes |
| Developer caches | Xcode DerivedData, npm, Bun, Gradle, Cargo, pip, uv | Yes |
| Project dependencies | `node_modules`, `Pods`, `.build` next to their manifest | Yes |
| Valuable developer data | Xcode archives, device symbols, Maven repository | No |
| AI models | Hugging Face, LM Studio | No |
| Trash | `~/.Trash` | No |

Data that only its owner can delete correctly, such as Docker, iOS simulators, Ollama models and iPhone backups, is
shown with a hint instead, for example `docker system prune`.

### Safety

- Nothing is deleted without a confirmation, and nothing outside your home folder can be deleted.
- Safe items can go to the Trash or be deleted permanently, as you choose. Items that need a review only ever go to the
  Trash, so you can restore them.
- Emptying the Trash is permanent.
- Standard folders (`Documents`, `Desktop`, `Library` and others), keys (`.ssh`, `.gnupg`, `.aws`, `.kube`) and
  keychains are protected.
- Paths that go through a symbolic link are refused.
- Sizes are measured again after a cleanup, so the result shows what was really removed.

The rules live in one file: [DeletionPolicy.swift](Kudzu/Services/DeletionPolicy.swift).

## Installation

1. Download the `.dmg` from [Releases](../../releases), or [build it yourself](#building).
2. Open it and drag Kudzu to Applications.
3. Optional: allow Kudzu in **System Settings → Privacy & Security → Full Disk Access** and relaunch it.
   Without this, macOS hides some folders and their size is not counted.

## Usage examples

**Find out where the space went.** Scan the home folder with <kbd>⇧</kbd><kbd>⌘</kbd><kbd>R</kbd>, scan again a few days
later and open **What has grown**.

**Free up space quickly.** Open **Cleanup**, click **Select safe items**, check the list and click **Clean up…**

**Keep an eye on a project folder.** Press <kbd>⌘</kbd><kbd>D</kbd> and choose the folder. Its size and change since an
earlier scan appear in the sidebar.

| Shortcut | Action |
| --- | --- |
| <kbd>⌘</kbd><kbd>R</kbd> | Scan |
| <kbd>⇧</kbd><kbd>⌘</kbd><kbd>R</kbd> | Scan home folder |
| <kbd>⌘</kbd><kbd>O</kbd> | Scan another folder |
| <kbd>⌘</kbd><kbd>D</kbd> | Add to favorites |

## Building

You need Xcode with Swift 6.2 or later.

```bash
./build.sh       # Kudzu.app next to the script
./build-dmg.sh   # dist/Kudzu-<version>.dmg
```

Run the tests:

```bash
xcodebuild -project Kudzu.xcodeproj -scheme Kudzu test
```

### Signing and notarization

By default the image is signed ad hoc, which is fine for your own Mac. To distribute it without a macOS warning you need
an Apple Developer account. Save the notarization credentials in the keychain once:

```bash
xcrun notarytool store-credentials kudzu
```

Then pass your certificate and the profile name:

```bash
SIGN_IDENTITY="Developer ID Application: Name (TEAMID)" NOTARY_PROFILE=kudzu ./build-dmg.sh
```

## Project structure

| Folder | Contents |
| --- | --- |
| `App` | Entry point, app state and scan sessions |
| `Domain` | File tree, snapshots, cleanup items |
| `Services` | Scanner, cleanup, deletion rules, storage |
| `Services/Detectors` | What counts as cleanable |
| `Features` | One folder per screen |
| `DesignSystem`, `Shared` | Colors, common views, formatting |

To support another cleanup location, add it to
[KnownLocation.swift](Kudzu/Services/Detectors/KnownLocation.swift). The code is formatted with
[SwiftFormat](https://github.com/nicklockwood/SwiftFormat): run `swiftformat .` before committing.

## License

Copyright (c) 2026 immaeat

Kudzu is free software: you can redistribute it and/or modify it under the terms of the
[GNU General Public License](LICENSE), version 3 only (`GPL-3.0-only`). It is distributed without any warranty.

If you distribute Kudzu or a modified version of it, you must make the source code available under the same license.
