{ lib, ... }:

{
  programs.nvf.settings.vim = {

    # mini.pairs, as in LazyVim (not nvim-autopairs). LazyVim also enables
    # pairs in command mode; its skip_next/skip_ts/markdown wrapper is not
    # ported because those are LazyVim options, not mini.pairs ones.
    mini.pairs = {
      enable = true;
      setupOpts.modes = {
        insert = true;
        command = true;
        terminal = false;
      };
    };

    # gc/gcc/gco come from Neovim itself, as in LazyVim (no comment plugin).

    # LazyVim keeps gitsigns' maps buffer-local (]h [h <leader>gh*), so the
    # nvf defaults (<leader>h*, <leader>t*, ]c [c) are turned off and the
    # same maps are attached from on_attach.
    git.gitsigns = {
      enable = true;
      mappings = {
        nextHunk = null;
        previousHunk = null;
        stageHunk = null;
        undoStageHunk = null;
        resetHunk = null;
        stageBuffer = null;
        resetBuffer = null;
        previewHunk = null;
        blameLine = null;
        toggleBlame = null;
        diffThis = null;
        diffProject = null;
        toggleDeleted = null;
      };
      setupOpts.on_attach = {
        _type = "lua-inline";
        expr = ''
          function(buffer)
            local gs = package.loaded.gitsigns
            local function map(mode, l, r, desc)
              vim.keymap.set(mode, l, r, { buffer = buffer, desc = desc })
            end
            map("n", "]h", function()
              if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
            end, "Next Hunk")
            map("n", "[h", function()
              if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
            end, "Prev Hunk")
            map("n", "]H", function() gs.nav_hunk("last") end, "Last Hunk")
            map("n", "[H", function() gs.nav_hunk("first") end, "First Hunk")
            map({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
            map({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
            map("n", "<leader>ghS", gs.stage_buffer, "Stage Buffer")
            map("n", "<leader>ghu", gs.undo_stage_hunk, "Undo Stage Hunk")
            map("n", "<leader>ghR", gs.reset_buffer, "Reset Buffer")
            map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview Hunk Inline")
            map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame Line")
            map("n", "<leader>ghB", function() gs.blame() end, "Blame Buffer")
            map("n", "<leader>ghd", gs.diffthis, "Diff This")
            map("n", "<leader>ghD", function() gs.diffthis("~") end, "Diff This ~")
            map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", "GitSigns Select Hunk")
          end
        '';
      };
    };

    utility.motion.flash-nvim.enable = true; # s/S/r/R
    # LazyVim loads flash at startup, which also gives it f/F/t/T/;/, ; nvf
    # only loads it on the s/S/r/R keys.
    lazy.plugins."flash-nvim".lazy = lib.mkForce false;

    # mini.surround 0.18 (in nvf's nixpkgs) no longer maps update_n_lines,
    # unlike the mini.nvim version LazyVim pins on baremetal.
    keymaps = [
      {
        key = "gsn";
        mode = "n";
        lua = true;
        action = "function() require(\"mini.surround\").update_n_lines() end";
        desc = "Update `MiniSurround.config.n_lines`";
      }
    ];

    # mini.surround on the gs prefix (LazyVim's mini-surround extra); this
    # replaces nvim-surround so `s` stays flash's.
    mini.surround = {
      enable = true;
      setupOpts.mappings = {
        add = "gsa";
        delete = "gsd";
        find = "gsf";
        find_left = "gsF";
        highlight = "gsh";
        replace = "gsr";
        update_n_lines = "gsn";
        # no gs[dfFhr]l / gs[dfFhr]n variants
        suffix_last = "";
        suffix_next = "";
      };
    };

    utility.grug-far-nvim.enable = true; # <leader>sr
    utility.yanky-nvim = {
      enable = true;
      # shada backend requires shada enabled in vim.options; sqlite
      # stays persistent without it (nvf adds the dependency).
      setupOpts.ring.storage = "sqlite";
    };
    utility.leetcode-nvim.enable = true;

    # LazyVim extras ui.mini-animate and util.mini-hipatterns.
    mini.animate = {
      enable = true;
      setupOpts = {
        resize.timing = {
          _type = "lua-inline";
          expr = ''require("mini.animate").gen_timing.linear({ duration = 50, unit = "total" })'';
        };
        scroll = {
          timing = {
            _type = "lua-inline";
            expr = ''require("mini.animate").gen_timing.linear({ duration = 150, unit = "total" })'';
          };
          subscroll = {
            _type = "lua-inline";
            expr = ''
              require("mini.animate").gen_subscroll.equal({
                predicate = function(total_scroll)
                  if vim.g.nvf_mouse_scrolled then
                    vim.g.nvf_mouse_scrolled = false
                    return false
                  end
                  return total_scroll > 1
                end,
              })
            '';
          };
        };
      };
    };
    mini.hipatterns = {
      enable = true;
      setupOpts.highlighters.hex_color = {
        _type = "lua-inline";
        expr = ''require("mini.hipatterns").gen_highlighter.hex_color({ priority = 2000 })'';
      };
    };
  };
}
