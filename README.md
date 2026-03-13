<p align="center">
  <h1 align="center">fileicon</h1>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License"></a>
  <img src="https://img.shields.io/badge/platform-macOS-lightgrey.svg" alt="Platform">
  <img src="https://img.shields.io/badge/swift-5.10+-orange.svg" alt="Swift">
</p>

<blockquote align="center">
  Manage custom file and folder icons on macOS.
</blockquote>

## About

A native Swift CLI for setting, getting, removing, and testing custom icons on macOS files and folders. Built as a learning exercise in Swift CLI development and Nix flake packaging.

Inspired by [mklement0/fileicon](https://github.com/mklement0/fileicon), a 732-line bash script that shells out to `osascript` for Cocoa API access. This reimplementation uses native `NSWorkspace` and `AppKit` directly, with [Swift Argument Parser](https://github.com/apple/swift-argument-parser) for CLI handling — resulting in ~250 lines of Swift across 5 files.

## Install

### Nix (flake)

```bash
# Run directly
nix run github:darrenkuro/fileicon -- set ~/Desktop/folder icon.png

# Or add to your flake inputs
inputs.fileicon.url = "github:darrenkuro/fileicon";
# Then use: fileicon.packages.aarch64-darwin.default
```

### Build from source

```bash
git clone https://github.com/darrenkuro/fileicon.git
cd fileicon
swift build -c release
# Binary at .build/release/fileicon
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
