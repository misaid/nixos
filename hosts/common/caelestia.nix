# Caelestia shell via its flake (not nixpkgs — the nixpkgs attr is too new
# for pinned lockfiles to see). Provides the binary and CLI; the shell itself
# is started by Hyprland's autostart.lua, not a systemd unit. The dotfiles
# repo (dotfiles.nix) seeds ~/.config/caelestia.
{ inputs, ... }:

{
  imports = [ inputs.caelestia-shell.homeManagerModules.default ];

  programs.caelestia = {
    enable = true;
    # The module's user service is bound to graphical-session.target, so it
    # would start under GNOME too (and crash-loop: no layer-shell). Hyprland's
    # autostart.lua launches the shell instead, so it only runs there.
    systemd.enable = false;
    cli.enable = true;
  };
}
