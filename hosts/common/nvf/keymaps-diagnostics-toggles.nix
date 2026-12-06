_:

{
  programs.nvf.settings.vim.keymaps = [
    # location / quickfix lists
    {
      key = "<leader>xl";
      mode = "n";
      lua = true;
      action = ''
        function()
          local ok, err = pcall(vim.fn.getloclist(0, { winid = 0 }).winid ~= 0 and vim.cmd.lclose or vim.cmd.lopen)
          if not ok and err then vim.notify(err, vim.log.levels.ERROR) end
        end
      '';
      desc = "Location List";
    }
    {
      key = "<leader>xq";
      mode = "n";
      lua = true;
      action = ''
        function()
          local ok, err = pcall(vim.fn.getqflist({ winid = 0 }).winid ~= 0 and vim.cmd.cclose or vim.cmd.copen)
          if not ok and err then vim.notify(err, vim.log.levels.ERROR) end
        end
      '';
      desc = "Quickfix List";
    }
    {
      key = "[q";
      mode = "n";
      action = "<cmd>cprev<cr>";
      desc = "Previous Trouble/Quickfix Item";
    }
    {
      key = "]q";
      mode = "n";
      action = "<cmd>cnext<cr>";
      desc = "Next Trouble/Quickfix Item";
    }

    # format via LSP
    {
      key = "<leader>cf";
      mode = [
        "n"
        "x"
      ];
      lua = true;
      action = "function() vim.lsp.buf.format() end";
      desc = "Format";
    }

    # diagnostics
    {
      key = "<leader>cd";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.open_float() end";
      desc = "Line Diagnostics";
    }
    {
      key = "]d";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = vim.v.count1, float = true }) end";
      desc = "Next Diagnostic";
    }
    {
      key = "[d";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = -vim.v.count1, float = true }) end";
      desc = "Prev Diagnostic";
    }
    {
      key = "]e";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = vim.v.count1, severity = vim.diagnostic.severity.ERROR, float = true }) end";
      desc = "Next Error";
    }
    {
      key = "[e";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = -vim.v.count1, severity = vim.diagnostic.severity.ERROR, float = true }) end";
      desc = "Prev Error";
    }
    {
      key = "]w";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = vim.v.count1, severity = vim.diagnostic.severity.WARN, float = true }) end";
      desc = "Next Warning";
    }
    {
      key = "[w";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.jump({ count = -vim.v.count1, severity = vim.diagnostic.severity.WARN, float = true }) end";
      desc = "Prev Warning";
    }

    # simple option toggles
    {
      key = "<leader>us";
      mode = "n";
      action = "<cmd>set spell!<cr>";
      desc = "Toggle Spelling";
    }
    {
      key = "<leader>uw";
      mode = "n";
      action = "<cmd>set wrap!<cr>";
      desc = "Toggle Wrap";
    }
    {
      key = "<leader>uL";
      mode = "n";
      action = "<cmd>set relativenumber!<cr>";
      desc = "Toggle Relative Number";
    }
    {
      key = "<leader>ul";
      mode = "n";
      action = "<cmd>set number!<cr>";
      desc = "Toggle Line Numbers";
    }
    {
      key = "<leader>ub";
      mode = "n";
      lua = true;
      action = "function() vim.o.background = vim.o.background == 'dark' and 'light' or 'dark' end";
      desc = "Toggle Dark Background";
    }
    {
      key = "<leader>ud";
      mode = "n";
      lua = true;
      action = "function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end";
      desc = "Toggle Diagnostics";
    }
    {
      key = "<leader>uh";
      mode = "n";
      lua = true;
      action = "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end";
      desc = "Toggle Inlay Hints";
    }
  ];
}
