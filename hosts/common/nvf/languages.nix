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
      rust.enable = true; # rust-analyzer
      python.enable = true;
      typescript.enable = true;
      tsx.enable = true;
      json.enable = true;
      yaml.enable = true;
      html.enable = true;
      tex.enable = true; # vimtex backend
      markdown = {
        enable = true;
        extensions.render-markdown-nvim = {
          enable = true;
          setupOpts.file_types = [ "markdown" "Avante" ];
        };
      };
    };

    lsp = {
      enable = true;
      formatOnSave = true;
      lightbulb.enable = true;
      trouble.enable = true;
      nvim-docs-view.enable = true;
    };
  };
}
