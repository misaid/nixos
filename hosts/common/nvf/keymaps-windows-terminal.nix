_:

{
  programs.nvf.settings.vim.keymaps = [
    # quit
    {
      key = "<leader>qq";
      mode = "n";
      action = "<cmd>qa<cr>";
      desc = "Quit All";
    }

    # windows and tabs
    {
      key = "<leader>-";
      mode = "n";
      action = "<C-W>s";
      desc = "Split Window Below";
    }
    {
      key = "<leader>|";
      mode = "n";
      action = "<C-W>v";
      desc = "Split Window Right";
    }
    {
      key = "<leader>wd";
      mode = "n";
      action = "<C-W>c";
      desc = "Delete Window";
    }
    {
      key = "<leader><tab>l";
      mode = "n";
      action = "<cmd>tablast<cr>";
      desc = "Last Tab";
    }
    {
      key = "<leader><tab>o";
      mode = "n";
      action = "<cmd>tabonly<cr>";
      desc = "Close Other Tabs";
    }
    {
      key = "<leader><tab>f";
      mode = "n";
      action = "<cmd>tabfirst<cr>";
      desc = "First Tab";
    }
    {
      key = "<leader><tab><tab>";
      mode = "n";
      action = "<cmd>tabnew<cr>";
      desc = "New Tab";
    }
    {
      key = "<leader><tab>]";
      mode = "n";
      action = "<cmd>tabnext<cr>";
      desc = "Next Tab";
    }
    {
      key = "<leader><tab>d";
      mode = "n";
      action = "<cmd>tabclose<cr>";
      desc = "Close Tab";
    }
    {
      key = "<leader><tab>[";
      mode = "n";
      action = "<cmd>tabprevious<cr>";
      desc = "Previous Tab";
    }

    # terminal
    {
      key = "<leader>fT";
      mode = "n";
      lua = true;
      action = "function() Snacks.terminal() end";
      desc = "Terminal (cwd)";
    }
    {
      key = "<leader><leader>";
      mode = "n";
      lua = true;
      action = "function() Snacks.terminal() end";
      desc = "Terminal";
    }
    {
      key = "<c-/>";
      mode = [
        "n"
        "t"
      ];
      lua = true;
      action = "function() Snacks.terminal.toggle() end";
      desc = "Toggle Terminal";
    }
    {
      key = "<c-_>";
      mode = [
        "n"
        "t"
      ];
      lua = true;
      action = "function() Snacks.terminal.toggle() end";
      desc = "which_key_ignore";
    }
  ];
}
