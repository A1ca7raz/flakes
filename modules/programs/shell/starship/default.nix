{ home, lib, ... }:
{
  programs.starship = {
    enable = true;
    enableBashIntegration = false;
    enableFishIntegration = false;
    enableInteractive = true;

    presets = [ "gruvbox-rainbow" ];
  };

  programs.fish.enable = lib.mkDefault true;
  programs.fish.interactiveShellInit = ''
    if string match -q "*pts*" (tty); and test "$TERM" != "dumb"
      starship init fish | source
      enable_transience
    end
  '';

  programs.bash.enable = lib.mkDefault true;
  programs.bash.initExtra = ''
    if [[ `tty` = *pts* ]] && [[ "$TERM" != "dumb" ]]; then
      eval "$(starship init bash --print-full-init)"
    fi
  '';
}
