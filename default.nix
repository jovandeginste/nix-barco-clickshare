{ pkgs ? import <nixpkgs> {} }:

let
  # Pin nixpkgs to 19.09 to get Qt4
  pkgsOld = import (fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/d011e4749457af484adf2e90062c83a44ad072a4.tar.gz";
    sha256 = "1nvhya0v98agidgxv83sb7xyb559qagx9f6iqknpxhxsv09j2qsp";
  }) {};

  # Fetch legacy FFmpeg RPM
  ffmpegRpm = pkgsOld.fetchurl {
    url = "https://www.rpmfind.net/linux/rpmfusion/free/el/updates/6/x86_64/ffmpeg-libs-0.10.16-1.el6.x86_64.rpm";
    sha256 = "44ad5cd11947f88bc28d0d2e90545247efcba19d7bacd4bd12eeee959eeb719e";
  };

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
    pkgsOld.rpm
    pkgsOld.cpio
  ];

  sourceRoot = ".";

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
  ];
  
  autoPatchelfIgnoreMissingDeps = true;

  installPhase = ''
    mkdir -p $out/bin
    mkdir -p $out/lib

    # Extract the main application from the tarball
    # The tarball likely has a structure, we need to find the binary
    if [ -d "usr/bin" ]; then
      cp -r usr/bin/* $out/bin/
    else
       # Fallback if structure is different
       find . -name "clickshare" -exec cp {} $out/bin/ \;
    fi

    # Extract RPM contents to a temporary directory
    mkdir -p rpm_extracted
    cd rpm_extracted
    rpm2cpio ${ffmpegRpm} | cpio -idmv
    cd ..

    # Copy ONLY the specific libraries we need from the RPM
    # libswscale.so.2 is the main requirement
    # libavutil.so.51 is a dependency of libswscale
    cp rpm_extracted/usr/lib64/libswscale.so.* $out/lib/
    cp rpm_extracted/usr/lib64/libavutil.so.* $out/lib/

    # Handle bundled libraries from the source tarball
    # The tarball seems to contain usr/lib or similar
    if [ -d "usr/lib" ]; then
        cp -r usr/lib/* $out/lib/
    fi
    
    # Handle resources
    if [ -d "usr/share" ]; then
      mkdir -p $out/share
      cp -r usr/share/* $out/share/
    fi
  '';

  meta = with pkgs.lib; {
    description = "Barco ClickShare Client";
    license = licenses.unfree;
    platforms = [ "x86_64-linux" ];
  };
}
