{
  config,
  lib,
  pkgs,
  sshKeys ? [ ],
  ...
}:
let
  home = config.user.home;
  sshdConfig = pkgs.writeText "sshd_config" ''
    Port 8022
    HostKey ${home}/.ssh/ssh_host_ed25519_key
    AuthorizedKeysFile ${home}/.ssh/authorized_keys
    PasswordAuthentication no
    KbdInteractiveAuthentication no
    PidFile ${home}/.ssh/sshd.pid
  '';
  authorizedKeys = pkgs.writeText "authorized_keys" (lib.concatMapStrings (key: key + "\n") sshKeys);
in
{
  environment.packages = [
    (pkgs.writeShellScriptBin "sshd-start" ''
      mkdir -p "$HOME/.ssh"
      if [ ! -f "$HOME/.ssh/ssh_host_ed25519_key" ]; then
        ${pkgs.openssh}/bin/ssh-keygen -q -t ed25519 -N "" -f "$HOME/.ssh/ssh_host_ed25519_key"
      fi
      if [ -f "$HOME/.ssh/sshd.pid" ] && kill -0 "$(cat "$HOME/.ssh/sshd.pid")" 2>/dev/null; then
        echo "sshd already running on port 8022"
      else
        ${pkgs.openssh}/bin/sshd -f ${sshdConfig} && echo "sshd started on port 8022"
      fi
    '')
  ];

  build.activation.sshAuthorizedKeys = ''
    $DRY_RUN_CMD mkdir $VERBOSE_ARG --parents "${home}/.ssh"
    $DRY_RUN_CMD install $VERBOSE_ARG -m 600 ${authorizedKeys} "${home}/.ssh/authorized_keys"
  '';
}
