# SSH server, public-key logins only. Keys come from ./authorized-keys.nix;
# no password, keyboard-interactive or root login is possible, and only the
# login user may connect. Port 22 is opened on every interface (the module's
# default); narrow it with networking.firewall.interfaces if a host needs that.
{ lib, username, ... }:

let
  keys = import ./authorized-keys.nix;
in
{
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AuthenticationMethods = "publickey";
      PermitRootLogin = "no";
      AllowUsers = [ username ];
      # Few guesses and no idle half-open sessions. 6 is OpenSSH's default: key
      # auth spends one try per key the agent offers, so 3 locks out a full agent.
      MaxAuthTries = 6;
      LoginGraceTime = 20;
      ClientAliveInterval = 300;
      ClientAliveCountMax = 2;
    };
  };

  users.users.${username}.openssh.authorizedKeys.keys = keys;

  warnings = lib.optional (
    keys == [ ]
  ) "SSH is key-only but hosts/common/authorized-keys.nix is empty: nobody can log in over SSH.";
}
