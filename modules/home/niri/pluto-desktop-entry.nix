# Pluto in the app launchers: the launcher Mod+C starts, with Pluto's logo from the project's
# checkout; it also opens pluto:// links, as the project's assets/pluto.desktop does
{ config, launcher }:

{
  name = "Pluto";
  comment = "Native client for the Pluto server";
  exec = "${launcher} %u";
  icon = "${config.home.homeDirectory}/Projects/Pluto/assets/logo/pluto.png";
  terminal = false;
  categories = [ "Development" ];
  mimeType = [ "x-scheme-handler/pluto" ];
  settings.StartupWMClass = "pluto";
}
