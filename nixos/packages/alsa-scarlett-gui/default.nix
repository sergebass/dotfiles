# NixOS configuration for packaging fcp-support components

{ pkgs ? import <nixpkgs> {} }:
let
  scarlett2Firmware = import ./scarlett2-firmware.nix { inherit pkgs; };
  scarlett4Firmware = import ./scarlett4-firmware.nix { inherit pkgs; };

in with pkgs; rec {
  fcpSupport = callPackage ./fcp-support.nix { inherit scarlett4Firmware; };
  alsaScarlettGui = callPackage ./alsa-scarlett-gui.nix {
    inherit scarlett2Firmware scarlett4Firmware;
  };
}
