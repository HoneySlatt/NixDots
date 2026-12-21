{ ... }:

{
  imports = [
    ./hardware.nix
    ./boot.nix
    ./packages.nix
    ../../modules/nixos/base
    ../../modules/nixos/desktop/brave.nix
    ../../modules/nixos/services
    ../../modules/nixos/services/forgejo.nix
    ../../modules/nixos/services/sunshine.nix
    ../../modules/nixos/services/realvi-igpu-recover.nix
    ../../modules/nixos/desktop/amane-greeter
    ../../modules/nixos/desktop/niri.nix
    ../../modules/nixos/desktop/audio.nix
    ../../modules/nixos/desktop/plasma.nix
    ../../modules/nixos/virtualisation
    ../../modules/nixos/gaming.nix
  ];

  networking.hostName = "NixBTW";

  # Reachable from the phone on the home network (Wi-Fi only): the Pluto
  # server, and Opium Connect (its port, and mDNS for the devices to find
  # each other)
  networking.firewall.interfaces.wlp15s0 = {
    allowedTCPPorts = [ 3774 47820 ];
    allowedUDPPorts = [ 5353 ];
  };

  nix.settings = {
    substituters = [
      "https://kopuz.cachix.org"
    ];
    trusted-public-keys = [
      "kopuz.cachix.org-1:J2X3AnAYhKTJW5S3aCLoA1ckonQXVNZMQvhZA0YAufw="
    ];
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" ];
  hardware.amdgpu.overdrive = {
    enable = true;
    # Linux 7.3.8 default mask (0xfff7bfff) plus only the OverDrive bit (0x4000) for LACT.
    ppfeaturemask = "0xfff7ffff";
  };
  services.lact.enable = true;

  powerManagement.cpuFreqGovernor = "performance";
  # Compressed swap in RAM
  zramSwap.enable = true;

  services.libinput.mouse.accelProfile = "flat";

  # Run the Claude Code binary downloaded by Claude Desktop
  programs.nix-ld.enable = true;

  system.stateVersion = "25.11";
}
