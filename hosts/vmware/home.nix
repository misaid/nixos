# vmware host: shared config is in ../common/home.nix; only the delta is here.
_:

{
  my.dotfiles.hyprOverrides = {
    # The dotfiles' environment.lua hardcodes the NVIDIA backend (GBM_BACKEND=
    # nvidia-drm etc.) for the physical box, which crashes Hyprland on the VM's
    # virtual GPU. This swaps in the same generic vars minus NVIDIA, plus two
    # Aquamarine switches for the virtual GPU: AQ_NO_ATOMIC=1 (atomic modesetting
    # hangs/dies on vmwgfx: log stops at "slot N crtc N unassigned" with no error)
    # and AQ_NO_MODIFIERS=1 (virtual GPUs mishandle dmabuf modifiers). The name
    # matters: AQ_DRM_DISABLE_ATOMIC, used here before, is not read by Aquamarine,
    # so atomic was never actually off.
    "environment.lua" = ''
      local environment = {
        QT_QPA_PLATFORMTHEME = "qt6ct",
        XDG_CURRENT_DESKTOP = "Hyprland",
        XCURSOR_SIZE = "24",
        HYPRCURSOR_SIZE = "24",
        XDG_SESSION_TYPE = "wayland",
        ELECTRON_OZONE_PLATFORM_HINT = "wayland",
        ELECTRON_DISABLE_GPU = "true",
        ELECTRON_ENABLE_OZONE = "true",
        AQ_NO_ATOMIC = "1",
        AQ_NO_MODIFIERS = "1",
      }

      for name, value in pairs(environment) do
        hl.env(name, value)
      end
    '';

    # The dotfiles' monitor.lua describes the desktop (DP-2 at 239.5 Hz,
    # HDMI-A-1, a DP-1 mirror, workspaces 1-7 pinned to those outputs); the VM
    # has none of them. Replace the layout with "any output, native mode, placed
    # automatically" and no pinning. The workspace launchers (thunderbird,
    # spotify-launcher, ...) are deliberately not copied: those apps are not
    # installed on the VM, and a copy would only drift from the dotfiles.
    "monitor.lua" = ''
      hl.monitor({
        output = "",
        mode = "preferred",
        position = "auto",
        scale = 1,
      })

      hl.workspace_rule({ workspace = "special:obsidian" })
      hl.workspace_rule({ workspace = "special:spotify" })
    '';
  };
}
