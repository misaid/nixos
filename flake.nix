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

    caelestia-shell = {
      url = "github:caelestia-dots/shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, ... }@inputs:
  let
    # Add a machine here: <host directory> = { system arch, login user }.
    # The directory must contain configuration.nix (plus home.nix and a
    # locally generated hardware-configuration.nix, which is gitignored).
    # `username` is the default login; install.sh can override it per machine.
    hosts = {
      vmware = {
        system = "x86_64-linux";
        username = "nixmo";
      };
      nixos = {
        system = "x86_64-linux";
        username = "nixmo";
      };
    };

    systems = nixpkgs.lib.unique (map (h: h.system) (builtins.attrValues hosts));

    commonModules = [
      inputs.home-manager.nixosModules.default
      inputs.nvf.nixosModules.default
      inputs.nix-flatpak.nixosModules.nix-flatpak
      inputs.sops-nix.nixosModules.sops
    ];

    # `username` in the table is the default login. install.sh writes the name
    # entered on the machine to hosts/<name>/username.nix (gitignored) to override it.
    mkHost = hostname: { system, username }:
      let
        userFile = ./hosts/${hostname}/username.nix;
        login = if builtins.pathExists userFile then import userFile else username;
      in
      nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = { inherit inputs system hostname; username = login; };

        modules = commonModules ++ [
          ./hosts/${hostname}/configuration.nix
        ];
      };
  in
  {
    formatter = nixpkgs.lib.genAttrs systems
      (system: nixpkgs.legacyPackages.${system}.nixfmt);

    devShells = nixpkgs.lib.genAttrs systems (system: {
      default = nixpkgs.legacyPackages.${system}.mkShell {
        packages = with nixpkgs.legacyPackages.${system}; [
          git
          sops
          age
          nixfmt
          statix
          deadnix
        ];
      };
    });

    nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;
  };
}
