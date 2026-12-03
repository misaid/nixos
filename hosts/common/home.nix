# Home Manager config shared by every host (wired up in ./default.nix).
# Host-specific deltas live in hosts/<name>/home.nix and merge on top.
{
  lib,
  pkgs,
  username,
  ...
}:

{
  imports = [
    ./spicetify.nix
    ./caelestia.nix
    ./tmux.nix
    ./dotfiles.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  home.stateVersion = "25.11";

  # User-only tools. git, gcc and fastfetch are system-wide (./default.nix).
  # Neovim itself comes from nvf (system-wide); these are its CLI helpers.
  home.packages = with pkgs; [
    cbonsai # used by the snacks dashboard terminal section
    ripgrep
    fd
    nodejs
    lazygit
    zathura # vimtex viewer (vimtex_view_method in ./nvf/core.nix)
    # For LaTeX compilation also add a texlive set, e.g.
    # (texlive.combine { inherit (texlive) scheme-medium latexmk; })

    # Binaries backing the dotfiles-managed configs (github.com/misaid/dotfiles).
    # nvim and zsh come from the flake itself, not here.
    alacritty
    ghostty
    btop
    cava
    mpv
    vlc
    zed-editor
    jrnl
    qbittorrent
    # caelestia-shell comes from its flake (see ./caelestia.nix).
    # hyprpanel: config is linked, but nixpkgs carries no binary for it.
  ];

  # Live-link static configs into a writable checkout (edits are real git
  # edits). Hosts can opt out with `my.dotfiles.live = null;`.
  my.dotfiles.live = lib.mkDefault "/home/${username}/dotfiles";

  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "nvim";
  };
}
