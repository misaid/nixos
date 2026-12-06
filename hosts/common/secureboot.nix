# Secure Boot via lanzaboote (signed UKIs, systemd-boot as the loader).
# Opt-in per host: install.sh asks and stores `true`/`false` in
# hosts/<name>/secure-boot.nix (tracked, committed default false; a missing
# file also means false). Enabling it before the keys exist leaves the machine
# unable to switch generations; install.sh creates them first, and the README
# ("Secure Boot") has the manual steps.
{
  config,
  lib,
  pkgs,
  inputs,
  hostname,
  ...
}:

let
  cfg = config.my.secureBoot;
  stored = ../${hostname}/secure-boot.nix;
in
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  options.my.secureBoot.enable = lib.mkOption {
    type = lib.types.bool;
    default = builtins.pathExists stored && import stored;
    description = "Secure Boot with lanzaboote. Needs keys from `sbctl create-keys` first.";
  };

  config = lib.mkMerge [
    # Always installed (even with Secure Boot off) so `sbctl status` works.
    { environment.systemPackages = [ pkgs.sbctl ]; }

    (lib.mkIf cfg.enable {
      # lanzaboote replaces systemd-boot's installer; it still installs
      # systemd-boot itself, signed.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.lanzaboote = {
        enable = true;
        pkiBundle = "/var/lib/sbctl";
        configurationLimit = config.boot.loader.systemd-boot.configurationLimit;
      };
    })
  ];
}
