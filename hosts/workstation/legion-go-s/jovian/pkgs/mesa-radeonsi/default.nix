{
  lib,
  stdenv,
  llvmPackages,
  mesa,
  fetchFromGitHub,
}:
let
  version = "26.1.2";
  jupiterVersion = "radeonsi-26.1.2";
in
stdenv.mkDerivation {
  pname = "mesa-radeonsi-jupiter";
  version = "${version}.${jupiterVersion}";

  src = fetchFromGitHub {
    owner = "Jovian-Experiments";
    repo = "mesa";
    rev = jupiterVersion;
    hash = "sha256-PmaoWVaO2ufHykjcDoQczLQ2/oYrpzzLWBV1sJ3J48U=";
  };

  inherit (mesa)
    buildInputs
    propagatedBuildInputs
    ;

  nativeBuildInputs = mesa.nativeBuildInputs ++ [ mesa.cross_tools ];

  postFixup = lib.replaceString "$opencl/lib/libRusticlOpenCL.so" "" mesa.postFixup;

  separateDebugInfo = true;

  mesonAutoFeatures = "auto";

  mesonFlags = [
    "-D android-libbacktrace=disabled"
    "-D b_ndebug=true"
    "-D gallium-drivers=radeonsi,llvmpipe,zink,iris,i915"
    "-D gallium-extra-hud=true"
    "-D mesa-clc=system"
    "-D gallium-rusticl=false"
    "-D gles1=disabled"
    "-D html-docs=disabled"
    "-D libunwind=disabled"
    "-D microsoft-clc=disabled"
    "-D valgrind=enabled"
    "-D video-codecs=all"
    "-D vulkan-drivers=intel,swrast"
    "-D vulkan-layers=device-select,intel-nullhw,overlay,screenshot,vram-report-limit"
    "-D gallium-mediafoundation=disabled"
    "-D amdgpu-virtio=true"
    "-D intel-virtio-experimental=true"
    "-D radeonsi-build-id=6dc25ea2b40438949c158970db654d9db358d5b1"

    "-D libgbm-external=true"
  ];
}
