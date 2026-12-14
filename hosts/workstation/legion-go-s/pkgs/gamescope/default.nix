{
  gamescope',
  fetchFromGitHub,
}:

gamescope'.overrideAttrs (old: rec {
  version = "3.17.1";

  src = fetchFromGitHub {
    owner = "ValveSoftware";
    repo = "gamescope";
    rev = version;
    fetchSubmodules = true;
    hash = "sha256-+Yb96IjD21zitkviIWsoA6lycNfv9zkb2Q1Yk5xApQA=";
  };
})
