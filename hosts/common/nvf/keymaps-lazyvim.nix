_:

{
  # Keymaps from the baremetal LazyVim config that nvf does not provide on its
  # own: the fzf picker extra, snacks explorer/scratch/profiler, trouble,
  # noice, neotest, dial, yanky puts and the toggles. Later entries win, so
  # this file is imported last in default.nix.
  programs.nvf.settings.vim.keymaps = [
    {
      key = "<leader>,";
      mode = "n";
      action = "<cmd>FzfLua buffers sort_mru=true sort_lastused=true<cr>";
      desc = "Switch Buffer";
    }
    {
      key = "<leader>/";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").live_grep({ cwd = NvfRoot() }) end";
      desc = "Grep (Root Dir)";
    }
    {
      key = "<leader>:";
      mode = "n";
      action = "<cmd>FzfLua command_history<cr>";
      desc = "Command History";
    }
    {
      key = "<leader><space>";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").files({ cwd = NvfRoot() }) end";
      desc = "Find Files (Root Dir)";
    }
    {
      key = "<leader>fb";
      mode = "n";
      action = "<cmd>FzfLua buffers sort_mru=true sort_lastused=true<cr>";
      desc = "Buffers";
    }
    {
      key = "<leader>fB";
      mode = "n";
      action = "<cmd>FzfLua buffers<cr>";
      desc = "Buffers (all)";
    }
    {
      key = "<leader>fc";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").files({ cwd = vim.fn.stdpath(\"config\") }) end";
      desc = "Find Config File";
    }
    {
      key = "<leader>ff";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").files({ cwd = NvfRoot() }) end";
      desc = "Find Files (Root Dir)";
    }
    {
      key = "<leader>fF";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").files({ cwd = vim.uv.cwd() }) end";
      desc = "Find Files (cwd)";
    }
    {
      key = "<leader>fg";
      mode = "n";
      action = "<cmd>FzfLua git_files<cr>";
      desc = "Find Files (git-files)";
    }
    {
      key = "<leader>fr";
      mode = "n";
      action = "<cmd>FzfLua oldfiles<cr>";
      desc = "Recent";
    }
    {
      key = "<leader>fR";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").oldfiles({ cwd = vim.uv.cwd() }) end";
      desc = "Recent (cwd)";
    }
    {
      key = "<leader>gc";
      mode = "n";
      action = "<cmd>FzfLua git_commits<cr>";
      desc = "Commits";
    }
    {
      key = "<leader>gd";
      mode = "n";
      action = "<cmd>FzfLua git_diff<cr>";
      desc = "Git Diff (files)";
    }
    {
      key = "<leader>gl";
      mode = "n";
      action = "<cmd>FzfLua git_commits<cr>";
      desc = "Commits";
    }
    {
      key = "<leader>gs";
      mode = "n";
      action = "<cmd>FzfLua git_status<cr>";
      desc = "Status";
    }
    {
      key = "<leader>gS";
      mode = "n";
      action = "<cmd>FzfLua git_stash<cr>";
      desc = "Git Stash";
    }
    {
      key = "<leader>s\"";
      mode = "n";
      action = "<cmd>FzfLua registers<cr>";
      desc = "Registers";
    }
    {
      key = "<leader>s/";
      mode = "n";
      action = "<cmd>FzfLua search_history<cr>";
      desc = "Search History";
    }
    {
      key = "<leader>sa";
      mode = "n";
      action = "<cmd>FzfLua autocmds<cr>";
      desc = "Auto Commands";
    }
    {
      key = "<leader>sb";
      mode = "n";
      action = "<cmd>FzfLua lines<cr>";
      desc = "Buffer Lines";
    }
    {
      key = "<leader>sc";
      mode = "n";
      action = "<cmd>FzfLua command_history<cr>";
      desc = "Command History";
    }
    {
      key = "<leader>sC";
      mode = "n";
      action = "<cmd>FzfLua commands<cr>";
      desc = "Commands";
    }
    {
      key = "<leader>sd";
      mode = "n";
      action = "<cmd>FzfLua diagnostics_workspace<cr>";
      desc = "Diagnostics";
    }
    {
      key = "<leader>sD";
      mode = "n";
      action = "<cmd>FzfLua diagnostics_document<cr>";
      desc = "Buffer Diagnostics";
    }
    {
      key = "<leader>sg";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").live_grep({ cwd = NvfRoot() }) end";
      desc = "Grep (Root Dir)";
    }
    {
      key = "<leader>sG";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").live_grep({ cwd = vim.uv.cwd() }) end";
      desc = "Grep (cwd)";
    }
    {
      key = "<leader>sh";
      mode = "n";
      action = "<cmd>FzfLua help_tags<cr>";
      desc = "Help Pages";
    }
    {
      key = "<leader>sH";
      mode = "n";
      action = "<cmd>FzfLua highlights<cr>";
      desc = "Search Highlight Groups";
    }
    {
      key = "<leader>sj";
      mode = "n";
      action = "<cmd>FzfLua jumps<cr>";
      desc = "Jumplist";
    }
    {
      key = "<leader>sk";
      mode = "n";
      action = "<cmd>FzfLua keymaps<cr>";
      desc = "Key Maps";
    }
    {
      key = "<leader>sl";
      mode = "n";
      action = "<cmd>FzfLua loclist<cr>";
      desc = "Location List";
    }
    {
      key = "<leader>sM";
      mode = "n";
      action = "<cmd>FzfLua man_pages<cr>";
      desc = "Man Pages";
    }
    {
      key = "<leader>sm";
      mode = "n";
      action = "<cmd>FzfLua marks<cr>";
      desc = "Jump to Mark";
    }
    {
      key = "<leader>sR";
      mode = "n";
      action = "<cmd>FzfLua resume<cr>";
      desc = "Resume";
    }
    {
      key = "<leader>sq";
      mode = "n";
      action = "<cmd>FzfLua quickfix<cr>";
      desc = "Quickfix List";
    }
    {
      key = "<leader>sw";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").grep_cword({ cwd = NvfRoot() }) end";
      desc = "Word (Root Dir)";
    }
    {
      key = "<leader>sW";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").grep_cword({ cwd = vim.uv.cwd() }) end";
      desc = "Word (cwd)";
    }
    {
      key = "<leader>sw";
      mode = "x";
      lua = true;
      action = "function() require(\"fzf-lua\").grep_visual({ cwd = NvfRoot() }) end";
      desc = "Selection (Root Dir)";
    }
    {
      key = "<leader>sW";
      mode = "x";
      lua = true;
      action = "function() require(\"fzf-lua\").grep_visual({ cwd = vim.uv.cwd() }) end";
      desc = "Selection (cwd)";
    }
    {
      key = "<leader>uC";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").colorschemes() end";
      desc = "Colorscheme with Preview";
    }
    {
      key = "<leader>ss";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").lsp_document_symbols() end";
      desc = "Goto Symbol";
    }
    {
      key = "<leader>sS";
      mode = "n";
      lua = true;
      action = "function() require(\"fzf-lua\").lsp_live_workspace_symbols() end";
      desc = "Goto Symbol (Workspace)";
    }
    {
      key = "<leader>st";
      mode = "n";
      lua = true;
      action = "function() require(\"todo-comments.fzf\").todo() end";
      desc = "Todo";
    }
    {
      key = "<leader>sT";
      mode = "n";
      lua = true;
      action = "function() require(\"todo-comments.fzf\").todo({ keywords = { \"TODO\", \"FIX\", \"FIXME\" } }) end";
      desc = "Todo/Fix/Fixme";
    }
    {
      key = "<leader>e";
      mode = "n";
      lua = true;
      action = "function() Snacks.explorer({ cwd = NvfRoot() }) end";
      desc = "Explorer Snacks (root dir)";
    }
    {
      key = "<leader>E";
      mode = "n";
      lua = true;
      action = "function() Snacks.explorer() end";
      desc = "Explorer Snacks (cwd)";
    }
    {
      key = "<leader>fe";
      mode = "n";
      lua = true;
      action = "function() Snacks.explorer({ cwd = NvfRoot() }) end";
      desc = "Explorer Snacks (root dir)";
    }
    {
      key = "<leader>fE";
      mode = "n";
      lua = true;
      action = "function() Snacks.explorer() end";
      desc = "Explorer Snacks (cwd)";
    }
    {
      key = "<leader>.";
      mode = "n";
      lua = true;
      action = "function() Snacks.scratch() end";
      desc = "Toggle Scratch Buffer";
    }
    {
      key = "<leader>S";
      mode = "n";
      lua = true;
      action = "function() Snacks.scratch.select() end";
      desc = "Select Scratch Buffer";
    }
    {
      key = "[B";
      mode = "n";
      action = "<cmd>BufferLineMovePrev<cr>";
      desc = "Move buffer prev";
    }
    {
      key = "]B";
      mode = "n";
      action = "<cmd>BufferLineMoveNext<cr>";
      desc = "Move buffer next";
    }
    {
      key = "<leader>n";
      mode = "n";
      lua = true;
      action = "function() Snacks.picker.notifications() end";
      desc = "Notification History";
    }
    {
      key = "<leader>fn";
      mode = "n";
      lua = true;
      action = "function() Snacks.picker.notifications() end";
      desc = "notification history";
    }
    {
      key = "<leader>un";
      mode = "n";
      lua = true;
      action = "function() Snacks.notifier.hide() end";
      desc = "Dismiss All Notifications";
    }
    {
      key = "<leader>ft";
      mode = "n";
      lua = true;
      action = "function() Snacks.terminal(nil, { cwd = NvfRoot() }) end";
      desc = "Terminal (Root Dir)";
    }
    {
      key = "<leader>fT";
      mode = "n";
      lua = true;
      action = "function() Snacks.terminal() end";
      desc = "Terminal (cwd)";
    }
    {
      key = "<c-/>";
      mode = [
        "n"
        "t"
      ];
      lua = true;
      action = "function() Snacks.terminal(nil, { cwd = NvfRoot() }) end";
      desc = "Terminal (Root Dir)";
    }
    {
      key = "<c-_>";
      mode = [
        "n"
        "t"
      ];
      lua = true;
      action = "function() Snacks.terminal(nil, { cwd = NvfRoot() }) end";
      desc = "which_key_ignore";
    }
    {
      key = "<leader>gg";
      mode = "n";
      lua = true;
      action = "function() Snacks.lazygit({ cwd = NvfRoot() }) end";
      desc = "Lazygit (Root Dir)";
    }
    {
      key = "<leader>gG";
      mode = "n";
      lua = true;
      action = "function() Snacks.lazygit() end";
      desc = "Lazygit (cwd)";
    }
    {
      key = "<leader>gL";
      mode = "n";
      lua = true;
      action = "function() Snacks.picker.git_log() end";
      desc = "Git Log (cwd)";
    }
    {
      key = "<leader>gb";
      mode = "n";
      lua = true;
      action = "function() Snacks.git.blame_line() end";
      desc = "blame line";
    }
    {
      key = "<leader>p";
      mode = [
        "n"
        "x"
      ];
      lua = true;
      action = "function() Snacks.picker.yanky() end";
      desc = "Open Yank History";
    }
    {
      key = "<leader>dps";
      mode = "n";
      lua = true;
      action = "function() Snacks.profiler.scratch() end";
      desc = "Profiler Scratch Buffer";
    }
    {
      key = "<leader>bp";
      mode = "n";
      action = "<cmd>BufferLineTogglePin<cr>";
      desc = "Toggle Pin";
    }
    {
      key = "<leader>bP";
      mode = "n";
      action = "<cmd>BufferLineGroupClose ungrouped<cr>";
      desc = "Delete Non-Pinned Buffers";
    }
    {
      key = "<leader>bj";
      mode = "n";
      action = "<cmd>BufferLinePick<cr>";
      desc = "Pick Buffer";
    }
    {
      key = "<leader>bl";
      mode = "n";
      action = "<cmd>BufferLineCloseLeft<cr>";
      desc = "Delete Buffers to the Left";
    }
    {
      key = "<leader>br";
      mode = "n";
      action = "<cmd>BufferLineCloseRight<cr>";
      desc = "Delete Buffers to the Right";
    }
    {
      key = "<leader>bi";
      mode = "n";
      lua = true;
      action = "function() for _, b in ipairs(vim.api.nvim_list_bufs()) do if vim.bo[b].buflisted and vim.fn.bufwinid(b) == -1 then Snacks.bufdelete(b) end end end";
      desc = "Delete Invisible Buffers";
    }
    {
      key = "<leader>xx";
      mode = "n";
      action = "<cmd>Trouble diagnostics toggle<cr>";
      desc = "Diagnostics (Trouble)";
    }
    {
      key = "<leader>xX";
      mode = "n";
      action = "<cmd>Trouble diagnostics toggle filter.buf=0<cr>";
      desc = "Buffer Diagnostics (Trouble)";
    }
    {
      key = "<leader>cs";
      mode = "n";
      action = "<cmd>Trouble symbols toggle<cr>";
      desc = "Symbols (Trouble)";
    }
    {
      key = "<leader>cS";
      mode = "n";
      action = "<cmd>Trouble lsp toggle<cr>";
      desc = "LSP references/definitions/... (Trouble)";
    }
    {
      key = "<leader>xL";
      mode = "n";
      action = "<cmd>Trouble loclist toggle<cr>";
      desc = "Location List (Trouble)";
    }
    {
      key = "<leader>xQ";
      mode = "n";
      action = "<cmd>Trouble qflist toggle<cr>";
      desc = "Quickfix List (Trouble)";
    }
    {
      key = "<leader>xT";
      mode = "n";
      action = "<cmd>Trouble todo toggle filter = {tag = {TODO,FIX,FIXME}}<cr>";
      desc = "Todo/Fix/Fixme (Trouble)";
    }
    {
      key = "<leader>snl";
      mode = "n";
      lua = true;
      action = "function() require(\"noice\").cmd(\"last\") end";
      desc = "Noice Last Message";
    }
    {
      key = "<leader>snh";
      mode = "n";
      lua = true;
      action = "function() require(\"noice\").cmd(\"history\") end";
      desc = "Noice History";
    }
    {
      key = "<leader>sna";
      mode = "n";
      lua = true;
      action = "function() require(\"noice\").cmd(\"all\") end";
      desc = "Noice All";
    }
    {
      key = "<leader>snd";
      mode = "n";
      lua = true;
      action = "function() require(\"noice\").cmd(\"dismiss\") end";
      desc = "Dismiss All";
    }
    {
      key = "<leader>snt";
      mode = "n";
      lua = true;
      action = "function() require(\"noice\").cmd(\"fzf\") end";
      desc = "Noice Picker (Telescope/FzfLua)";
    }
    {
      key = "<leader>tt";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.run(vim.fn.expand(\"%\")) end";
      desc = "Run File (Neotest)";
    }
    {
      key = "<leader>tT";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.run(vim.uv.cwd()) end";
      desc = "Run All Test Files (Neotest)";
    }
    {
      key = "<leader>tr";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.run() end";
      desc = "Run Nearest (Neotest)";
    }
    {
      key = "<leader>tl";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.run_last() end";
      desc = "Run Last (Neotest)";
    }
    {
      key = "<leader>ts";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").summary.toggle() end";
      desc = "Toggle Summary (Neotest)";
    }
    {
      key = "<leader>to";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").output.open({ enter = true, auto_close = true }) end";
      desc = "Show Output (Neotest)";
    }
    {
      key = "<leader>tO";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").output_panel.toggle() end";
      desc = "Toggle Output Panel (Neotest)";
    }
    {
      key = "<leader>tS";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.stop() end";
      desc = "Stop (Neotest)";
    }
    {
      key = "<leader>tw";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").watch.toggle(vim.fn.expand(\"%\")) end";
      desc = "Toggle Watch (Neotest)";
    }
    {
      key = "<leader>ta";
      mode = "n";
      lua = true;
      action = "function() require(\"neotest\").run.attach() end";
      desc = "Attach to Test (Neotest)";
    }
    {
      key = "<leader>D";
      mode = "n";
      action = "<cmd>DBUIToggle<cr>";
      desc = "Toggle DBUI";
    }
    {
      key = "<leader>?";
      mode = "n";
      lua = true;
      action = "function() require(\"which-key\").show({ global = false }) end";
      desc = "Buffer Keymaps (which-key)";
    }
    {
      key = "<leader>cF";
      mode = [
        "n"
        "x"
      ];
      lua = true;
      action = "function() require(\"conform\").format({ formatters = { \"injected\" }, timeout_ms = 3000 }) end";
      desc = "Format Injected Langs";
    }
    {
      key = "<leader>cr";
      mode = "n";
      lua = true;
      expr = true;
      action = "function() return \":\" .. require(\"inc_rename\").config.cmd_name .. \" \" .. vim.fn.expand(\"<cword>\") end";
      desc = "Rename";
    }
    {
      key = "<c-w><space>";
      mode = "n";
      lua = true;
      action = "function() require(\"which-key\").show({ keys = \"<c-w>\", loop = true }) end";
      desc = "Window Hydra Mode (which-key)";
    }
    {
      key = "<leader>ui";
      mode = "n";
      lua = true;
      action = "function() vim.show_pos() end";
      desc = "Inspect Pos";
    }
    {
      key = "<leader>uI";
      mode = "n";
      lua = true;
      action = "function() vim.treesitter.inspect_tree(); vim.api.nvim_input(\"I\") end";
      desc = "Inspect Tree";
    }
    {
      key = "<c-space>";
      mode = [
        "n"
        "o"
        "x"
      ];
      lua = true;
      action = "function() require(\"flash\").treesitter({ actions = { [\"<c-space>\"] = \"next\", [\"<BS>\"] = \"prev\" } }) end";
      desc = "Treesitter Incremental Selection";
    }
    {
      key = "<C-a>";
      mode = [
        "n"
        "v"
      ];
      lua = true;
      expr = true;
      action = "function() return require(\"dial.map\").manipulate(\"increment\", \"normal\") end";
      desc = "Increment";
    }
    {
      key = "<C-x>";
      mode = [
        "n"
        "v"
      ];
      lua = true;
      expr = true;
      action = "function() return require(\"dial.map\").manipulate(\"decrement\", \"normal\") end";
      desc = "Decrement";
    }
    {
      key = "g<C-a>";
      mode = [
        "n"
        "v"
      ];
      lua = true;
      expr = true;
      action = "function() return require(\"dial.map\").manipulate(\"increment\", \"gnormal\") end";
      desc = "Increment";
    }
    {
      key = "g<C-x>";
      mode = [
        "n"
        "v"
      ];
      lua = true;
      expr = true;
      action = "function() return require(\"dial.map\").manipulate(\"decrement\", \"gnormal\") end";
      desc = "Decrement";
    }
    {
      key = "y";
      mode = [
        "n"
        "x"
      ];
      action = "<Plug>(YankyYank)";
      desc = "Yank Text";
    }
    {
      key = "p";
      mode = [
        "n"
        "x"
      ];
      action = "<Plug>(YankyPutAfter)";
      desc = "Put Text After Cursor";
    }
    {
      key = "P";
      mode = [
        "n"
        "x"
      ];
      action = "<Plug>(YankyPutBefore)";
      desc = "Put Text Before Cursor";
    }
    {
      key = "gp";
      mode = [
        "n"
        "x"
      ];
      action = "<Plug>(YankyGPutAfter)";
      desc = "Put Text After Selection";
    }
    {
      key = "gP";
      mode = [
        "n"
        "x"
      ];
      action = "<Plug>(YankyGPutBefore)";
      desc = "Put Text Before Selection";
    }
    {
      key = "]p";
      mode = "n";
      action = "<Plug>(YankyPutIndentAfterLinewise)";
      desc = "Put Indented After Cursor (Linewise)";
    }
    {
      key = "[p";
      mode = "n";
      action = "<Plug>(YankyPutIndentBeforeLinewise)";
      desc = "Put Indented Before Cursor (Linewise)";
    }
    {
      key = "]P";
      mode = "n";
      action = "<Plug>(YankyPutIndentAfterLinewise)";
      desc = "Put Indented After Cursor (Linewise)";
    }
    {
      key = "[P";
      mode = "n";
      action = "<Plug>(YankyPutIndentBeforeLinewise)";
      desc = "Put Indented Before Cursor (Linewise)";
    }
    {
      key = ">p";
      mode = "n";
      action = "<Plug>(YankyPutIndentAfterShiftRight)";
      desc = "Put and Indent Right";
    }
    {
      key = "<p";
      mode = "n";
      action = "<Plug>(YankyPutIndentAfterShiftLeft)";
      desc = "Put and Indent Left";
    }
    {
      key = ">P";
      mode = "n";
      action = "<Plug>(YankyPutIndentBeforeShiftRight)";
      desc = "Put Before and Indent Right";
    }
    {
      key = "<P";
      mode = "n";
      action = "<Plug>(YankyPutIndentBeforeShiftLeft)";
      desc = "Put Before and Indent Left";
    }
    {
      key = "=p";
      mode = "n";
      action = "<Plug>(YankyPutAfterFilter)";
      desc = "Put After Applying a Filter";
    }
    {
      key = "=P";
      mode = "n";
      action = "<Plug>(YankyPutBeforeFilter)";
      desc = "Put Before Applying a Filter";
    }
    {
      key = "<esc>";
      mode = [
        "i"
        "s"
      ];
      lua = true;
      expr = true;
      action = "function() vim.cmd(\"noh\"); return \"<esc>\" end";
      desc = "Escape and Clear hlsearch";
    }
    {
      key = "<S-CR>";
      mode = "c";
      lua = true;
      action = "function() require(\"noice\").redirect(vim.fn.getcmdline()) end";
      desc = "Redirect Cmdline";
    }
  ];

  # Globals and toggles behind the keys above; the LSP keys are attached per
  # buffer, as LazyVim does, instead of through nvf's <leader>l* defaults.
  programs.nvf.settings.vim.pluginRC.lazyvim-compat = ''
    _G.NvfRoot = function()
      return vim.fs.root(0, { ".git", "lua" }) or vim.uv.cwd()
    end

    -- lazy.nvim fires this on startup; without it, do the same on VimEnter.
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function() vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false }) end,
    })

    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function()
        local T = Snacks.toggle
        T.zen():map("<leader>uz")
        T.zoom():map("<leader>wm"):map("<leader>uZ")
        T.dim():map("<leader>uD")
        T.scroll():map("<leader>uS")
        T.indent():map("<leader>ug")
        T.treesitter():map("<leader>uT")
        T.profiler():map("<leader>dpp")
        T.profiler_highlights():map("<leader>dph")
        T.option("showtabline", { off = 0, on = vim.o.showtabline > 0 and vim.o.showtabline or 2, name = "Tabline" }):map("<leader>uA")
        T.option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2, name = "Conceal Level" }):map("<leader>uc")
        T.new({
          name = "Mini Animate",
          get = function() return not vim.g.minianimate_disable end,
          set = function(state) vim.g.minianimate_disable = not state end,
        }):map("<leader>ua")
        T.new({
          name = "Mini Pairs",
          get = function() return not vim.g.minipairs_disable end,
          set = function(state) vim.g.minipairs_disable = not state end,
        }):map("<leader>up")
        T.new({
          name = "Auto Format (Global)",
          get = function() return vim.g.nvf_format_save ~= false end,
          set = function(state) vim.g.nvf_format_save = state end,
        }):map("<leader>uf")
        T.new({
          name = "Auto Format (Buffer)",
          get = function() return vim.b.nvf_format_save ~= false and vim.g.nvf_format_save ~= false end,
          set = function(state) vim.b.nvf_format_save = state end,
        }):map("<leader>uF")
        T.new({
          name = "Render Markdown",
          get = function() return require("render-markdown.state").enabled end,
          set = function(state)
            if state then require("render-markdown").enable() else require("render-markdown").disable() end
          end,
        }):map("<leader>um")

        -- noice's LSP doc scrolling
        for _, spec in ipairs({ { "<c-f>", 4, "Scroll Forward" }, { "<c-b>", -4, "Scroll Backward" } }) do
          vim.keymap.set({ "i", "n", "s" }, spec[1], function()
            if not require("noice.lsp").scroll(spec[2]) then return spec[1] end
          end, { silent = true, expr = true, desc = spec[3] })
        end
        vim.keymap.set("n", "<leader>sn", "", { desc = "+noice" })
        vim.keymap.set("n", "<leader>t", "", { desc = "+test" })

        -- mini.animate extra: mouse wheel scrolling skips the scroll animation
        for _, dir in ipairs({ "Up", "Down" }) do
          local key = "<ScrollWheel" .. dir .. ">"
          vim.keymap.set({ "", "i" }, key, function()
            vim.g.nvf_mouse_scrolled = true
            return key
          end, { expr = true })
        end
      end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "markdown",
      callback = function(ev)
        vim.keymap.set("n", "<leader>cp", "<cmd>MarkdownPreviewToggle<cr>", { buffer = ev.buf, desc = "Markdown Preview" })
      end,
    })

    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(ev)
        local function map(mode, lhs, rhs, desc, opts)
          vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", { buffer = ev.buf, desc = desc }, opts or {}))
        end
        map("n", "gd", "<cmd>FzfLua lsp_definitions jump1=true ignore_current_line=true<cr>", "Goto Definition")
        map("n", "gr", "<cmd>FzfLua lsp_references jump1=true ignore_current_line=true<cr>", "References", { nowait = true })
        map("n", "gI", "<cmd>FzfLua lsp_implementations jump1=true ignore_current_line=true<cr>", "Goto Implementation")
        map("n", "gy", "<cmd>FzfLua lsp_typedefs jump1=true ignore_current_line=true<cr>", "Goto T[y]pe Definition")
        map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
        map("n", "K", function() return vim.lsp.buf.hover() end, "Hover")
        map("n", "gK", function() return vim.lsp.buf.signature_help() end, "Signature Help")
        map("i", "<c-k>", function() return vim.lsp.buf.signature_help() end, "Signature Help")
        map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
        map({ "n", "x" }, "<leader>cc", vim.lsp.codelens.run, "Run Codelens")
        map("n", "<leader>cC", vim.lsp.codelens.refresh, "Refresh & Display Codelens")
        map("n", "<leader>cl", function() Snacks.picker.lsp_config() end, "Lsp Info")
        map("n", "<leader>cA", function()
          vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
        end, "Source Action")
        map("n", "<leader>co", function()
          vim.lsp.buf.code_action({ apply = true, context = { only = { "source.organizeImports" }, diagnostics = {} } })
        end, "Organize Imports")
        map("n", "]]", function() Snacks.words.jump(vim.v.count1) end, "Next Reference")
        map("n", "[[", function() Snacks.words.jump(-vim.v.count1) end, "Prev Reference")
        map("n", "<a-n>", function() Snacks.words.jump(vim.v.count1, true) end, "Next Reference")
        map("n", "<a-p>", function() Snacks.words.jump(-vim.v.count1, true) end, "Prev Reference")
      end,
    })
  '';
}
