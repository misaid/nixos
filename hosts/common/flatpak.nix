# Declarative Flatpaks via nix-flatpak (module added in flake.nix).
# Apps are grouped; which groups a machine gets is chosen by install.sh and
# stored in hosts/<host>/flatpak-groups.nix (tracked, e.g. [ "essentials" ];
# the committed default installs every group). The selected set is
# authoritative: anything installed by hand and not in it is removed on the
# next rebuild (uninstallUnmanaged). Installs run in a systemd service after
# activation, so the first switch needs network.
{ hostname, ... }:

let
  groups = {
    essentials = [
      "app.zen_browser.zen"
      "com.discordapp.Discord"
      "com.github.tchx84.Flatseal"
      "io.missioncenter.MissionCenter"
      "it.mijorus.gearlever"
      "md.obsidian.Obsidian"
      "org.gnome.Calculator"
      "org.gnome.Snapshot"
      "org.gnome.TextEditor"
      "org.gnome.Weather"
    ];
    extras = [
      "com.usebottles.bottles"
      "com.github.johnfactotum.Foliate"
      "com.github.wwmm.easyeffects"
      "com.obsproject.Studio"
      "com.rafaelmardojai.Blanket"
      "com.stremio.Stremio"
      "io.github.hrkfdn.ncspot"
      "org.equicord.equibop"
      "org.gnome.SoundRecorder"
      "org.prismlauncher.PrismLauncher"
      "org.telegram.desktop"
      "org.vinegarhq.Sober"
      "page.codeberg.libre_menu_editor.LibreMenuEditor"
      "us.zoom.Zoom"
    ];
  };

  # Tracked per host (default: everything); install.sh overwrites it.
  selected = import ../${hostname}/flatpak-groups.nix;
  pick = g: groups.${g} or (throw "hosts/${hostname}/flatpak-groups.nix: unknown group '${g}'");
in
{
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    update.onActivation = false; # updates are explicit: `fu` alias / flatpak update

    packages = builtins.concatMap pick selected;
  };
}
