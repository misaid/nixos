# Neovim via nvf, shared by all hosts (imported from hosts/common/default.nix).
# programs.nvf.settings merges across these modules, and keymaps concatenate in
# import order, so keep the keymaps-* order below.
# No lazy.nvim and no Mason: plugins, LSPs and formatters come from nixpkgs.
# <esc> only clears hlsearch, and the <leader>u* toggles use plain :set.
{
  imports = [
    ./core.nix
    ./ui.nix
    ./languages.nix
    ./snacks.nix
    ./editor.nix
    ./ai.nix
    ./extra-plugins.nix
    ./keymaps-motion.nix
    ./keymaps-buffers-editing.nix
    ./keymaps-diagnostics-toggles.nix
    ./keymaps-git-search.nix
    ./keymaps-windows-terminal.nix
    ./keymaps-plugin-keys.nix
  ];

  programs.nvf.enable = true;
}
