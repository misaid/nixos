_:

{
  programs.nvf.settings.vim = {

    # Theme: transparent tokyonight.
    theme = {
      enable = true;
      name = "tokyonight";
      style = "moon"; # tokyonight.nvim default
      transparent = true;
    };

    statusline.lualine.enable = true;
    telescope.enable = true;
    binds.whichKey.enable = true;

    mini.tabline.enable = false; # replaced by bufferline below

    # mini.icons provides the MiniIcons* highlight groups the dashboard
    # formats use, plus file icons for snacks.
    mini.icons.enable = true;

    # Floating file manager behind the dashboard's `e` key (was
    # `:lua require('mini.files').open()` in snacks.lua).
    mini.files.enable = true;

    tabline.nvimBufferline.enable = true;

    filetree.nvimTree = {
      enable = true;
      mappings.toggle = " e";
      setupOpts.hijack_cursor = true;
      # NOTE: nvf's openOnSetup opens the tree even for empty `[No Name]`
      # buffers, which steals snacks' single-window condition and kills
      # the dashboard on bare `nvim`. Directory opens still work via
      # nvim-tree's own hijack_netrw.
      openOnSetup = false;
    };
  };
}
