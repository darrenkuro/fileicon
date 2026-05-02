<p align="center">
  <h1 align="center">fileicon</h1>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License"></a>
  <img src="https://img.shields.io/badge/platform-macOS-lightgrey.svg" alt="Platform">
  <img src="https://img.shields.io/badge/Objective--C-clang-orange.svg" alt="Objective-C">
</p>

<blockquote align="center">
  Manage custom file and folder icons on macOS.
</blockquote>

## About

A native CLI for setting, getting, removing, and testing custom icons on macOS files and folders. Uses `NSWorkspace` and `AppKit` APIs directly.

Inspired by [mklement0/fileicon](https://github.com/mklement0/fileicon).

## Why Objective-C?

This project intentionally uses Objective-C instead of Swift. Here's why:

| Concern | Swift + SPM | Objective-C |
|---------|-------------|-------------|
| **Dependencies** | Requires swift-argument-parser or manual parsing | None — single file |
| **Build** | `swift build` (SPM resolution) | `clang -framework AppKit` |
| **Compiler stability** | Swift versions change rapidly; SPM packages may require newer Swift | clang is stable across macOS versions |
| **Nix packaging** | nixpkgs Swift often lags behind; version conflicts with SPM deps | nixpkgs clang works reliably |
| **API access** | Same Cocoa APIs via bridging | Direct Cocoa API access |

**The practical issue:** Swift Package Manager dependencies (like ArgumentParser) often require specific Swift versions. When your package manager (Nix, Homebrew, etc.) ships an older Swift, you get version conflicts. Objective-C sidesteps this entirely — clang has been stable for over a decade.

For a small CLI tool that just needs to call `NSWorkspace.setIcon`, the Swift tooling overhead isn't worth it.

## Install

### Build from source

```bash
git clone https://github.com/darrenkuro/fileicon.git
cd fileicon
make
# Binary at ./fileicon
```

### Install system-wide

```bash
make install              # Installs to /usr/local/bin
make install PREFIX=~/.local  # Or custom prefix
```

### Nix

```nix
# In your derivation or home-manager config
stdenv.mkDerivation {
  pname = "fileicon";
  src = fetchFromGitHub { owner = "darrenkuro"; repo = "fileicon"; /* ... */ };
  buildInputs = [ darwin.apple_sdk.frameworks.AppKit ];
  buildPhase = "make";
  installPhase = "make install PREFIX=$out";
}
```

## Usage

```bash
# Set a custom icon
fileicon set <file-or-folder> <image-file>

# Set a file's own image as its icon
fileicon set <image-file>

# Extract a custom icon to .icns
fileicon get <file-or-folder> [output.icns]
fileicon get -f <file-or-folder>          # force overwrite

# Remove a custom icon
fileicon rm <file-or-folder>

# Test if a custom icon exists (exit code: 0=yes, 1=no)
fileicon test <file-or-folder>
```

### Options

| Flag | Description |
|------|-------------|
| `-q, --quiet` | Suppress status messages |
| `-f, --force` | Force overwrite (get only) |
| `--version` | Show version |
| `-h, --help` | Show help |

## How It Works

macOS stores custom icons in two places depending on the target type:

| Target | Icon storage |
|--------|-------------|
| **File** | Resource fork of the file itself |
| **Folder** | Resource fork of a hidden `Icon\r` file inside the folder |
| **Volume** | `.VolumeIcon.icns` file at the volume root |

In all cases, the `com.apple.FinderInfo` extended attribute must have bit `0x04` set at byte offset 8 to signal Finder that a custom icon exists.

Setting an icon uses `NSWorkspace.shared.setIcon(_:forFile:options:)`, which creates a multi-resolution icon set (up to 512x512) from any supported image format.

## License

[MIT](LICENSE) — Darren Kuro
