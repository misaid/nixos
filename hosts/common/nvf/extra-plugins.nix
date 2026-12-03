{ pkgs, ... }:

{
  programs.nvf.settings.vim = {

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
