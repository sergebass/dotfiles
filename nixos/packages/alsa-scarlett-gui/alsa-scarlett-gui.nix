# NixOS configuration for alsa-scarlett-gui package

{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  alsa-utils,
  alsa-lib,
  gtk4,
  openssl,
  wrapGAppsHook4,
  scarlett2Firmware,
  scarlett4Firmware,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "alsa-scarlett-gui";
  version = "1.0.beta.sergii";

  src = fetchFromGitHub {
    owner = "geoffreybennett";
    repo = "alsa-scarlett-gui";
    rev = "092a3a009c2f5b43c902457be5222d47a51cf5e4";  # commit hash
    hash = "sha256-oK1F+y+X+pCWezHQd5pPQYWrFC69olg8gHUACLB9iWM=";
  };

  env.NIX_CFLAGS_COMPILE = toString [
    "-Wno-error=deprecated-declarations"
    "-Wno-error=discarded-qualifiers"
  ];

  makeFlags = [
    "DESTDIR=\${out}"
    "PREFIX=''"
  ];
  sourceRoot = "${finalAttrs.src.name}/src";

  postPatch = ''
    substituteInPlace scarlett2-firmware.h \
      --replace-fail "/usr/lib/firmware/scarlett2" "${scarlett2Firmware}/firmware"
    substituteInPlace scarlett4-firmware.h \
      --replace-fail "/usr/lib/firmware/scarlett4" "${scarlett4Firmware}/firmware"
    substituteInPlace file.c \
      --replace-fail "/usr/sbin/alsactl" "${alsa-utils}/bin/alsactl"
  '';

  nativeBuildInputs = [
    pkg-config
    wrapGAppsHook4
    makeWrapper
  ];
  buildInputs = [
    gtk4
    alsa-lib
    openssl
  ];
  postInstall = ''
    wrapProgram $out/bin/alsa-scarlett-gui --prefix PATH : ${lib.makeBinPath [ alsa-utils ]}

    substituteInPlace $out/share/applications/vu.b4.alsa-scarlett-gui.desktop \
      --replace-fail "Exec=/bin/alsa-scarlett-gui" "Exec=alsa-scarlett-gui"
  '';

  # causes redefinition of _FORTIFY_SOURCE
  hardeningDisable = [ "fortify3" ];

  meta = {
    description = "GUI for alsa controls presented by Focusrite Scarlett Gen 2/3/4 Mixer Driver";
    mainProgram = "alsa-scarlett-gui";
    homepage = "https://github.com/geoffreybennett/alsa-scarlett-gui";
    license = lib.licenses.gpl3Plus;
    maintainers = with lib.maintainers; [ mdorman ];
    platforms = lib.platforms.linux;
  };
})
