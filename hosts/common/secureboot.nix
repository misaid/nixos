# Secure Boot via lanzaboote (signed UKIs, systemd-boot as the loader).
# Opt-in per host with `my.secureBoot.enable = true;` in
# hosts/<name>/configuration.nix. Off by default: enabling it before the keys
# exist leaves the machine unable to switch generations, so follow the steps
# in the README ("Secure Boot") first.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.my.secureBoot;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.my.secureBoot.enable = lib.mkEnableOption "Secure Boot with lanzaboote (needs keys from `sbctl create-keys`)";

  config = lib.mkIf cfg.enable {
    # lanzaboote replaces systemd-boot's installer; it still installs
    # systemd-boot itself, signed.
    boot.loader.systemd-boot.enable = lib.mkForce false;
    boot.lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
      configurationLimit = config.boot.loader.systemd-boot.configurationLimit;
    };

    environment.systemPackages = [ pkgs.sbctl ];
  };
}
