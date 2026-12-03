# Declarative Flatpaks via nix-flatpak (module added in flake.nix).
# The set below is authoritative: anything installed by hand and not listed
# here is removed on the next rebuild (uninstallUnmanaged). Installs run in a
# systemd service after activation, so the first switch needs network.
_:

{
  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    update.onActivation = false; # updates are explicit: `fu` alias / flatpak update

    packages = [
      "app.zen_browser.zen"
      "com.discordapp.Discord"
      "com.github.johnfactotum.Foliate"
      "com.github.tchx84.Flatseal"
      "com.github.wwmm.easyeffects"
      "com.obsproject.Studio"
      "com.rafaelmardojai.Blanket"
      "com.stremio.Stremio"
      "com.usebottles.bottles"
      "io.github.hrkfdn.ncspot"
      "io.missioncenter.MissionCenter"
      "it.mijorus.gearlever"
      "md.obsidian.Obsidian"
      "org.equicord.equibop"
      "org.gnome.Calculator"
      "org.gnome.Snapshot"
      "org.gnome.SoundRecorder"
      "org.gnome.TextEditor"
      "org.gnome.Weather"
      "org.prismlauncher.PrismLauncher"
      "org.telegram.desktop"
      "org.vinegarhq.Sober"
      "page.codeberg.libre_menu_editor.LibreMenuEditor"
      "us.zoom.Zoom"
    ];
  };
}
