_:

{
  programs.nvf.settings.vim = {

    autopairs.nvim-autopairs.enable = true;
    comments.comment-nvim.enable = true;
    git.gitsigns.enable = true;
    utility.motion.hop.enable = true;
    utility.motion.flash-nvim.enable = true; # s/S/r/R
    utility.surround.enable = true;
    utility.grug-far-nvim.enable = true; # <leader>sr
    utility.yanky-nvim = {
      enable = true; # [y/]y ring cycling
      # shada backend requires shada enabled in vim.options; sqlite
      # stays persistent without it (nvf adds the dependency).
      setupOpts.ring.storage = "sqlite";
    };
    utility.leetcode-nvim.enable = true;
  };
}
