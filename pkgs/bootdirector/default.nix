{
  lib,
  stdenvNoCC,
  makeWrapper,
  grub2_efi
}:
stdenvNoCC.mkDerivation {
  pname = "bootdirector";
  version = "0.7.0";

  src = ./src;

  nativeBuildInputs = [
    makeWrapper
  ];

  nativeCheckInputs = [
    grub2_efi
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 $src/bootdirector $out/bin/bootdirector
    wrapProgram $out/bin/bootdirector \
      --prefix PATH : ${lib.makeBinPath [ grub2_efi ]}

    runHook postInstall
  '';

  meta = {
    description = "Build a static-file-driven standalone UEFI boot selector";
    homepage = "https://github.com/A1ca7raz/flakes";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "bootdirector";
  };
}
