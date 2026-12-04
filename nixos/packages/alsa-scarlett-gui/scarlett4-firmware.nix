# NixOS configuration for retrieving https://github.com/geoffreybennett/scarlett4-firmware
# (Scarlett4 Firmware for Scarlett 4th Gen 16i16, 18i16, and 18i20 interfaces)

{ pkgs ? import <nixpkgs> {} }:

pkgs.fetchFromGitHub {
  owner = "geoffreybennett";
  repo = "scarlett4-firmware";
  rev = "183d5ec745bcdb19ac5e723c1f4012fa1bbd549e";  # commit hash
  sha256 = "sha256-duliLynzg15ISJxz/etbH6FuSeDKVfBi8R75vHUEl3E=";
}
