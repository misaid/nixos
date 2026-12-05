# Configs from the dotfiles flake input (github:misaid/dotfiles), placed by
# Home Manager. nvim, zsh,
# spicetify and tmux are NOT taken from there; the flake owns them.
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

let
  cfg = config.my.dotfiles;
  live = cfg.live != null;
  cfgDir = name: "${inputs.dotfiles}/${name}/.config/${name}";
  liveDir = name: "${cfg.live}/${name}/.config/${name}";
  link = config.lib.file.mkOutOfStoreSymlink;

  # Static configs. Store mode: symlinked per file (recursive), read-only, so
  # the directory stays writable for apps that add files next to them. Live
  # mode (my.dotfiles.live): the whole directory links into your checkout.
  linked = [
    "alacritty"
    "cava"
    "fastfetch"
    "ghostty"
    "hypr"
    "hyprpanel"
    "jrnl"
    "kitty"
    "lazygit"
    "mpv"
    "neofetch"
    "zathura"
    "zed"
  ];

  # Configs the app rewrites at runtime (links would make it write into the
  # repo, or fail when read-only): copied once if missing, then owned by the
  # app. Never live-linked.
  seeded = [
    "btop"
    "caelestia"
    "qBittorrent"
    "vlc"
  ];

  # Entries that must not come from the checkout in live mode. These apps are
  # linked entry by entry instead of as one directory.
  exclude = {
    # the dotfiles repo tracks this as an empty submodule; nixpkgs supplies it
    alacritty = [ "themes" ];
    # per-host replacements (cfg.hyprOverrides)
    hypr = lib.attrNames cfg.hyprOverrides;
  };

  hyprDir = pkgs.runCommandLocal "hypr-config" { } ''
    cp -r ${cfgDir "hypr"} $out
    chmod -R u+w $out
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (file: text: "cp ${pkgs.writeText file text} $out/${file}") cfg.hyprOverrides
    )}
  '';

  storeSource = name: if name == "hypr" then hyprDir else cfgDir name;

  entriesOf =
    name:
    lib.mapAttrs'
      (entry: _: lib.nameValuePair "${name}/${entry}" { source = link "${liveDir name}/${entry}"; })
      (
        lib.filterAttrs (entry: _: !(builtins.elem entry (exclude.${name} or [ ]))) (
          builtins.readDir (cfgDir name)
        )
      );

  linkApp =
    name:
    if !live then
      {
        ${name} = {
          source = storeSource name;
          recursive = true;
        };
      }
    else if (exclude.${name} or [ ]) == [ ] then
      { ${name}.source = link (liveDir name); }
    else
      entriesOf name;
in
{
  options.my.dotfiles = {
    hyprOverrides = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      example = lib.literalExpression ''{ "environment.lua" = "hl.env(\"AQ_NO_ATOMIC\", \"1\")"; }'';
      description = ''
        Per-host replacements for files in the dotfiles' hypr directory, keyed
        by file name (for example `environment.lua` for GPU env or
        `monitor.lua` for the output layout). A replaced file is replaced
        whole, so it must carry everything the original did that the host
        still wants.
      '';
    };

    live = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/home/me/dotfiles";
      description = ''
        Absolute path of a writable checkout of the dotfiles repo. When set,
        the static configs symlink into it (edits are live and show up in
        git) instead of into the read-only store copy. The checkout is cloned
        on activation if missing. Not reproducible from the flake alone;
        leave null for CI and throwaway machines.
      '';
    };

    repo = lib.mkOption {
      type = lib.types.str;
      default = "https://github.com/misaid/dotfiles";
      description = "Where to clone the live checkout from.";
    };
  };

  config = {
    xdg.configFile =
      lib.foldl' (acc: name: acc // linkApp name) { } linked
      // {
        "alacritty/themes/themes".source = "${pkgs.alacritty-theme}/share/alacritty-theme";
      }
      // lib.optionalAttrs live (
        lib.mapAttrs' (file: text: lib.nameValuePair "hypr/${file}" { inherit text; }) cfg.hyprOverrides
      );

    # Wallpapers stay store-backed even in live mode: ~/Pictures also
    # receives screenshots, which must not land in the repo.
    home.file."Pictures" = {
      source = "${inputs.dotfiles}/wallpapers/Pictures";
      recursive = true;
    };

    home.activation = {
      seedDotfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] (
        lib.concatMapStringsSep "\n" (name: ''
          if [ ! -e "$HOME/.config/${name}" ]; then
            run mkdir -p "$HOME/.config"
            run cp -r --no-preserve=mode ${cfgDir name} "$HOME/.config/${name}"
          fi
        '') seeded
      );
    }
    // lib.optionalAttrs live {
      cloneDotfiles = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        # Retry: the first activation can run before the network is usable,
        # and a failed clone leaves every live link dangling.
        if [ ! -d "${cfg.live}/.git" ]; then
          for attempt in 1 2 3; do
            run ${pkgs.git}/bin/git clone ${cfg.repo} "${cfg.live}" && break
            echo "WARN: dotfiles clone attempt $attempt/3 failed" >&2
            [ "$attempt" = 3 ] || sleep 5
          done
        fi
      '';
    };
  };
}
