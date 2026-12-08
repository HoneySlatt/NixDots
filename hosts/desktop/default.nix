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
  networking.firewall.interfaces.wlo1 = {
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

  # AMD GPU, tuned with LACT
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "amdgpu" ];
  services.lact.enable = true;
  # LACT's highest performance level leaves the card's internal bus (FCLK) at 1385 MHz of 1941:
  # every clock at its highest factory state, after LACT has set its own (GTA VI: 43.3 -> 40.2 ms a frame).
  systemd.services.amdgpu-highest-clocks = {
    description = "Highest factory clocks of the AMD GPU, its internal bus included";
    after = [ "lactd.service" ];
    partOf = [ "lactd.service" ];
    # Pulled in by lactd alone: lactd is ordered after multi-user.target, so being wanted by that
    # target too made an ordering cycle, and systemd dropped this job at every boot.
    wantedBy = [ "lactd.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStartPre = "/run/current-system/sw/bin/sleep 5";
    };
    script = ''
      for device in /sys/class/drm/card?/device; do
        [ "$(cat "$device/vendor")" = 0x1002 ] && [ -e "$device/pp_dpm_fclk" ] || continue
        echo manual > "$device/power_dpm_force_performance_level"
        for clock in sclk mclk socclk fclk; do
          tail -n 1 "$device/pp_dpm_$clock" | cut -d : -f 1 > "$device/pp_dpm_$clock"
        done
      done
    '';
  };

  powerManagement.cpuFreqGovernor = "performance";
  # Compressed swap in RAM
  zramSwap.enable = true;

  services.libinput.mouse.accelProfile = "flat";

  # Run the Claude Code binary downloaded by Claude Desktop
  programs.nix-ld.enable = true;

  system.stateVersion = "25.11";
}
