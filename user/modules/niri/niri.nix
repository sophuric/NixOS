{
  pkgs,
  ...
}:
{
  home.packages = [ pkgs.niri ];
  xdg.portal.config.niri = {
    "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
    "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
  };
  xdg.configFile = {
    "niri/config.kdl".source = ./config.kdl;
  };
}
