# vmware host: shared config is in ../common/home.nix; only the delta is here.
_:

{
  # The dotfiles' environment.lua hardcodes the NVIDIA backend (GBM_BACKEND=
  # nvidia-drm etc.) for the physical box, which crashes Hyprland on the VM's
  # virtual GPU. This swaps in the same generic vars minus NVIDIA, plus
  # AQ_DRM_DISABLE_ATOMIC=1 — atomic modesetting hangs/dies on vmwgfx (log
  # stops at "slot N crtc N unassigned" with no error). Monitors untouched.
  my.dotfiles.hyprEnvironment = ''
    local environment = {
      QT_QPA_PLATFORMTHEME = "qt6ct",
      XDG_CURRENT_DESKTOP = "Hyprland",
      XCURSOR_SIZE = "24",
      HYPRCURSOR_SIZE = "24",
      XDG_SESSION_TYPE = "wayland",
      ELECTRON_OZONE_PLATFORM_HINT = "wayland",
      ELECTRON_DISABLE_GPU = "true",
      ELECTRON_ENABLE_OZONE = "true",
      AQ_DRM_DISABLE_ATOMIC = "1",
    }

    for name, value in pairs(environment) do
      hl.env(name, value)
    end
  '';
}
