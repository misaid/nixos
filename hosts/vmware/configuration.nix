# vmware host: VMware VM. Shared base lives in ../common.
{
  config,
  lib,
  pkgs,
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

  # Hyprland on vmwgfx: the driver imports client dmabufs as TTM surface handles,
  # so Hyprland's GEM close of the imported handle fails with EINVAL, the import
  # is rejected, and every GPU client (kitty, ghostty, quickshell) is killed on
  # its first wl_surface.attach ("unknown object (N), message attach(?oii)").
  # Not fixed upstream (hyprwm/Hyprland#16175, discussion #12966); this patch
  # falls back to DRM_VMW_UNREF_SURFACE when the GEM close fails on vmwgfx.
  # Rebuilds Hyprland from source on this host only; re-check it applies when
  # nixpkgs bumps Hyprland.
  programs.hyprland.package = pkgs.hyprland.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./hyprland-vmwgfx-dmabuf.patch ];
  });

  # Off while the client crashes are being sorted out (it hooks render paths).
  # Re-enable by deleting this line.
  programs.hypr-seam.enable = lib.mkForce false;

  home-manager.users.${username} = ./home.nix;
}
