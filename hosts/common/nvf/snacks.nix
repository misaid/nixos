_:

{
  programs.nvf.settings.vim = {

    # Debug globals from snacks.lua's init(): safe anywhere in init
    # because the bodies only touch `Snacks` when actually called.
    pluginRC.snacks-debug-globals = ''
      _G.dd = function(...) Snacks.debug.inspect(...) end
      _G.bt = function() Snacks.debug.backtrace() end
      vim.print = _G.dd
    '';

    # Snacks. setupOpts passes straight
    # through to require("snacks").setup(), Nix syntax instead of Lua,
    # with two escape hatches (both verified against pinned nvf's
    # lib/lua.nix): `{ _type = "lua-inline"; expr = "..."; }` renders a
    # value verbatim (for Lua functions), and `"@n"` attr names render
    # as positional entries (for mixed tables like the 2-pane layout).
    utility.snacks-nvim = {
      enable = true;
      setupOpts = {
        # NOTE: snacks' toggle key is `enabled`, not nvf-style `enable`.
        bigfile.enabled = true;
        quickfile.enabled = true;
        bufdelete.enabled = true;
        git.enabled = true;
        rename.enabled = true;
        statuscolumn.enabled = true;
        terminal.enabled = true;
        input.enabled = true;
        picker.enabled = true; # needed by dashboard pick() actions
        image.enabled = true;
        explorer.enabled = true;
        scope.enabled = true;
        words.enabled = true;
        indent = {
          enabled = true;
          indent.enabled = false;
          animate.enabled = false;
          scope.treesitter.enabled = true;
        };
        lazygit = {
          enabled = true;
          theme = {
            activeBorderColor = {
              fg = "DiagnosticWarn";
              bold = true;
            };
            searchingActiveBorderColor = {
              fg = "DiagnosticWarn";
              bold = true;
            };
          };
        };
        notifier = {
          enabled = true;
          timeout = 3000;
        };
        dashboard = {
          enabled = true;
          # Custom formats (needs mini.icons
          # above for the MiniIcons* groups).
          formats = {
            key = {
              _type = "lua-inline";
              expr = ''function(item) return { { "[", hl = "function" }, { item.key, hl = "key" }, { "]", hl = "function" } } end'';
            };
            header = {
              "@1" = "%s";
              align = "center";
              hl = "MiniIconsBlue";
            };
            icon = {
              _type = "lua-inline";
              expr = ''function(item) if item.file and item.icon == "file" or item.icon == "directory" then return Snacks.dashboard.icon(item.file, item.icon) end return { item.icon, width = 2, hl = "MiniIconsPurple" } end'';
            };
          };
          preset.keys = [
            {
              icon = " ";
              key = "f";
              desc = "find file";
              action = ":lua Snacks.dashboard.pick('files')";
            }
            {
              icon = " ";
              key = "s";
              desc = "restore session";
              # NOTE: the stock `section = "session"` resolver only knows
              # lazy.nvim-era session managers, so it silently drops this
              # key without lazy. Point it at persistence.nvim directly.
              action = ":lua require('persistence').load()";
            }
            {
              icon = " ";
              key = "w";
              desc = "find text";
              action = ":lua Snacks.dashboard.pick('live_grep')";
            }
            {
              icon = " ";
              key = "r";
              desc = "recent files";
              action = ":lua Snacks.dashboard.pick('oldfiles')";
            }
            {
              icon = " ";
              key = "e";
              desc = "explorer";
              action = ":lua require('mini.files').open()";
            }
            {
              icon = " ";
              key = "g";
              desc = "browse git";
              action = ":lua Snacks.lazygit()";
            }
            {
              icon = " ";
              key = "c";
              desc = "Config";
              action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})";
            }
            {
              icon = "󰭿 ";
              key = "q";
              desc = "quit";
              action = ":qa";
            }
          ];
          # Two-pane layout: `"@n"` keys render
          # as positional entries, so this becomes
          # `{ {...}, { pane = 2, {...}, ... } }` in Lua.
          sections = [
            {
              section = "terminal";
              cmd = "cbonsai --live";
              height = 19;
              padding = 1;
            }
            {
              pane = 2;
              "@1" = {
                title = "shortcuts";
                hl = "";
              };
              "@2" = {
                section = "keys";
                padding = 1;
              };
              "@3" = {
                title = "mru ";
                file = {
                  _type = "lua-inline";
                  expr = ''vim.fn.fnamemodify(".", ":~")'';
                };
                padding = 1;
              };
              "@4" = {
                section = "recent_files";
                cwd = true;
                limit = 5;
                padding = 1;
              };
              # NOTE: stock `{ section = "startup" }` calls
              # require("lazy.stats"), which doesn't exist without
              # lazy.nvim and aborts the whole dashboard render.
              # Static footer stands in.
              "@5" = {
                align = "center";
                text = "nvf";
              };
            }
          ];
        };
        styles = {
          notification = {
            border = "single";
            wo = {
              wrap = true;
              winblend = 0;
            };
          };
          "notification.history" = {
            border = "single";
          };
          lazygit = {
            border = "single";
          };
          blame_line = {
            border = "single";
            title = "git blame";
          };
        };
      };
    };
  };
}
