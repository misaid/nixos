# vmware host: VMware VM. Shared base lives in ../common.
{
  config,
  lib,
  username,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../common
  ];

  virtualisation.vmware.guest.enable = true;

  # The module mounts /run/vmblock-fuse with type "fuse", whose helper
  # (mount.fuse, from fuse2) was removed from nixpkgs, so that unit can never
  # succeed: every switch exited with status 4 and the system showed as degraded.
  # Drop just that unit (the cost is vmblock file drag-and-drop, which was already
  # broken). Do NOT use `systemd.mounts = lib.mkForce [ ]` for this: other modules
  # put mounts there too, and that deleted the /run/wrappers tmpfs, so no setuid
  # wrappers (unix_chkpwd) were created and nobody could log in.
  systemd.suppressedSystemUnits = [ "run-vmblock\\x2dfuse.mount" ];

  # Clipboard bridge. The module only starts the per-user agent (vmtoolsd -n
  # vmusr) from displayManager.sessionCommands, which SDDM runs for X11 sessions
  # only; GNOME and Hyprland (uwsm) are Wayland sessions, so it never started.
  # Needs Xwayland (the agent is an X11 client), hence GDK_BACKEND and the retry.
  systemd.user.services.vmware-user = {
    description = "VMware user agent (clipboard)";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    unitConfig.ConditionVirtualization = "vmware";
    environment.GDK_BACKEND = "x11";
    serviceConfig = {
      ExecStart = "${lib.getExe' config.virtualisation.vmware.guest.package "vmtoolsd"} -n vmusr";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };

  home-manager.users.${username} = ./home.nix;
}
