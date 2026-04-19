{ ... }:
{
  fonts = {
    fontDir.enable = true;
    fontconfig.cache32Bit = true;
  };

  fonts.fontconfig = {
    enable = true;
    hinting.enable = false;
    hinting.style = "none";

    subpixel.rgba = "rgb";
    subpixel.lcdfilter = "default";

    useEmbeddedBitmaps = false;
    antialias = true;

    defaultFonts = {
      serif = [ "Source Han Serif SC" "Noto Color Emoji" ];
      sansSerif = [ "Source Han Sans SC" "Noto Color Emoji" ];
      monospace = [ "Source Han Mono SC" "Noto Color Emoji" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };
}
