# hypr-seam (github:misaid/hypr-seam), a Hyprland plugin. The module comes
# from the plugin's own flake: it builds the plugin against this system's
# Hyprland and loads it at login. hyprpm is not used on NixOS. The dotfiles
# load seam.lua and set `rounding = 0`.
{ inputs, ... }:

{
  imports = [ inputs.hypr-seam.nixosModules.default ];
  programs.hypr-seam.enable = true;
}
