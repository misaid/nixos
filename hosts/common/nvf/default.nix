# Neovim via nvf, shared by all hosts (imported from hosts/common/default.nix).
# programs.nvf.settings merges across these modules, and keymaps concatenate in
# import order, so keep the keymaps-* order below.
# No lazy.nvim and no Mason: plugins, LSPs and formatters come from nixpkgs.
# <esc> only clears hlsearch. The keymaps-* files reproduce the LazyVim
# keymap set of the old baremetal config; keymaps-lazyvim.nix is last so its
# entries win over the nvf defaults it shares a key with.
{
  imports = [
    ./core.nix
    ./ui.nix
    ./languages.nix
    ./snacks.nix
    ./editor.nix
    ./extra-plugins.nix
    ./keymaps-motion.nix
    ./keymaps-buffers-editing.nix
    ./keymaps-diagnostics-toggles.nix
    ./keymaps-git-search.nix
    ./keymaps-windows-terminal.nix
    ./keymaps-plugin-keys.nix
    ./keymaps-lazyvim.nix
  ];

  programs.nvf.enable = true;
}
