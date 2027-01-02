{
  homeModule = { pkgs, ... }: {
    home.packages = [
      pkgs.ayugram-desktop
    ];

    xdg.configFile."fontconfig/conf.d/99-ayugram.conf".text = ''
      <?xml version="1.0"?>
      <fontconfig>
        <!-- Adjust the font weight to fix blurry text. -->
        <match target="pattern">
          <test name="prgname"><string>.AyuGram-wrapped</string></test>
          <test name="family"><string>Source Han Sans SC</string></test>
          <test name="weight"><const>regular</const></test>
          <edit name="weight" mode="assign"><const>medium</const></edit>
        </match>
      </fontconfig>
    '';
  };

  nixosModule = { user, lib, ... }:
    with lib; mkPersistDirsModule user [
      (ls "AyuGramDesktop")
    ];
}
