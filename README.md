# Barco ClickShare Linux Client for Nix

This repository contains a Nix derivation for the legacy Barco ClickShare Linux client (circa 2015). Due to the age of the binary, it requires several legacy libraries (Qt4, old FFmpeg) which are no longer present in modern Nixpkgs.

## Architecture

This package uses a "pinning" strategy:
1.  **Nixpkgs 19.09**: Used as the base environment (`stdenv`, `qt4`, `autoPatchelfHook`). This is the last stable release that easily supported Qt4.
2.  **RPM Extraction**: We fetch `ffmpeg-libs-0.10.16` from an old CentOS 6 RPM to provide the exact `libswscale.so.2` and `libavutil.so.51` binaries required by the client. This avoids building ancient FFmpeg versions from source.

## Usage

### Standalone Build

To build the package and add it to your Nix store:

```bash
# Allow unfree packages (ClickShare is proprietary)
export NIXPKGS_ALLOW_UNFREE=1
nix-build default.nix
```

To run the result:

```bash
./result/bin/clickshare
```

### With Home Manager

You can import this derivation directly into your Home Manager configuration.

1.  Clone this repository to a stable location (e.g., `~/Projects/barco-clickshare`).
2.  Add the following to your `home.nix`:

```nix
{ config, pkgs, ... }:

let
  # Import the ClickShare derivation
  clickshare = import /home/youruser/Projects/barco-clickshare/default.nix { };
in
{
  home.packages = [
    clickshare
  ];

  # Allow unfree packages if not already enabled
  nixpkgs.config.allowUnfree = true;
}
```

### With Flakes (Optional)

If you use Nix Flakes, you can wrap this easily:

```nix
{
  description = "Barco ClickShare Legacy Client";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }: 
  let
    system = "x86_64-linux";
    pkgs = import nixpkgs { 
      inherit system; 
      config.allowUnfree = true; 
    };
  in
  {
    packages.${system}.default = import ./default.nix { inherit pkgs; };
  };
}
```

## Troubleshooting

-   **`libswscale.so.2` issues**: The binary is extremely old and strict about ABI versions. We extract this specific library from a CentOS 6 RPM to ensure compatibility.
-   **Audio/PulseAudio**: The client uses `alsa-lib`. If audio sharing fails, check if `alsa-plugins` needs to be in the runtime path.
-   **Wayland**: This is an X11 application. It requires XWayland to function on Wayland compositors.

## License

The ClickShare client itself is proprietary software © Barco. This Nix expression is provided for convenience.
