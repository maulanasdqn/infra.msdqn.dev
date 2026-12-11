{ pkgs, username, ... }:
let
  colimaCpu = "4";
  colimaMemory = "4";
  colimaDisk = "100";
  colimaStart = pkgs.writeShellScript "colima-autostart" ''
    export PATH=${pkgs.colima}/bin:/usr/bin:/bin:/usr/sbin:/sbin
    colima start --cpu ${colimaCpu} --memory ${colimaMemory} --disk ${colimaDisk} || true
  '';
in
{
  home-manager.users.${username} = {
    home.packages = with pkgs; [
      colima
      docker-client
      docker-compose
    ];

    launchd.agents.colima = {
      enable = true;
      config = {
        ProgramArguments = [ "${colimaStart}" ];

        RunAtLoad = false;
        KeepAlive = false;
        StandardOutPath = "/tmp/colima.autostart.out.log";
        StandardErrorPath = "/tmp/colima.autostart.err.log";
      };
    };

    programs.zsh.shellAliases.colima-up = "colima start --cpu ${colimaCpu} --memory ${colimaMemory} --disk ${colimaDisk}";
  };
}
