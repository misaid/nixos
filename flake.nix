{
  description = "Multi-host NixOS flake with nvf";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dotfiles repo, consumed read-only by hosts/common/dotfiles.nix.
    # Update with: nix flake update dotfiles
    dotfiles = {
      url = "github:misaid/dotfiles";
      flake = false;
    };

    # Hyprland plugin (built against the same Hyprland as this flake's nixpkgs).
    hypr-seam = {
      url = "github:misaid/hypr-seam";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Secure Boot (opt-in, hosts/common/secureboot.nix).
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      # Add a machine here: <host directory> = { system arch }.
      # The directory must contain configuration.nix, home.nix, username.nix
      # (the login name, e.g. "nixmo") and flatpak-groups.nix (e.g. [ "essentials" ]);
      # secure-boot.nix (true/false) is optional. These are tracked with
      # defaults; install.sh overwrites them per machine.
      # hardware-configuration.nix is generated per machine and gitignored;
      # mkHost refuses to evaluate without it.
      hosts = {
        vmware.system = "x86_64-linux";
        nixos.system = "x86_64-linux";
      };

      systems = nixpkgs.lib.unique (map (h: h.system) (builtins.attrValues hosts));

      commonModules = [
        inputs.home-manager.nixosModules.default
        inputs.nvf.nixosModules.default
        inputs.nix-flatpak.nixosModules.nix-flatpak
        inputs.sops-nix.nixosModules.sops
      ];

      # The login name is read from hosts/<name>/username.nix (tracked; install.sh
      # writes the name entered on the machine). It goes through specialArgs, not a
      # NixOS option, because it is used as an attribute name (users.users.<name>).
      mkHost =
        hostname:
        { system }:
        let
          dir = ./hosts/${hostname};
          hardware = dir + "/hardware-configuration.nix";
        in
        # Flakes only see git-tracked files, so an untracked or missing
        # hardware config shows up here as "does not exist".
        nixpkgs.lib.throwIfNot (builtins.pathExists hardware)
          ''

            hosts/${hostname}/hardware-configuration.nix is missing (or not staged in git).
            It is generated per machine and never committed. Run install.sh, or:
              nixos-generate-config --show-hardware-config > hosts/${hostname}/hardware-configuration.nix
              git add -f hosts/${hostname}/hardware-configuration.nix
          ''
          (
            nixpkgs.lib.nixosSystem {
              inherit system;

              specialArgs = {
                inherit inputs system hostname;
                username = import (dir + "/username.nix");
              };

              modules = commonModules ++ [
                (dir + "/configuration.nix")
              ];
            }
          );
    in
    {
      formatter = nixpkgs.lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt);

      devShells = nixpkgs.lib.genAttrs systems (system: {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          packages = with nixpkgs.legacyPackages.${system}; [
            git
            sops
            age
            nixfmt
            shellcheck
            statix
            deadnix
            # scripts/update-t3code-nightly.sh
            jq
            python3
          ];
        };
      });

      nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;
    };
}
