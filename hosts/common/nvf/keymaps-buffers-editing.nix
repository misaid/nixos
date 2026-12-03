_:

{
  programs.nvf.settings.vim.keymaps = [
    # buffers
    {
      key = "<S-h>";
      mode = "n";
      action = "<cmd>bprevious<cr>";
      desc = "Prev Buffer";
    }
    {
      key = "<S-l>";
      mode = "n";
      action = "<cmd>bnext<cr>";
      desc = "Next Buffer";
    }
    {
      key = "[b";
      mode = "n";
      action = "<cmd>bprevious<cr>";
      desc = "Prev Buffer";
    }
    {
      key = "]b";
      mode = "n";
      action = "<cmd>bnext<cr>";
      desc = "Next Buffer";
    }
    {
      key = "<leader>bb";
      mode = "n";
      action = "<cmd>e #<cr>";
      desc = "Switch to Other Buffer";
    }
    {
      key = "<leader>`";
      mode = "n";
      action = "<cmd>e #<cr>";
      desc = "Switch to Other Buffer";
    }
    {
      key = "<leader>bd";
      mode = "n";
      lua = true;
      action = "function() Snacks.bufdelete() end";
      desc = "Delete Buffer";
    }
    {
      key = "<leader>bo";
      mode = "n";
      lua = true;
      action = "function() Snacks.bufdelete.other() end";
      desc = "Delete Other Buffers";
    }
    {
      key = "<leader>bD";
      mode = "n";
      action = "<cmd>:bd<cr>";
      desc = "Delete Buffer and Window";
    }

    # clear hlsearch on escape
    {
      key = "<esc>";
      mode = "n";
      action = "<cmd>noh<cr>";
      desc = "Clear hlsearch";
    }
    {
      key = "<leader>ur";
      mode = "n";
      action = "<Cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-L><CR>";
      desc = "Redraw / Clear hlsearch / Diff Update";
    }

    # saner n/N behavior
    {
      key = "n";
      mode = "n";
      action = "'Nn'[v:searchforward].'zv'";
      expr = true;
      desc = "Next Search Result";
    }
    {
      key = "n";
      mode = "x";
      action = "'Nn'[v:searchforward]";
      expr = true;
      desc = "Next Search Result";
    }
    {
      key = "n";
      mode = "o";
      action = "'Nn'[v:searchforward]";
      expr = true;
      desc = "Next Search Result";
    }
    {
      key = "N";
      mode = "n";
      action = "'nN'[v:searchforward].'zv'";
      expr = true;
      desc = "Prev Search Result";
    }
    {
      key = "N";
      mode = "x";
      action = "'nN'[v:searchforward]";
      expr = true;
      desc = "Prev Search Result";
    }
    {
      key = "N";
      mode = "o";
      action = "'nN'[v:searchforward]";
      expr = true;
      desc = "Prev Search Result";
    }

    # undo break-points
    {
      key = ",";
      mode = "i";
      action = ",<c-g>u";
    }
    {
      key = ".";
      mode = "i";
      action = ".<c-g>u";
    }
    {
      key = ";";
      mode = "i";
      action = ";<c-g>u";
    }

    # save file
    {
      key = "<C-s>";
      mode = [
        "i"
        "x"
        "n"
        "s"
      ];
      action = "<cmd>w<cr><esc>";
      desc = "Save File";
    }
    {
      key = "<leader>K";
      mode = "n";
      action = "<cmd>norm! K<cr>";
      desc = "Keywordprg";
    }

    # better indenting
    {
      key = "<";
      mode = "x";
      action = "<gv";
    }
    {
      key = ">";
      mode = "x";
      action = ">gv";
    }

    # commenting below/above (uses comment-nvim's gcc)
    {
      key = "gco";
      mode = "n";
      action = "o<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>";
      desc = "Add Comment Below";
    }
    {
      key = "gcO";
      mode = "n";
      action = "O<esc>Vcx<esc><cmd>normal gcc<cr>fxa<bs>";
      desc = "Add Comment Above";
    }

    # new file: <leader>fn, with <leader>fN as the alternate
    {
      key = "<leader>fN";
      mode = "n";
      action = "<cmd>enew<cr>";
      desc = "New File";
    }
    {
      key = "<leader>fn";
      mode = "n";
      lua = true;
      action = "function() Snacks.notifier.show_history() end";
      desc = "Notification History";
    }
  ];
}
