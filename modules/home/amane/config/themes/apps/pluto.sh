switch_pluto() {
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/pluto/appearance"
  local tmp brand=false
  [ "${C[logo]:-}" = brand ] && brand=true
  mkdir -p "$dir" || return 1
  tmp=$(mktemp "$dir/.theme.XXXXXX") || return 1
  if cat > "$tmp" <<EOF
{
  "version": 1, "light": ${C[light]}, "brand": $brand,
  "base": "${C[base]}", "mantle": "${C[mantle]}", "crust": "${C[crust]}",
  "surface0": "${C[surface0]}", "surface1": "${C[surface1]}", "surface2": "${C[surface2]}",
  "text": "${C[text]}", "muted": "${C[subtext0]}", "icon": "${C[overlay1]}",
  "accent": "${C[accent]}", "hover": "${C[mauve]}",
  "warning": "${C[yellow]}", "error": "${C[red]}"
}
EOF
  then
    mv -f "$tmp" "$dir/theme.json" && return 0
  fi
  rm -f "$tmp"
  return 1
}
