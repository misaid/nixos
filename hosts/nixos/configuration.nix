# nixos host: physical machine (RTX 2070 + Ryzen 5 3600).
# Shared base lives in ../common.
{ config, lib, pkgs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../common
  ];

  home-manager.users.${username} = ./home.nix;

  # NVIDIA RTX 2070 (Turing): proprietary driver with modesetting for
  # Wayland/Hyprland. open = false is the battle-tested pick here;
  # Turing also supports the open modules (open = true) if you prefer.
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable32Bit = true; # Steam/Proton + 32-bit games
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false; # laptops only, must stay off on desktop
    open = false;
    nvidiaSettings = true;
  };
  # Preserve VRAM across suspend so resume doesn't lose the display.
  boot.kernelParams = [ "nvidia.NVreg_PreserveVideoMemoryAllocations=1" ];

  # Extra Wayland env for NVIDIA (base Wayland vars live in ../common).
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };

  # Ryzen 5 3600 microcode updates.
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # Frame-rate friendly gaming helper (run games with gamemoderun).
  programs.gamemode.enable = true;

  # Apps for the physical box only (the vmware host stays minimal). firefox,
  # foot, kitty and qbittorrent already come from ../common.
  environment.systemPackages = with pkgs; [
    baobab # disk usage analyzer
    google-chrome
    kdePackages.dolphin
    kdePackages.qtstyleplugin-kvantum # Kvantum Manager (kvantummanager)
    thunderbird
    vscode
    # Nightly build, wrapped from the upstream AppImage (nixpkgs only has stable).
    # Bump with scripts/update-t3code-nightly.sh.
    (callPackage ../../pkgs/t3code-nightly.nix { })
  ];

  # Alpaca here rather than in ../common/flatpak.nix groups, so it is
  # installed regardless of the groups chosen in install.sh. ncspot is already
  # in the common "extras" group.
  services.flatpak.packages = [ "com.jeffser.Alpaca" ];

  programs.steam.enable = true;

  services.tailscale.enable = true;

  # Game streaming host. capSysAdmin is needed for KMS capture on Wayland.
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
  };

  # Wireshark with the dumpcap capability wrapper; members of the
  # "wireshark" group can capture without root.
  programs.wireshark.enable = true;
  users.users.${username}.extraGroups = [ "wireshark" ];
}
