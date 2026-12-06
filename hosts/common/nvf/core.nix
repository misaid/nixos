_:

{
  programs.nvf.settings.vim = {
    # Leader must be set before plugins load .
    globals = {
      mapleader = " ";
      maplocalleader = "\\";
      vimtex_view_method = "zathura";
      trouble_lualine = true; # show symbols in lualine
    };

    # Editor options (nvf already sets sane defaults).
    options = {
      number = true;
      relativenumber = true;
      cursorline = true;
      expandtab = true;
      tabstop = 2;
      shiftwidth = 2;
      ignorecase = true;
      smartcase = true;
      splitbelow = true;
      splitright = true;
      termguicolors = true;
      undofile = true;
      undolevels = 10000;
      updatetime = 200;
      tm = 300; # nvf's option name for timeoutlen
      scrolloff = 4;
      sidescrolloff = 8;
      signcolumn = "yes";
      wrap = false;
      conceallevel = 2; # required by render-markdown
      confirm = true;
      mouse = "a";
      pumheight = 10;
      showmode = false;
      smartindent = true;
      spelllang = "en";
      foldlevel = 99;
      foldmethod = "indent";

      # LazyVim defaults the baremetal config inherits.
      autowrite = true;
      completeopt = "menu,menuone,noselect";
      formatoptions = "jcroqlnt";
      grepprg = "rg --vimgrep";
      jumpoptions = "view";
      laststatus = 3;
      linebreak = true;
      list = true;
      shiftround = true;
      virtualedit = "block";
      wildmode = "longest:full,full";
    };

    clipboard = {
      enable = true;
      registers = "unnamedplus"; # replaces removed vim.useSystemClipboard
      providers.wl-copy.enable = true; # Wayland (Hyprland/GNOME)
    };
  };
}
