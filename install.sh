#!/usr/bin/env bash
# SpoonySpoonicus installer:  ./install.sh [--dry-run]
set -e
ROOT=$(cd -- "$(dirname -- "$0")" && pwd)
DRY=0; [[ $1 == --dry-run ]] && DRY=1
(( EUID != 0 || DRY )) || { echo "Run as your normal user, not root."; exit 1; }
ID=unknown ID_LIKE=""; [[ -r /etc/os-release ]] && . /etc/os-release
case " $ID $ID_LIKE " in
  *" artix "*) D=artix ;; *" arch "*) D=arch ;; *" gentoo "*) D=gentoo ;;
  *" fedora "*) D=fedora ;; *" nixos "*) echo "NixOS: use the flake (see README)."; exit 0 ;;
  *" void "*) echo "Void support is coming soon."; exit 0 ;;
  *) echo "Unsupported distro: $ID"; exit 1 ;;
esac

names=(wallpapers kitty zsh fastfetch btop cava screenshot clipboard nvim tmux mpv zathura gtk update)
desc=("Live wallpapers" "Kitty terminal theme" "Zsh + plugins" "Fastfetch" "Btop theme" "Cava visualizer" "Screenshot + annotate" "Clipboard history" "Neovim rice" "Tmux rice" "Mpv rice" "Zathura PDF rice" "GTK app colors" "UPDATE only (keeps your edits)")
on=(1 1 1 1 1 1 1 1 1 1 1 1 1 0); cur=0

