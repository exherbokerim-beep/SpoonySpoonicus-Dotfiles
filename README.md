# SpoonySpoonicus

my hyprland rice. live wallpapers, glass blur, and everything changes color to match whatever wallpaper you pick.

started as a larp. then it actually worked.

## what you get

- 11 live wallpapers, switch with SUPER+T
- a quickshell bar (workspaces, media, wifi, volume, battery)
- app menu, lockscreen, notifications, clipboard, screenshots
- big desktop clock + music visualizer (SUPER+M if it's too much)
- kitty, zsh, nvim, tmux, mpv, zathura, btop, cava, gtk colors
- mitufetch, my own little fetch
- an installer with a secret or two

## heads up

only tested on fedora so far, and not every new feature yet. arch, artix, gentoo and nix should work but nobody has tried. void later.

you need hyprland 0.55+ with a lua config, and quickshell 0.3+.

## install

    ./install.sh --dry-run   # see what it'll install
    ./install.sh

arrows to move, space to tick, enter to go. on arch/artix get paru or yay first.

already installed? tick "UPDATE only". it asks before touching files you changed.

nix users: add the flake, import `homeModules.default` in home manager. install.sh isn't for you.

## fedora people, read this

fedora's ffmpeg can't play the wallpapers. enable [rpm fusion](https://rpmfusion.org/Configuration) (free), then:

    sudo dnf swap ffmpeg-free ffmpeg --allowerasing
    sudo dnf install hyprland-guiutils

also install JetBrainsMono Nerd Font or the icons won't show.

## keys

    SUPER+T         wallpapers
    SUPER+D         apps
    SUPER+V         clipboard
    SUPER+N         notifications
    SUPER+M         desktop widgets
    SUPER+L         lock
    SUPER+SHIFT+S   screenshot

## broke something?

run `qs -c spoonyspoonicus` and read what it yells at you.

stuck on the lockscreen: Ctrl+Alt+F3 and log in there.

## credits

look inspired by gentoolarp's dotfiles showcase. wallpapers and the sound in the installer belong to whoever made them, not me.
