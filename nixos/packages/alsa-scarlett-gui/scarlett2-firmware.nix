# NixOS configuration for retrieving https://github.com/geoffreybennett/scarlett2-firmware
# (Scarlett2 Firmware for Scarlett 2nd, 3rd, and 4th Gen, Clarett USB, and Clarett+ interfaces)

{ pkgs ? import <nixpkgs> {} }:

pkgs.fetchFromGitHub {
  owner = "geoffreybennett";
  repo = "scarlett2-firmware";
  rev = "a81d62812903cddde15f6d84d07152802cab10b2";  # commit hash
  sha256 = "sha256-r1Wj9cq8+HwXOrC5OIsC8D0XuN8WpqvZPdPWAH1Ohfs=";
}
