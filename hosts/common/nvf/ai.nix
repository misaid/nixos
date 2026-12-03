_:

{
  programs.nvf.settings.vim = {

    # Avante (provider: claude).
    assistant.avante-nvim = {
      enable = true;
      setupOpts = {
        provider = "claude";
        providers = {
          claude = {
            endpoint = "https://api.anthropic.com";
            model = "claude-sonnet-4-20250514";
            timeout = 30000;
            extra_request_body = {
              temperature = 0.75;
              max_tokens = 20480;
            };
          };
        };
      };
    };
  };
}
