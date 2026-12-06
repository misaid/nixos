_:

{
  programs.nvf.settings.vim.keymaps = [
    # git browse and file history (picker/lazygit keys are in keymaps-lazyvim.nix)
    {
      key = "<leader>gf";
      mode = "n";
      lua = true;
      action = "function() Snacks.picker.git_log_file() end";
      desc = "Git Current File History";
    }
    {
      key = "<leader>gB";
      mode = [
        "n"
        "x"
      ];
      lua = true;
      action = "function() Snacks.gitbrowse() end";
      desc = "Git Browse (open)";
    }
    {
      key = "<leader>gY";
      mode = [
        "n"
        "x"
      ];
      lua = true;
      action = ''
        function()
          Snacks.gitbrowse({ open = function(url) vim.fn.setreg('+', url) end, notify = false })
        end
      '';
      desc = "Git Browse (copy)";
    }

    # rename file
    {
      key = "<leader>cR";
      mode = "n";
      lua = true;
      action = "function() Snacks.rename() end";
      desc = "rename file";
    }

  ];
}
