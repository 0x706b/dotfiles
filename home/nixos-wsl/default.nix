{ lib, pkgs, ... }:
{
  programs.zsh.initContent = lib.mkOrder 1100 ''
    export PATH="$PATH:$HOME/go/bin/windows_amd64"
    export SSH_AUTH_SOCK=$HOME/.ssh/agent.sock
  '';

  systemd.user.services.ssh-agent-relay = {
    Unit.Description = "Relay the Windows SSH agent into WSL";

    Install.WantedBy = [ "default.target" ];

    Service = {
      ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p %h/.ssh";
      ExecStart = ''${pkgs.socat}/bin/socat UNIX-LISTEN:%h/.ssh/agent.sock,fork,mode=0600,unlink-early "EXEC:%h/go/bin/windows_amd64/npiperelay.exe -ei -s //./pipe/openssh-ssh-agent,nofork"'';
      Restart = "on-failure";
      RestartSec = 2;
      UMask = "0077";
    };
  };
}
