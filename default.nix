{ pkgs ? import <nixpkgs> {} }:

let
  # Pin nixpkgs to 19.09 to get Qt4
  pkgsOld = import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/d011e4749457af484adf2e90062c83a44ad072a4.tar.gz";
    sha256 = "1nvhya0v98agidgxv83sb7xyb559qagx9f6iqknpxhxsv09j2qsp";
  }) {};

  # Pin nixpkgs to an even older version for FFmpeg 2.8 (libswscale.so.2)
  # Actually 2.8 provides libswscale.so.3. We need 0.5 - 1.0 for libswscale.so.0
  # Wait, the error is likely libswscale.so.2 missing.
  # Let's check what version provides libswscale.so.2.
  # FFmpeg 1.1 -> libswscale.so.2.2.100
  # So we need FFmpeg 1.x
  
  # 19.09 has ffmpeg 3.4 and 4.x
  # 15.09 might have 2.x
  # 13.10 might have 1.x or 0.x
  
  # Let's try to get ffmpeg 1.2 or similar from an older commit.
  # release-13.10 is very old.
  # Let's try finding a commit around 2013/2014.
  pkgsOlder = import (fetchTarball {
    # NixOS 14.04 (Baboon) or 13.10 (Aardvark)
    # Using a commit from 2014-ish
    url = "https://github.com/NixOS/nixpkgs/archive/a2c3ea5499295c2567f8149dc8df468e1da45751.tar.gz"; # 14.04
    sha256 = "1un3k4a55d7p790m4q4q6z062k6k6w8m6a2w0755555555555555"; # Placeholder, let it fail and give hash
  }) {};

in
pkgsOld.stdenv.mkDerivation rec {
  pname = "clickshare";
  version = "master";

  src = pkgsOld.fetchurl {
    url = "https://github.com/digi-merc/clickshare-arch/raw/refs/heads/master/clickshare-linux.tar.gz";
    sha256 = "04ed7e6321f1a96316ef64e548d63df38fc727d0819b21bfc67102a6af3c8949";
  };

  nativeBuildInputs = [
    pkgsOld.autoPatchelfHook
    pkgsOld.makeWrapper
  ];

  buildInputs = [
    pkgsOld.alsaLib
    pkgsOld.xorg.libX11
    pkgsOld.xorg.libXtst
    pkgsOld.xorg.libXfixes
    pkgsOld.xorg.libXinerama
    pkgsOld.xorg.libXdamage
    pkgsOld.libusb1
    pkgsOld.libnotify
    pkgsOld.qt4
    # We will try to add the ffmpeg from pkgsOlder if needed, but first let's see what happens.
    # Actually, let's just use pkgsOld for now and see if we can hack the symlink.
    pkgsOld.ffmpeg_3_4
  ];

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    mkdir -p $out/lib/udev/rules.d
    mkdir -p $out/share/barco
    mkdir -p $out/share/doc/clickshare
    mkdir -p $out/share/applications
    mkdir -p $out/etc/xdg/autostart

    # Verify directory structure before copy
    ls -R

    cp -r usr/bin/* $out/bin/
    # cp -r usr/lib/udev/rules.d/* $out/lib/udev/rules.d/ # Might not exist in tarball, check first
    if [ -d "usr/lib/udev" ]; then
      cp -r usr/lib/udev/rules.d/* $out/lib/udev/rules.d/
    fi
    
    cp -r usr/share/barco/* $out/share/barco/
    cp -r usr/share/doc/clickshare/* $out/share/doc/clickshare/
    cp -r usr/share/applications/* $out/share/applications/
    cp -r etc/xdg/autostart/* $out/etc/xdg/autostart/

    # Handle the bundled libresample.so.1
    mkdir -p $out/lib
    if [ -f "usr/lib/libresample.so.1.0" ]; then
      cp usr/lib/libresample.so.1.0 $out/lib/
      ln -s libresample.so.1.0 $out/lib/libresample.so.1
    fi
    
    # We add $out/lib to the rpath so it can find libresample
    addAutoPatchelfSearchPath $out/lib

    runHook postInstall
  '';

  meta = with pkgs.lib; {
    description = "Barco ClickShare Client";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}
