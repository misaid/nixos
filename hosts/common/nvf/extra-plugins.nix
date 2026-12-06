{ pkgs, ... }:

{
  programs.nvf.settings.vim = {

    # LazyVim's ai.supermaven extra. avante.nvim is deliberately not ported:
    # it was uninstalled on the baremetal machine (and its nixpkgs package
    # does not build at the pinned revision anyway).
    assistant = {
      supermaven-nvim = {
        enable = true;
        setupOpts = {
          keymaps.accept_suggestion = null;
          disable_inline_completion = true;
        };
      };
    };

    # Plugins with no nvf module.
    # If a rebuild complains about a missing pkgs.vimPlugins attribute,
    # delete that entry here.
    extraPlugins = {
      vimtex = {
        package = pkgs.vimPlugins.vimtex;
        setup = "vim.g.vimtex_view_method = 'zathura'";
      };
      vim-tmux-navigator = {
        package = pkgs.vimPlugins.vim-tmux-navigator;
        setup = "";
      };
      vim-be-good = {
        package = pkgs.vimPlugins.vim-be-good;
        setup = "";
      };
      img-clip = {
        package = pkgs.vimPlugins.img-clip-nvim;
        setup = ''
          require('img-clip').setup({
            default = {
              embed_image_as_base64 = false,
              prompt_for_file_name = false,
              drag_and_drop = { insert_mode = true },
              use_absolute_path = true,
            },
          })
        '';
      };
      notify = {
        # backend for noice.nvim popups
        package = pkgs.vimPlugins.nvim-notify;
        setup = "require('notify').setup({ stages = 'static' })";
      };
      noice = {
        # noice.nvim: UI for cmdline, messages and LSP docs
        package = pkgs.vimPlugins.noice-nvim;
        setup = ''
          require('noice').setup({
            lsp = {
              override = {
                ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
                ['vim.lsp.util.stylize_markdown'] = true,
                ['cmp.entry.get_documentation'] = true,
              },
            },
            presets = {
              bottom_search = true,
              command_palette = true,
              long_message_to_split = true,
            },
          })
        '';
      };
      persistence = {
        # sessions; makes the dashboard "restore session" key meaningful
        package = pkgs.vimPlugins.persistence-nvim;
        setup = "require('persistence').setup()";
      };
      todo-comments = {
        package = pkgs.vimPlugins.todo-comments-nvim;
        setup = "require('todo-comments').setup()";
      };
      mini-ai = {
        # mini.ai textobjects
        package = pkgs.vimPlugins.mini-nvim;
        setup = "require('mini.ai').setup()";
      };
      dressing = {
        # dressing.nvim (nicer vim.ui.select / vim.ui.input)
        package = pkgs.vimPlugins.dressing-nvim;
        setup = "require('dressing').setup()";
      };
      dial = {
        # <C-a>/<C-x> increment, keys in keymaps-lazyvim.nix
        package = pkgs.vimPlugins.dial-nvim;
        setup = ''
          local augend = require("dial.augend")
          require("dial.config").augends:register_group({
            default = {
              augend.integer.alias.decimal,
              augend.integer.alias.hex,
              augend.date.alias["%Y/%m/%d"],
              augend.constant.alias.bool,
              augend.semver.alias.semver,
              augend.constant.new({ elements = { "let", "const" } }),
            },
          })
        '';
      };
      inc-rename = {
        # incremental LSP rename
        package = pkgs.vimPlugins.inc-rename-nvim;
        setup = "require('inc_rename').setup()";
      };
      neotest = {
        # lazyvim.json extra test.core; python adapter only (neotest-vstest
        # is not in nixpkgs). Keys: keymaps-lazyvim.nix.
        package = pkgs.vimPlugins.neotest;
        setup = ''
          require("neotest").setup({
            adapters = {
              require("neotest-python"),
            },
            status = { virtual_text = true },
            output = { open_on_run = true },
          })
        '';
      };
      neotest-python = {
        package = pkgs.vimPlugins.neotest-python;
        setup = "";
      };
      vim-dadbod = {
        package = pkgs.vimPlugins.vim-dadbod;
        setup = "";
      };
      vim-dadbod-ui = {
        # <leader>D (lang.sql extra)
        package = pkgs.vimPlugins.vim-dadbod-ui;
        setup = "vim.g.db_ui_use_nerd_fonts = 1";
      };
      vim-dadbod-completion = {
        package = pkgs.vimPlugins.vim-dadbod-completion;
        setup = "";
      };
      venv-selector = {
        package = pkgs.vimPlugins.venv-selector-nvim;
        setup = "require('venv-selector').setup()";
      };
      smear-cursor = {
        package = pkgs.vimPlugins.smear-cursor-nvim;
        setup = "require('smear_cursor').setup()";
      };
      markdown-preview = {
        # markdown-preview.nvim (<leader>cp).
        # NOTE: on first use the plugin wants to build its node server
        # (:call mkdp#util#install), which fails from the read-only
        # /nix/store. If preview doesn't start, that build is why —
        # inline rendering via render-markdown (already enabled) always works.
        package = pkgs.vimPlugins.markdown-preview-nvim;
        setup = "";
      };
    };
  };
}
