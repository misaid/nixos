_:

{
  programs.nvf.settings.vim.keymaps = [
    # tmux navigator (takes over <C-h/j/k/l> from window navigation)
    {
      key = "<c-h>";
      mode = "n";
      action = "<cmd><C-U>TmuxNavigateLeft<cr>";
    }
    {
      key = "<c-j>";
      mode = "n";
      action = "<cmd><C-U>TmuxNavigateDown<cr>";
    }
    {
      key = "<c-k>";
      mode = "n";
      action = "<cmd><C-U>TmuxNavigateUp<cr>";
    }
    {
      key = "<c-l>";
      mode = "n";
      action = "<cmd><C-U>TmuxNavigateRight<cr>";
    }
    {
      key = "<c-\\>";
      mode = "n";
      action = "<cmd><C-U>TmuxNavigatePrevious<cr>";
    }

    # supertab: Tab cycles cmp / jumps / completes
    {
      key = "<Tab>";
      mode = [
        "i"
        "s"
      ];
      lua = true;
      action = ''
        function(fallback)
          local cmp = require('cmp')
          local unpack_ = unpack or table.unpack
          local line, col = unpack_(vim.api.nvim_win_get_cursor(0))
          local has_words_before = col ~= 0
            and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match('%s') == nil
          if cmp.visible() then
            cmp.select_next_item()
          elseif vim.snippet.active({ direction = 1 }) then
            vim.schedule(function() vim.snippet.jump(1) end)
          elseif has_words_before then
            cmp.complete()
          else
            fallback()
          end
        end
      '';
      desc = "Super Tab";
    }
    {
      key = "<S-Tab>";
      mode = [
        "i"
        "s"
      ];
      lua = true;
      action = ''
        function(fallback)
          local cmp = require('cmp')
          if cmp.visible() then
            cmp.select_prev_item()
          elseif vim.snippet.active({ direction = -1 }) then
            vim.schedule(function() vim.snippet.jump(-1) end)
          else
            fallback()
          end
        end
      '';
      desc = "Super Shift-Tab";
    }

    # search and replace (<leader>sr)
    {
      key = "<leader>sr";
      mode = [
        "n"
        "x"
      ];
      action = "<cmd>GrugFar<cr>";
      desc = "Search and Replace";
    }

    # sessions
    {
      key = "<leader>qs";
      mode = "n";
      lua = true;
      action = "function() require('persistence').load() end";
      desc = "Restore Session";
    }
    {
      key = "<leader>ql";
      mode = "n";
      lua = true;
      action = "function() require('persistence').load({ last = true }) end";
      desc = "Restore Last Session";
    }
    {
      key = "<leader>qd";
      mode = "n";
      lua = true;
      action = "function() require('persistence').stop() end";
      desc = "Don't Save Current Session";
    }
    {
      key = "<leader>qS";
      mode = "n";
      lua = true;
      action = "function() require('persistence').select() end";
      desc = "Select Session";
    }

    # todo comments
    {
      key = "]t";
      mode = "n";
      lua = true;
      action = "function() require('todo-comments').jump_next() end";
      desc = "Next Todo Comment";
    }
    {
      key = "[t";
      mode = "n";
      lua = true;
      action = "function() require('todo-comments').jump_prev() end";
      desc = "Previous Todo Comment";
    }
    {
      key = "<leader>xt";
      mode = "n";
      action = "<cmd>TodoTrouble<cr>";
      desc = "Todo (Trouble)";
    }

    # markdown browser preview
    {
      key = "<leader>cp";
      mode = "n";
      action = "<cmd>MarkdownPreviewToggle<cr>";
      desc = "Markdown Preview";
    }

    # yank ring cycling
    {
      key = "[y";
      mode = "n";
      action = "<Plug>(YankyCycleForward)";
      desc = "Cycle Forward Through Yank History";
    }
    {
      key = "]y";
      mode = "n";
      action = "<Plug>(YankyCycleBackward)";
      desc = "Cycle Backward Through Yank History";
    }
  ];
}
