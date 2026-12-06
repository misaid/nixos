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
    fzf-lua.enable = true; # LazyVim fzf extra, keys in keymaps-lazyvim.nix
    # Present on baremetal as leetcode's picker, but with no leader keys
    # (the LazyVim fzf extra owns <leader>f* and <leader>s*).
    telescope = {
      enable = true;
      mappings = {
        findProjects = null;
        findFiles = null;
        liveGrep = null;
        buffers = null;
        helpTags = null;
        open = null;
        resume = null;
        gitFiles = null;
        gitCommits = null;
        gitBufferCommits = null;
        gitBranches = null;
        gitStatus = null;
        gitStash = null;
        lspDocumentSymbols = null;
        lspWorkspaceSymbols = null;
        lspReferences = null;
        lspImplementations = null;
        lspDefinitions = null;
        lspTypeDefinitions = null;
        diagnostics = null;
        treesitter = null;
      };
    };
    binds.whichKey.enable = true;

    mini.tabline.enable = false; # replaced by bufferline below

    # mini.icons provides the MiniIcons* highlight groups the dashboard
    # formats use, plus file icons for snacks.
    mini.icons.enable = true;

    # Floating file manager behind the dashboard's `e` key (was
    # `:lua require('mini.files').open()` in snacks.lua).
    mini.files.enable = true;

    # Buffer tabs. The <leader>b* keys come from keymaps-lazyvim.nix.
    tabline.nvimBufferline = {
      enable = true;
      mappings = {
        cycleNext = null;
        cyclePrevious = null;
        pick = null;
        sortByExtension = null;
        sortByDirectory = null;
        sortById = null;
        moveNext = null;
        movePrevious = null;
      };
    };
  };
}
