# NixOS configuration for Focusrite Scarlett USB audio interface support
# (with Scarlett 16i16 4th Gen model in mind primarily, but should work for many others)

{ config, lib, pkgs, ... }:

let
  alsaScarlettGuiPackages = import ./packages/alsa-scarlett-gui { inherit pkgs; };
  fcpServerDataPath = "${alsaScarlettGuiPackages.fcpSupport}/data";

in {

  imports = [
    ./common.nix  # Common configuration shared by all of our NixOS systems
  ];

  services = {
    udev = {
      enable = true;
      extraRules = with pkgs; ''
        # Automatically launch fcp-server when a compatible Focusrite device is plugged in
        SUBSYSTEM=="sound", ATTRS{idVendor}=="1235", \
            KERNEL=="control*", ACTION=="add", \
            GROUP="audio", MODE="0660", \
            ENV{SYSTEMD_WANTS}="fcp-server@%n.service", \
            TAG+="systemd"
      '';
    };
  };

  systemd = {
    # Create a service template, to invoke a new server for each plugged interface
    services."fcp-server@" = {
      description = "Focusrite Control Protocol Server for Card %i";

      unitConfig = {
        Documentation = [
          "https://github.com/geoffreybennett/fcp-support"
        ];

        BindsTo = "dev-snd-controlC%i.device";
      };

      serviceConfig = {
        Type = "simple";

        ExecStart = "${alsaScarlettGuiPackages.fcpSupport}/bin/fcp-server %i";
        Restart = "on-failure";

        DynamicUser = "yes";
        Group = "audio";
        UMask = "0007";

        # DynamicUser implies ProtectSystem=strict, so the socket directory
        # must be explicitly writable
        ReadWritePaths = "/run/fcp-server";

        AmbientCapabilities = "CAP_SYS_RAWIO";
        CapabilityBoundingSet = "CAP_SYS_RAWIO";
      };

      environment = {
        # Directory created by tmpfiles.d/fcp-server.conf; a fixed path shared
        # by all instances so sandboxed clients can be granted access to it,
        # with a lifecycle independent of any one instance
        RUNTIME_DIRECTORY = "/run/fcp-server";
        FCP_SERVER_DATA_DIR = fcpServerDataPath;
      };
    };

    tmpfiles.rules = [
      "d /run/fcp-server 0770 root audio -"
    ];
  };

  environment = {
    systemPackages = with alsaScarlettGuiPackages; [
      alsaScarlettGui
      fcpSupport
    ];

    variables = {
      FCP_SERVER_DATA_DIR = fcpServerDataPath;
    };
  };
}
