# Secrets via sops-nix (module added in flake.nix). Inert until you create
# secrets/secrets.yaml (see README "Secrets"), so a fresh clone still builds.
# The age private key lives only on each machine at /var/lib/sops-nix/key.txt.
{ lib, ... }:

let
  secretsFile = ../../secrets/secrets.yaml;
in
{
  config = lib.mkIf (builtins.pathExists secretsFile) {
    sops = {
      defaultSopsFile = secretsFile;
      age.keyFile = "/var/lib/sops-nix/key.txt";
      # Declare each secret here: secrets.<name>.owner = username;
    };
  };
}
