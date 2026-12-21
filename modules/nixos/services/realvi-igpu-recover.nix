# A one-shot root service that resets the integrated GPU (Raphael, PCI id 1002:164e)
# through amdgpu's debugfs recovery file, after a hang left it 100 % busy.
# Your user may start this one unit, and nothing else, without a password (polkit).
# Agents run:  systemctl start realvi-igpu-recover.service
{ pkgs, ... }:
{
  systemd.services.realvi-igpu-recover = {
    description = "Reset the integrated GPU after a hang left it busy";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = pkgs.writeShellScript "realvi-igpu-recover" ''
        set -eu
        slot=""
        for dev in /sys/bus/pci/devices/*; do
          if [ "$(cat "$dev/vendor")" = 0x1002 ] && [ "$(cat "$dev/device")" = 0x164e ]; then
            slot=$(basename "$dev")
          fi
        done
        [ -n "$slot" ] || { echo "integrated GPU 1002:164e not found" >&2; exit 1; }
        for d in /sys/kernel/debug/dri/*; do
          if [ -r "$d/name" ] && grep -q "dev=$slot" "$d/name" && [ -e "$d/amdgpu_gpu_recover" ]; then
            echo "resetting $slot through $d"
            cat "$d/amdgpu_gpu_recover"
            exit 0
          fi
        done
        echo "no amdgpu debugfs entry for $slot" >&2
        exit 1
      '';
    };
  };

  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "realvi-igpu-recover.service" &&
          action.lookup("verb") == "start" &&
          subject.user == "honey") {
        return polkit.Result.YES;
      }
    });
  '';
}
