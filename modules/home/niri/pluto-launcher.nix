# The native Pluto client (release build), with the libraries its shell
# provides; it connects to the server on this machine's `port`, with the access
# token from ~/.config/pluto/token when that file exists; its own arguments (a
# pluto:// link) follow
{ lib, pkgs, port }:

pkgs.writeShellScript "pluto" ''
  export LD_LIBRARY_PATH=${lib.makeLibraryPath (with pkgs; [ vulkan-loader libGL wayland libxkbcommon libx11 libxcursor libxi libxrandr dbus ])}
  token="''${XDG_CONFIG_HOME:-$HOME/.config}/pluto/token"
  if [ -r "$token" ]; then
    set -- --token-file "$token" "$@"
  fi
  exec "$HOME/Projects/Pluto/target/release/pluto" --server http://127.0.0.1:${toString port} "$@"
''
