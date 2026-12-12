# NixOS with Home Manager. Also set programs.hyprland.enable = true;
# and security.polkit.enable = true; in your system config.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    quickshell mpvpaper kitty zsh fastfetch zsh-autosuggestions zsh-syntax-highlighting
    nerd-fonts.jetbrains-mono cliphist wl-clipboard grim slurp satty btop cava wireplumber neovim ffmpeg fzf
  ];
  fonts.fontconfig.enable = true;
  xdg.configFile = {
    "nvim/lua/spoonyspoonicus.lua".source = ../config/nvim/spoonyspoonicus.lua;
    "quickshell/spoonyspoonicus".source = ../config/quickshell/spoonyspoonicus;
    "hypr/spoonyspoonicus.lua".source = ../config/hypr/spoonyspoonicus.lua;
    "kitty/spoonyspoonicus.conf".source = ../config/kitty/spoonyspoonicus.conf;
    "zsh/spoonyspoonicus.zsh".text = ''
      source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
      ${builtins.readFile ../config/zsh/spoonyspoonicus.zsh}
      source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    '';
    "fastfetch/spoonyspoonicus.jsonc".source = ../config/fastfetch/spoonyspoonicus.jsonc;
    "btop/themes/spoonyspoonicus.theme".source = ../config/btop/spoonyspoonicus.theme;
  };
  xdg.dataFile."spoonyspoonicus/wallpapers".source = ../wallpapers;
  home.file.".local/bin/spoony-colors" = { source = ../bin/spoony-colors; executable = true; };
  home.file.".local/bin/mitufetch" = { source = ../bin/mitufetch; executable = true; };
  xdg.dataFile."spoonyspoonicus/mitu.txt".source = ../assets/mitu.txt;
  xdg.dataFile."spoonyspoonicus/mitu-small.txt".source = ../assets/mitu-small.txt;
  home.file.".local/bin/spoony-wall" = { source = ../bin/spoony-wall; executable = true; };
}
