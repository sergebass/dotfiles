# NixOS package wrapper for https://github.com/geoffreybennett/fcp-support.git
# (Focusrite Control Protocol driver for Linux, to be used with several Scarlett audio interfaces)

{ pkgs ? import <nixpkgs> {}
, scarlett4Firmware
}:

with pkgs; stdenv.mkDerivation rec {
  pname = "fcp-support";

  version = "1.0beta";

  src = pkgs.fetchFromGitHub {
    owner = "geoffreybennett";
    repo = pname;
    rev = "02be3c9081658af9c5b1246294a054d5eb24ef60";  # commit hash
    sha256 = "sha256-UPINAwi5PnEtTw6Qvy3hP0gOSCF+M0QIXQXDDT10J6Q=";
  };

  postPatch = ''
    substituteInPlace client/main.c \
      --replace-fail "/usr/lib/firmware/scarlett4" "${scarlett4Firmware}/firmware"
  '';

  buildInputs = with pkgs; [
    alsa-lib  # ALSA, the Advanced Linux Sound Architecture libraries
    json_c  # JSON implementation in C
    openssl  # Cryptographic library that implements the SSL and TLS protocols
    systemdLibs  # System and service manager for Linux
    zlib  # Lossless data-compression library
  ];

  nativeBuildInputs = with pkgs; [
    pkg-config
  ];

  buildPhase = ''
    make
  '';

  installPhase = ''
    # Install binaries
    install -d $out/bin
    install fcp-tool $out/bin
    install fcp-server $out/bin

    # Install server data
    install -d $out/data
    install -m 644 data/fcp-alsa-map-*.json $out/data
  '';

  meta = with lib; {
    description = "Linux FCP (Focusrite Control Protocol) Support";
    mainProgram = "fcp-tool";
    homepage = "https://github.com/geoffreybennett/fcp-support";
    platforms = platforms.linux;
  };
}
