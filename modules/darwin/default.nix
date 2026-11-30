{
  username,
  sshKeys ? [ ],
  ...
}:
{
  imports = [
    ./system
    ./security
    ./packages
    ./defaults
    ./fonts
    ./homebrew
    ./services
    ./android.nix
  ];

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";

    openssh.authorizedKeys.keys = sshKeys;
  };
}
