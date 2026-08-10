{
  lib,
  stdenvNoCC,
  makeWrapper,
  grub2_efi,
  python3
}:
let
  botPython = python3.withPackages (pythonPackages: with pythonPackages; [
    httpx
    python-telegram-bot
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "bootdirector";
  version = "0.8.0";

  src = ./src;

  nativeBuildInputs = [
    makeWrapper
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 $src/bootdirector $out/bin/bootdirector
    wrapProgram $out/bin/bootdirector \
      --prefix PATH : ${lib.makeBinPath [ grub2_efi ]}

    install -Dm755 $src/bootdirector-srvbot.py \
      $out/bin/bootdirector-srvbot
    wrapProgram $out/bin/bootdirector-srvbot \
      --prefix PATH : ${lib.makeBinPath [ botPython ]}

    runHook postInstall
  '';

  meta = {
    description = "Build and remotely control a static-file-driven UEFI boot selector";
    homepage = "https://github.com/A1ca7raz/flakes";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "bootdirector";
  };
}
