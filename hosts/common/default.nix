# Shared base for all hosts. Machine-specific bits (hardware, desktop
# extras, extra packages) stay in hosts/<name>/configuration.nix.
# Hostname (the hosts table key) and username (hosts/<name>/username.nix)
# arrive via specialArgs.
{
  config,
  pkgs,
  inputs,
  hostname,
  username,
  ...
}:

{
  # install.sh and systemd-boot both need the ESP mounted at /boot; a hardware
  # config without it (stub, wrong machine, BIOS install) would not boot.
  assertions = [
    {
      assertion = config.fileSystems ? "/boot";
      message = "hosts/${hostname}/hardware-configuration.nix has no fileSystems.\"/boot\" (the UEFI ESP). Regenerate it with install.sh (REGEN_HW=1).";
    }
  ];

  imports = [
    ./nvf
    ./zsh.nix
    ./flatpak.nix
    ./secrets.nix
    ./ssh.nix
    ./hardening.nix
    ./hypr-seam.nix
  ];

  # Home Manager wiring shared by every host. Hosts add their own deltas
  # with `home-manager.users.${username} = ./home.nix;` (definitions merge).
  home-manager = {
    extraSpecialArgs = { inherit inputs username; };
    useGlobalPkgs = true;
    useUserPackages = true;
    # A file already in the way is moved aside (.hm-bak) instead of aborting activation.
    backupFileExtension = "hm-bak";
    users.${username} = ./home.nix;
  };

  networking.hostName = hostname;

  # Bootloader (UEFI systemd-boot). All hosts are UEFI installs.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # Every generation stores a kernel/initrd on the ESP; cap it.
  boot.loader.systemd-boot.configurationLimit = 10;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.auto-optimise-store = true;
  # Make `nix shell nixpkgs#x` / <nixpkgs> use the same pin as the system.
  nix.registry.nixpkgs.flake = inputs.nixpkgs;
  nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Edmonton";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_CA.UTF-8";

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Login manager (stock SDDM) + GNOME. SDDM itself runs on X11: its Wayland
  # greeter gets an invisible/broken cursor on VMware SVGA (and is flaky on
  # NVIDIA too). An X11 greeter can still launch Wayland sessions fine.
  services.displayManager.sddm.enable = true;
  services.displayManager.sddm.wayland.enable = false;
  services.desktopManager.gnome.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.hyprland = {
    enable = true;
    # REQUIRED: autostart.lua uses `uwsm app -- ...` everywhere, which only
    # works inside a uwsm-managed session. You must then pick
    # "Hyprland (uwsm-managed)" (hyprland-uwsm.desktop) in SDDM —
    # plain "Hyprland" runs without the uwsm scope and all autostart
    # entries + caelestia break. Do NOT also set
    # programs.uwsm.waylandCompositors — withUWSM already handles it.
    withUWSM = true;
    xwayland.enable = true;
  };
  # Portal for Hyprland is pulled in by the module above; gtk portal is
  # still needed for file pickers / flatpak.
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-gtk ];
  };
  security.polkit.enable = true;
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
  };

  hardware.graphics.enable = true;

  # Run unpatched dynamic binaries (Prisma engines, Playwright browsers, ...).
  programs.nix-ld.enable = true;

  # Fonts (registered with fontconfig — systemPackages would not register).
  fonts.packages = with pkgs; [ meslo-lgs-nf ];

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    kitty
    sl
    gnome-tweaks
    # NOTE: no `uwsm` here — programs.hyprland.withUWSM above provides the
    # uwsm integration (PAM/systemd entries). A raw package install does not.
    # Runtime deps backing autostart.lua / bind.lua (nm-applet, hypridle,
    # wl-paste, cliphist, clipse, polkit agent). Without these the
    # compositor starts but the session looks dead.
    hypridle
    hyprlock
    hyprpolkitagent
    networkmanagerapplet
    wl-clipboard
    cliphist
    clipse
    zsh-powerlevel10k
    fastfetch
    # tmux config + plugins: Home Manager (./tmux.nix).
    foot
    gcc
    fzf
    python3
    pipenv
    tmux
    zoxide
    tree-sitter
  ];

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Password policy: accounts are mutable, and the login password is set on the
  # machine (install.sh runs `passwd`, or the graphical installer did) rather than
  # stored in this repo. Nothing here can create a passwordless login, and sudo
  # always asks for the wheel user's password.
  users.mutableUsers = true;
  users.allowNoPasswordLogin = false;
  security.sudo.wheelNeedsPassword = true;

  # Login user; the name comes from hosts/<host>/username.nix.
  users.users.${username} = {
    isNormalUser = true;
    description = username;
    shell = pkgs.zsh;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    # NOTE: no user `packages` — system-wide tools live in systemPackages,
    # user tools in Home Manager (home.packages); firefox is programs.firefox.
  };

  # The NixOS release this config was first installed on. It only selects
  # stateful defaults (file locations, database versions); do not bump it to
  # upgrade, see `system.stateVersion` in the NixOS manual.
  system.stateVersion = "25.11";
}
