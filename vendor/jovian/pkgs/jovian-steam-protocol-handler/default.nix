{
  writeShellScript,
  steam-run,
}:
writeShellScript "jovian-steam-protocol-handler" ''
  exec ${steam-run}/bin/steam-run ~/.steam/root/ubuntu12_32/steam "$@"
''
