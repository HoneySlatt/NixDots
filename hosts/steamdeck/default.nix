{ inputs, ... }:

{
  imports = [
    ./hardware.nix
    ./packages.nix
    ../../modules/nixos/base
    ../../modules/nixos/desktop/brave.nix
    ../../modules/nixos/desktop/audio.nix
    ../../modules/nixos/desktop/niri.nix
    inputs.jovian.nixosModules.default
  ];

  networking.hostName = "NixDeck";

  jovian = {
    devices.steamdeck.enable = true;
    steamos.useSteamOSConfig = true;

    steam = {
      enable = true;
      user = "honey";
      autoStart = true;
      desktopSession = "niri";
    };

    decky-loader = {
      enable = true;
      user = "honey";
    };
  };

  programs.gamemode.enable = true;

  # Run prebuilt binaries that expect a usual Linux (pip wheels, npm's downloaded tools)
  programs.nix-ld.enable = true;

  services.upower.enable = true;

  boot = {
    loader = {
      systemd-boot.enable = true;
      timeout = 0;
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [ "quiet" "splash" ];
    consoleLogLevel = 0;
  };

  system.stateVersion = "25.11";
}
