{
  writeShellScriptBin,
  dmidecode,
  steamos-stubs,
  holo-session-selection,
  steam-unwrapped,
  steam',

  platformArgs ? "-steamdeck -pipewire",
  ...
}@args:

let
  extraArgs = builtins.removeAttrs args [
    "lib"
    "runCommand"
    "writeShellScriptBin"
    "dmidecode"
    "steamos-stubs"
    "holo-session-selection"
    "platformArgs"
    "steam'"
  ];

  wrappedSteam = steam'.override (
    extraArgs
    // {
      inherit steam-unwrapped;

      extraPkgs =
        pkgs:
        (if args ? extraPkgs then args.extraPkgs pkgs else [ ])
        ++ [
          dmidecode
          steamos-stubs
          holo-session-selection
        ];
      extraProfile = (args.extraProfile or "") + ''
        export PATH=${steamos-stubs}/bin:$PATH
      '';

      extraBwrapArgs = (args.extraBwrapArgs or [ ]) ++ [
        "--bind /tmp /tmp"
      ];

      extraArgs = (args.extraArgs or "") + " " + platformArgs;
    }
  );
in
wrappedSteam
