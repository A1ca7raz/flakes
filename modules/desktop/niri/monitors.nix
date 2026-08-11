{ home, ... }:
{
  wayland.windowManager.niri.settings.output = [
    {
      _args = [ "eDP-1" ];
      scale = 1;
    }
    {
      _args = [ "ASUSTek COMPUTER INC VG27AQML5A T7LMAS047802" ];
      mode = "2560x1440@300.000";
      variable-refresh-rate._props.on-demand = true;
      scale = 1;
    }
    {
      _args = [ "Beihai Century Joint Innovation Technology Co.,Ltd P2710V 0000000000000" ];
      mode = "3840x2160@160.000";
      variable-refresh-rate._props.on-demand = true;
      scale = 1.5;
    }
  ];
}
