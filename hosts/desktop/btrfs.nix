# Upkeep of the two btrfs disks.
#
# btrfs gives the disk out in chunks, to files or to its own metadata. A chunk half emptied stays
# given: once all are, the metadata cannot grow, and writes fail as if the disk were full while
# gigabytes are free. The kernel can merge such chunks by itself, but leaves it off by default.
{ config, lib, utils, ... }:

let
  mountPoints = [ "/" "/NAS" ];

  reclaim = mountPoint:
    let
      uuid = lib.removePrefix "/dev/disk/by-uuid/" config.fileSystems.${mountPoint}.device;
      name = if mountPoint == "/" then "root" else utils.escapeSystemdPath mountPoint;
    in
    lib.nameValuePair "btrfs-reclaim-${name}" {
      description = "Let btrfs merge its half-empty chunks on ${mountPoint}";
      unitConfig.RequiresMountsFor = mountPoint;
      # The setting lasts as long as the mount. /NAS is waited for by its own mount alone, so that the
      # system starts without that disk.
      wantedBy = [
        (if mountPoint == "/" then "multi-user.target" else "${utils.escapeSystemdPath mountPoint}.mount")
      ];
      serviceConfig.Type = "oneshot";
      # Dynamic: the fewer chunks are left to give, the fuller the ones merged; nothing moves while
      # enough are left. Periodic: checked in the background, not only when files are deleted.
      script = ''
        cd /sys/fs/btrfs/${uuid}/allocation/data
        echo 1 > dynamic_reclaim
        echo 1 > periodic_reclaim
      '';
    };
in
{
  systemd.services = lib.listToAttrs (map reclaim mountPoints);

  # Reads everything once a month and checks it against its checksums: a damaged file is found while
  # a backup still holds it. The service fails if one cannot be repaired; the journal names it. The
  # limit leaves the disks to what runs meanwhile.
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = mountPoints;
    limit = "500M";
  };
}
