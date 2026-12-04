# vmware host: VMware VM. Shared base lives in ../common.
{ lib, username, ... }:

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

  home-manager.users.${username} = ./home.nix;
}
