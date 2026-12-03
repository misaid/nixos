# vmware host: VMware VM. Shared base lives in ../common.
{ username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../common
  ];

  virtualisation.vmware.guest.enable = true;

  home-manager.users.${username} = ./home.nix;
}
