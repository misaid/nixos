# Baseline hardening for every host. Chosen to be invisible on a desktop that
# runs Steam, Flatpak and Hyprland: no module blacklists for things in use,
# nothing that blocks hibernation, user namespaces or ptrace of own children.
{
  # --- Boot ---------------------------------------------------------------
  # No editing kernel command lines from the boot menu (already the default,
  # stated so it stays that way), and a clean /tmp every boot.
  boot.loader.systemd-boot.editor = false;
  boot.tmp.cleanOnBoot = true;

  # Network protocols nothing here uses, a common source of kernel CVEs.
  boot.blacklistedKernelModules = [
    "dccp"
    "sctp"
    "rds"
    "tipc"
  ];

  boot.kernel.sysctl = {
    # Kernel information leaks.
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    # No unprivileged eBPF, and harden the JIT.
    "kernel.unprivileged_bpf_disabled" = 1;
    "net.core.bpf_jit_harden" = 2;
    # Nothing here replaces the running kernel via kexec.
    "kernel.kexec_load_disabled" = 1;

    # Do not honour or send ICMP redirects or source-routed packets.
    "net.ipv4.conf.all.accept_redirects" = 0;
    "net.ipv4.conf.default.accept_redirects" = 0;
    "net.ipv4.conf.all.send_redirects" = 0;
    "net.ipv4.conf.default.send_redirects" = 0;
    "net.ipv4.conf.all.accept_source_route" = 0;
    "net.ipv4.conf.default.accept_source_route" = 0;
    "net.ipv6.conf.all.accept_redirects" = 0;
    "net.ipv6.conf.default.accept_redirects" = 0;
    "net.ipv4.icmp_echo_ignore_broadcasts" = 1;
    "net.ipv4.tcp_syncookies" = 1;

    # Stop /tmp-style races on world-writable sticky directories.
    "fs.protected_fifos" = 2;
    "fs.protected_regular" = 2;
  };

  # --- Privileges ---------------------------------------------------------
  # Only wheel can run sudo (the binary is not executable by others), and only
  # wheel can talk to the Nix daemon.
  security.sudo.execWheelOnly = true;
  nix.settings.allowed-users = [ "@wheel" ];

  # --- Network ------------------------------------------------------------
  # Stated explicitly: default-deny inbound. Services open their own ports
  # (ssh.nix, and the Sunshine ports on the nixos host).
  networking.firewall.enable = true;

  # cups-browsed listens on UDP 631 and auto-adds network printers (the 2024
  # CUPS RCE chain). Local printing through CUPS itself still works.
  services.printing.browsed.enable = false;
}