R=$'\e[1;31m' B=$'\e[40m' W=$'\e[37m' SEL=$'\e[41;30m' N=$'\e[0m'
line() { printf '%s%s %-44s %s\n' "$B" "$1" "$2" "$N"; }
draw() {
  printf '\e[H\e[2J'
  line "$R" "SpoonySpoonicus installer  [$D]"
  line "$R" "--------------------------------------------"
  for i in "${!names[@]}"; do
    m=" "; (( on[i] )) && m=x
    c=$W; (( i == cur )) && c=$SEL
    line "$c" "[$m] ${desc[i]}"
  done
  c=$W; (( cur == ${#names[@]} )) && c=$SEL
  line "$c" "???"
  line "$R" "--------------------------------------------"
  line "$W" "up/down move  space toggle"
  line "$W" "enter install  q quit"
}
# ---- easter eggs ----
egg() {
  local msg="why are u still awake?" q="????????" pid="" p i
  printf '\e[H\e[2J%s' "$R"
  if command -v cowsay >/dev/null; then cowsay "$msg"; else
    printf '%s\n' ' ________________________' "< $msg >" ' ------------------------' \
      '        \   ^__^' '         \  (oo)\_______' '            (__)\       )\/\' \
      '                ||----w |' '                ||     ||'
  fi
  sleep 2
  for p in pw-play paplay aplay; do
    command -v $p >/dev/null && { $p "$ROOT/assets/egg.wav" >/dev/null 2>&1 & pid=$!; break; }
  done
  for ((i = 0; i < 120; i++)); do
    printf '%*s%s' $((RANDOM % 30)) "" "$q "
    (( RANDOM % 3 )) || printf '\n'
    read -rsn1 -t 0.08 && break
  done
  [[ -z $pid ]] || kill $pid 2>/dev/null || true
  printf '%s' "$N"
}
printf '\e[?25l'; trap 'printf "\e[?25h%s" "$N"' EXIT
while true; do
  draw
  IFS= read -rsn1 k || exit 1
  [[ $k == $'\e' ]] && { read -rsn2 -t 1 k || k=""; }
  case $k in
    '[A'|k) cur=$(( (cur + ${#names[@]}) % (${#names[@]} + 1) )) ;;
    '[B'|j) cur=$(( (cur + 1) % (${#names[@]} + 1) )) ;;
    ' ') if (( cur == ${#names[@]} )); then egg; else on[cur]=$(( 1 - on[cur] )); fi ;;
    s) printf '\e[H\e[2J%sthere is no spoon.%s' "$R" "$N"; sleep 1.5 ;;
    q) exit 0 ;;
    '') if (( cur == ${#names[@]} )); then egg; else break; fi ;;
  esac
done
printf '\e[?25h'
want() { for i in "${!names[@]}"; do [[ ${names[i]} == "$1" ]] && return $(( 1 - on[i] )); done; return 1; }

# ---- packages ----
case $D in
  arch|artix) P=(ffmpeg hyprland quickshell mpvpaper pipewire wireplumber ttf-jetbrains-mono-nerd) ;;
  gentoo) P=(media-video/ffmpeg gui-wm/hyprland gui-apps/quickshell gui-apps/mpvpaper media-video/pipewire media-video/wireplumber media-fonts/nerdfonts) ;;
  fedora) P=(hyprland quickshell mpvpaper pipewire wireplumber) ;;
esac
add() { # add <component> <arch> <gentoo> <fedora>
  want "$1" || return 0
  case $D in arch|artix) P+=($2) ;; gentoo) P+=($3) ;; fedora) P+=($4) ;; esac
}
add kitty kitty x11-terms/kitty kitty
add zsh "fzf zsh zsh-autosuggestions zsh-syntax-highlighting" "app-shells/fzf app-shells/zsh app-shells/zsh-autosuggestions app-shells/zsh-syntax-highlighting" "fzf zsh zsh-autosuggestions zsh-syntax-highlighting"
add fastfetch fastfetch app-misc/fastfetch fastfetch
add nvim neovim app-editors/neovim neovim
add tmux tmux app-misc/tmux tmux
add mpv mpv media-video/mpv mpv
add zathura "zathura zathura-pdf-poppler" "app-text/zathura app-text/zathura-pdf-poppler" "zathura zathura-pdf-poppler"
add btop btop sys-process/btop btop
add cava cava media-sound/cava cava
add screenshot "grim slurp satty" "gui-apps/grim gui-apps/slurp gui-apps/satty" "grim slurp satty"
add clipboard "cliphist wl-clipboard" "app-misc/cliphist gui-apps/wl-clipboard" "cliphist wl-clipboard"

if (( DRY )); then
  if want update; then echo "Would update dotfiles only, no packages."; else echo "Would install: ${P[*]}"; fi
  exit 0
fi
want update || case $D in
  arch|artix)
    h=$(command -v paru || command -v yay) || { echo "Install paru or yay first."; exit 1; }
    "$h" -S --needed "${P[@]}" ;;
  gentoo)
    sudo emerge --ask --noreplace app-eselect/eselect-repository dev-vcs/git
    sudo eselect repository enable guru
    sudo emerge --sync guru
    sudo emerge --ask --noreplace "${P[@]}" ;;
  fedora)
    echo "This enables the community COPR nett00n/hyprland."
    sudo dnf install -y dnf-plugins-core
    sudo dnf copr enable nett00n/hyprland
    sudo dnf install "${P[@]}" ;;
esac

# ---- dotfiles ----
c="$HOME/.config"; share="$HOME/.local/share/spoonyspoonicus"; rec="$share/manifest"
mkdir -p "$share/wallpapers/thumbs" "$c/quickshell/spoonyspoonicus"; touch "$rec"
add_line() { touch "$2"; grep -qxF -- "$1" "$2" || printf '\n%s\n' "$1" >> "$2"; }
backup() { [[ ! -e $1 ]] || cp -r "$1" "$1.bak.$(date +%s)"; }
sum() { sha256sum "$1" | cut -d' ' -f1; }
remember() { { grep -v -- "  $2\$" "$rec" || true; echo "$1  $2"; } > "$rec.tmp"; mv "$rec.tmp" "$rec"; }

# put <source> <destination>: never silently overwrites a file you changed
put() {
  local src=$1 dst=$2 new old a
  new=$(sum "$src"); old=$(grep -- "  $dst\$" "$rec" | cut -d' ' -f1 || true)
  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst && $(sum "$dst") != "$new" && $(sum "$dst") != "$old" ]]; then
    printf '%s differs from ours. [k]eep yours / [r]eplace (with backup)? ' "$dst"
    read -r a || a=k
    if [[ $a != r ]]; then cp "$src" "$dst.new"; echo "  kept yours, ours saved as $dst.new"; return 0; fi
    backup "$dst"
  fi
  cp "$src" "$dst"; remember "$new" "$dst"
}
# part <component> <source> <destination>: updates skip parts you never installed
part() {
  want "$1" || return 1
  if want update && [[ ! -e $3 ]]; then return 1; fi
  put "$ROOT/$2" "$3"
}

for f in "$ROOT"/config/quickshell/spoonyspoonicus/*; do
  put "$f" "$c/quickshell/spoonyspoonicus/${f##*/}"
