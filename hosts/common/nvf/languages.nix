_:

{
  programs.nvf.settings.vim = {
    autocomplete.nvim-cmp.enable = true;

    # Languages: treesitter grammars and LSPs. Linters and formatters
    # (stylua, shellcheck, shfmt, flake8) come from nix packages.
    languages = {
      enableTreesitter = true;
      enableFormat = true;
      enableExtraDiagnostics = true;

      nix.enable = true;
      bash.enable = true;
      lua.enable = true;
      clang.enable = true;
      rust = {
        enable = true;
        # rustaceanvim manages rust-analyzer itself (as in LazyVim)
        lsp.enable = false;
        extensions = {
          # lang.rust extra
          rustaceanvim.enable = true;
          crates-nvim.enable = true;
        };
      };
      python.enable = true;
      typescript.enable = true;
      tsx.enable = true;
      json.enable = true;
      yaml.enable = true;
      html.enable = true;
      tex.enable = true; # vimtex backend
      # lazyvim.json extras: docker, sql, toml, dotnet, angular, tailwind
      docker = {
        enable = true;
        # hadolint (haskell) fails to build at the pinned nixpkgs
        extraDiagnostics.enable = false;
      };
      sql.enable = true;
      toml.enable = true;
      csharp.enable = true;
      angular.enable = true;
      markdown = {
        enable = true;
        extensions.render-markdown-nvim = {
          enable = true;
          setupOpts.file_types = [ "markdown" ];
        };
      };
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      lightbulb.enable = true;
      presets.tailwindcss-language-server.enable = true; # lang.tailwind extra
      # LazyVim attaches its LSP keys per buffer (keymaps-lazyvim.nix), so
      # nvf's <leader>l* defaults are turned off.
      mappings = {
        goToDefinition = null;
        goToDeclaration = null;
        goToType = null;
        listImplementations = null;
        listReferences = null;
        nextDiagnostic = null;
        previousDiagnostic = null;
        openDiagnosticFloat = null;
        documentHighlight = null;
        listDocumentSymbols = null;
        addWorkspaceFolder = null;
        removeWorkspaceFolder = null;
        listWorkspaceFolders = null;
        listWorkspaceSymbols = null;
        hover = null;
        signatureHelp = null;
        renameSymbol = null;
        codeAction = null;
        format = null;
        toggleFormatOnSave = null;
      };
      # <leader>x* / <leader>c[sS] keys live in keymaps-lazyvim.nix
      trouble = {
        enable = true;
        mappings = {
          workspaceDiagnostics = null;
          documentDiagnostics = null;
          lspReferences = null;
          quickfix = null;
          locList = null;
          symbols = null;
        };
      };
    };
  };
}
