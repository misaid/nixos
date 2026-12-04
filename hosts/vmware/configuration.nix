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
  # (mount.fuse, from fuse2) was removed from nixpkgs, so that unit always fails
  # and makes every `nixos-rebuild switch` exit with status 4. Dropping it only
  # loses vmblock file drag-and-drop; vmtoolsd and vmware-user are unaffected.
  systemd.mounts = lib.mkForce [ ];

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
