# tmux config. Plugins come from nixpkgs: the dotfiles repo tracks them as
# submodule pointers with no .gitmodules, so they would be empty there.
# The config is ~/.config/tmux/tmux.conf; a ~/.tmux.conf would shadow it.
{ pkgs, ... }:

let
  # Not in nixpkgs; pinned to the same commit the dotfiles submodule used.
  tmux-themepack = pkgs.tmuxPlugins.mkTmuxPlugin {
    pluginName = "tmux-themepack";
    version = "unstable-2020-01-02";
    rtpFilePath = "themepack.tmux";
    src = pkgs.fetchFromGitHub {
      owner = "jimeh";
      repo = "tmux-themepack";
      rev = "7c59902f64dcd7ea356e891274b21144d1ea5948";
      hash = "sha256-c5EGBrKcrqHWTKpCEhxYfxPeERFrbTuDfcQhsUAbic4=";
    };
  };
in
{
  programs.tmux = {
    enable = true;
    prefix = "C-a";
    mouse = true;
    keyMode = "vi";
    escapeTime = 10;
    terminal = "screen-256color";
    sensibleOnTop = false; # tmux-sensible is not loaded

    extraConfig = ''
      set-option -ga terminal-overrides ",xterm-256color:Tc"

      unbind %
      bind | split-window -h
      unbind '"'
      bind - split-window -v

      unbind r
      bind r source-file ~/.config/tmux/tmux.conf

      bind -r j resize-pane -D 5
      bind -r k resize-pane -U 5
      bind -r l resize-pane -R 5
      bind -r h resize-pane -L 5
      bind -r m resize-pane -Z

      bind-key -T copy-mode-vi 'v' send -X begin-selection
      bind-key -T copy-mode-vi 'y' send -X copy-selection
      unbind -T copy-mode-vi MouseDragEnd1Pane # stay in copy mode after mouse drag
    '';

    # continuum must stay last (it hooks status-right).
    plugins = [
      pkgs.tmuxPlugins.vim-tmux-navigator # Ctrl-hjkl across tmux panes and nvim
      {
        plugin = tmux-themepack;
        extraConfig = "set -g @themepack 'powerline/default/cyan'";
      }
      {
        plugin = pkgs.tmuxPlugins.resurrect;
        extraConfig = "set -g @resurrect-capture-pane-contents 'on'";
      }
      {
        plugin = pkgs.tmuxPlugins.continuum;
        extraConfig = "set -g @continuum-restore 'on'";
      }
    ];
  };
}
