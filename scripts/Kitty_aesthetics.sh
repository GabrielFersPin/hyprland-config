#!/usr/bin/env bash
# Interactive Rofi menu with live preview for Kitty aesthetics (colors & formatting)

set -u

KITTY_CONF="$HOME/.config/kitty/kitty.conf"
ROFI_THEME="$HOME/.config/rofi/config-kitty-style.rasi"
THEMES_SCRIPT="$HOME/.config/hypr/scripts/Kitty_themes.sh"
IDIR="$HOME/.config/swaync/images"

notify_user() {
  if command -v notify-send &>/dev/null; then
    notify-send -u low -i "${1:-$IDIR/ja.png}" "$2" "$3"
  fi
}

reload_kitty() {
  local pid
  for pid in $(pidof kitty 2>/dev/null); do
    kill -SIGUSR1 "$pid" 2>/dev/null || true
  done
}

get_conf_value() {
  local key="$1"
  local default_val="$2"
  local val
  val=$(awk -v k="$key" '$1 == k { $1=""; sub(/^[ \t]+/, ""); v=$0 } END { print v }' "$KITTY_CONF" 2>/dev/null)
  if [ -n "$val" ]; then
    printf '%s' "$val"
  else
    printf '%s' "$default_val"
  fi
}

get_current_theme() {
  local val
  val=$(awk -F'include ./kitty-themes/|\\.conf' '/^[[:space:]]*include \.\/kitty-themes\/.*\.conf/{print $2; exit}' "$KITTY_CONF" 2>/dev/null)
  printf '%s' "${val:-00-Default}"
}

set_conf_value() {
  local key="$1"
  local value="$2"
  local tmp
  tmp=$(mktemp)
  awk -v k="$key" -v v="$value" '
    BEGIN { found = 0 }
    $1 == k && !found {
      print k " " v
      found = 1
      next
    }
    { print }
    END {
      if (!found) print k " " v
    }
  ' "$KITTY_CONF" > "$tmp"
  cp "$tmp" "$KITTY_CONF"
  rm -f "$tmp"
  reload_kitty
}

# Generic live-preview submenu:
#   preview_setting <title> <kitty_key> <default_val> <option1> <option2> ...
preview_setting() {
  local title="$1"
  local key="$2"
  local default_val="$3"
  shift 3
  local options=("$@")

  local backup
  backup=$(cat "$KITTY_CONF")

  local current_val
  current_val=$(get_conf_value "$key" "$default_val")

  local selected_idx=0
  local i
  for i in "${!options[@]}"; do
    if [[ "${options[$i]}" == "$current_val" ]]; then
      selected_idx=$i
      break
    fi
  done

  while true; do
    local preview_val="${options[$selected_idx]}"
    set_conf_value "$key" "$preview_val"

    local list_str=""
    local opt
    for opt in "${options[@]}"; do
      list_str+="${opt}\n"
    done
    list_str="${list_str%\\n}"

    local chosen_idx
    chosen_idx=$(printf '%b' "$list_str" | rofi -dmenu -i \
      -format 'i' \
      -p "$title" \
      -mesg "Preview: ${preview_val}  |  Enter: Preview  |  Ctrl+S: Save  |  Esc: Revert" \
      -config "$ROFI_THEME" \
      -selected-row "$selected_idx" \
      -kb-custom-1 "Control+s")
    local rc=$?

    if [ $rc -eq 0 ]; then
      if [[ "$chosen_idx" =~ ^[0-9]+$ ]] && [ "$chosen_idx" -lt "${#options[@]}" ]; then
        selected_idx="$chosen_idx"
      fi
    elif [ $rc -eq 10 ]; then
      notify_user "$IDIR/ja.png" "Kitty $title" "Saved: $preview_val"
      return 0
    else
      printf '%s\n' "$backup" > "$KITTY_CONF"
      reload_kitty
      return 0
    fi
  done
}

