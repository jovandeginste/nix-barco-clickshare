# Agent Guide for Barco ClickShare Nix Derivation

This repository contains a Nix derivation for the legacy Barco ClickShare Linux client.

## 📂 Project Structure

- `default.nix`: Main Nix expression defining the package. It uses Nixpkgs 19.09 for Qt4 and fetches a legacy RPM for `libswscale`.
- `README.md`: Usage instructions.
- `Makefile`: Convenience commands for building and cleaning.

## 🛠 Essential Commands

### Quick Start (Makefile)

- `make build`: Build the package (handles `NIXPKGS_ALLOW_UNFREE` automatically).
- `make run`: Build and run the client.
- `make clean`: Remove build artifacts.

### Manual Build

To build the package manually without Make:

```bash
export NIXPKGS_ALLOW_UNFREE=1
nix-build default.nix
```

### Run

After building, the executable is available in `result/bin/`:

```bash
./result/bin/clickshare
```

## 🧩 Key Patterns & Architecture

- **Legacy Dependencies**: The application requires libraries no longer present in modern Nixpkgs.
- **Pinning Strategy**: 
    - **Nixpkgs 19.09**: Used as the base environment for `stdenv`, `qt4`, and `autoPatchelfHook`.
- **RPM Extraction**:
    - We fetch `ffmpeg-libs-0.10.16` (CentOS 6 RPM).
    - We extract ONLY `libswscale.so.2` and `libavutil.so.51` from it.
    - This avoids dependency hell from other unused libraries in the RPM (like `libavcodec`) which require system libraries we don't have.
- **AutoPatchelf**: The derivation relies on `autoPatchelfHook` to fix RPATHs.

## ⚠️ Gotchas

- **Unfree License**: You must set `NIXPKGS_ALLOW_UNFREE=1`.
- **Wayland Support**: Requires XWayland.
- **ABI Strictness**: The binary requires exact versions of `libswscale.so.2`.