done
put "$ROOT/bin/spoony-wall" "$HOME/.local/bin/spoony-wall"
chmod +x "$HOME/.local/bin/spoony-wall"
put "$ROOT/bin/spoony-colors" "$HOME/.local/bin/spoony-colors"
chmod +x "$HOME/.local/bin/spoony-colors"
put "$ROOT/bin/mitufetch" "$HOME/.local/bin/mitufetch"
chmod +x "$HOME/.local/bin/mitufetch"
put "$ROOT/assets/mitu.txt" "$share/mitu.txt"
put "$ROOT/assets/mitu-small.txt" "$share/mitu-small.txt"
put "$ROOT/config/hypr/spoonyspoonicus.lua" "$c/hypr/spoonyspoonicus.lua"

# wallpapers: only add missing ones
if want wallpapers; then
  for f in "$ROOT"/wallpapers/*.mp4 "$ROOT"/wallpapers/thumbs/*.jpg; do
    dst="$share/wallpapers/${f#"$ROOT"/wallpapers/}"
    [[ -e $dst ]] || cp "$f" "$dst"
  done
fi

kconf=$(mktemp); cp "$ROOT/config/kitty/spoonyspoonicus.conf" "$kconf"
if ! want zsh || { want update && [[ ! -e $c/zsh/spoonyspoonicus.zsh ]]; }; then sed -i '/^shell zsh/d' "$kconf"; fi
if want kitty && { ! want update || [[ -e $c/kitty/spoonyspoonicus.conf ]]; }; then
  put "$kconf" "$c/kitty/spoonyspoonicus.conf"
  if ! want update; then backup "$c/kitty/kitty.conf"; add_line 'include spoonyspoonicus.conf' "$c/kitty/kitty.conf"; fi
fi
rm -f "$kconf"
if part zsh config/zsh/spoonyspoonicus.zsh "$c/zsh/spoonyspoonicus.zsh" && ! want update; then
  backup "$HOME/.zshrc"; add_line 'source ~/.config/zsh/spoonyspoonicus.zsh' "$HOME/.zshrc"
fi
part fastfetch config/fastfetch/spoonyspoonicus.jsonc "$c/fastfetch/spoonyspoonicus.jsonc" || true
part btop config/btop/spoonyspoonicus.theme "$c/btop/themes/spoonyspoonicus.theme" || true
if want cava && { [[ -e $c/cava/config ]] && want update || [[ ! -e $c/cava/config ]] && ! want update; }; then
  put "$ROOT/config/cava/config" "$c/cava/config"
fi
if part nvim config/nvim/spoonyspoonicus.lua "$c/nvim/lua/spoonyspoonicus.lua" && ! want update; then
  if [[ -f $c/nvim/init.vim ]]; then
    backup "$c/nvim/init.vim"; add_line 'lua require("spoonyspoonicus")' "$c/nvim/init.vim"
  else
    backup "$c/nvim/init.lua"; add_line 'require("spoonyspoonicus")' "$c/nvim/init.lua"
  fi
fi
if ! want update; then
  if [[ -f $c/hypr/hyprland.lua ]]; then
    backup "$c/hypr/hyprland.lua"; add_line 'require("spoonyspoonicus")' "$c/hypr/hyprland.lua"
  else
    echo 'No hyprland.lua found. Create one, then add: require("spoonyspoonicus")'
  fi
fi
# hook <line> <file>: add one include line at the top, once, with a backup
hook() {
  mkdir -p "$(dirname "$2")"; touch "$2"
  grep -qxF -- "$1" "$2" && return 0
  backup "$2"; { printf '%s\n' "$1"; cat "$2"; } > "$2.tmp"; cat "$2.tmp" > "$2"; rm "$2.tmp"
}
if want tmux; then hook 'source-file -q ~/.config/tmux/spoonyspoonicus.conf' "$HOME/.tmux.conf"; fi
if want mpv; then hook 'include="~~/spoonyspoonicus.conf"' "$c/mpv/mpv.conf"; fi
if want zathura; then hook 'include spoonyspoonicus' "$c/zathura/zathurarc"; fi
if want gtk; then
  for g in gtk-3.0 gtk-4.0; do hook '@import url("spoonyspoonicus.css");' "$c/$g/gtk.css"; done
fi
wall=$(cat "${XDG_STATE_HOME:-$HOME/.local/state}/spoonyspoonicus/wall" 2>/dev/null || echo golden)
"$HOME/.local/bin/spoony-colors" "$share/wallpapers/thumbs/$wall.jpg" || true
command -v ffmpeg >/dev/null || echo "Install ffmpeg to get wallpaper colors."
echo "Done. Log out and back in."