choose_font() {
  local fonts=()
  mapfile -t fonts < <(kitty +list-fonts 2>/dev/null | grep -E '^[A-Za-z0-9]' | sort -u)
  if [ ${#fonts[@]} -eq 0 ]; then
    fonts=("FantasqueSansM Nerd Font Mono" "JetBrainsMono Nerd Font" "Fira Code" "Ubuntu Mono" "DejaVu Sans Mono")
  fi
  # Keep current font in list if it has a weight suffix like "... Bold"
  local current_font
  current_font=$(get_conf_value "font_family" "FantasqueSansM Nerd Font Mono")
  local found=0 f
  for f in "${fonts[@]}"; do
    if [[ "$f" == "$current_font" ]]; then found=1; break; fi
  done
  if [ $found -eq 0 ] && [ -n "$current_font" ]; then
    fonts=("$current_font" "${fonts[@]}")
  fi
  preview_setting "Font Family" "font_family" "$current_font" "${fonts[@]}"
}

choose_font_size() {
  preview_setting "Font Size" "font_size" "16.0" \
    "10.0" "11.0" "12.0" "13.0" "14.0" "15.0" "16.0" "17.0" "18.0" "20.0" "22.0" "24.0"
}

choose_opacity() {
  preview_setting "Opacity" "background_opacity" "0.9" \
    "1.0" "0.95" "0.9" "0.85" "0.8" "0.75" "0.7" "0.65" "0.6" "0.5"
}

choose_padding() {
  preview_setting "Padding" "window_padding_width" "4" \
    "0" "4" "8" "12" "16" "20" "24" "32"
}

choose_cursor() {
  preview_setting "Cursor Shape" "cursor_shape" "block" \
    "block" "beam" "underline"
}

choose_tab_bar() {
  preview_setting "Tab Bar Style" "tab_bar_style" "fade" \
    "fade" "powerline" "slant" "separator" "hidden"
}

main() {
  if [ ! -f "$KITTY_CONF" ]; then
    notify_user "$IDIR/error.png" "Kitty Config Missing" "Not found: $KITTY_CONF"
    exit 1
  fi

  # Avoid duplicate rofi instances
  pkill -x rofi 2>/dev/null || true

  while true; do
    local cur_theme cur_font cur_size cur_op cur_pad cur_cur cur_tab
    cur_theme=$(get_current_theme)
    cur_font=$(get_conf_value "font_family" "default")
    cur_size=$(get_conf_value "font_size" "16.0")
    cur_op=$(get_conf_value "background_opacity" "0.9")
    cur_pad=$(get_conf_value "window_padding_width" "4")
    cur_cur=$(get_conf_value "cursor_shape" "block")
    cur_tab=$(get_conf_value "tab_bar_style" "fade")

    local menu_items
    menu_items=$(cat <<EOF
Color Theme          [${cur_theme}]
Font Family          [${cur_font}]
Font Size            [${cur_size}]
Background Opacity   [${cur_op}]
Window Padding       [${cur_pad}px]
Cursor Shape         [${cur_cur}]
Tab Bar Style        [${cur_tab}]
Prompt Wizard (p10k) [interactive]
EOF
)

    local choice
    choice=$(printf '%s\n' "$menu_items" | rofi -dmenu -i \
      -p "Kitty Aesthetics" \
      -mesg "Select an option to preview live in open Kitty windows  |  Esc: Close" \
      -config "$ROFI_THEME")

    [ -z "$choice" ] && break

    case "$choice" in
      "Color Theme"*)          "$THEMES_SCRIPT" ;;
      "Font Family"*)          choose_font ;;
      "Font Size"*)            choose_font_size ;;
      "Background Opacity"*)   choose_opacity ;;
      "Window Padding"*)       choose_padding ;;
      "Cursor Shape"*)         choose_cursor ;;
      "Tab Bar Style"*)        choose_tab_bar ;;
      "Prompt Wizard"*)
        kitty zsh -ic 'p10k configure; echo ""; echo "Done! Press Enter to close."; read' &
        break
        ;;
    esac
  done
}

main "$@"
