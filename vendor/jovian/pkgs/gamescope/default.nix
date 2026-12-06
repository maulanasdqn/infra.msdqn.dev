{
  gamescope',
  fetchFromGitHub,
}:

gamescope'.overrideAttrs (old: rec {
  version = "3.16.30.1";

  src = fetchFromGitHub {
    owner = "ValveSoftware";
    repo = "gamescope";
    rev = version;
    fetchSubmodules = true;
    hash = "sha256-LZgYvKHmWb/SZfnQ2FxnrckXsROUz50oJZ39bnGIB3A=";
  };
})
