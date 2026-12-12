# SpoonySpoonicus-Dotfiles
Yall this is SpoonySpoonicus dotfiles.
This Dotfiles inspired by gentoolarps I dont want beg someone for only wm dotfiles
this dotfile needs Hyprland tiling WM
Spoony supports Arch(or arch based distros except artix) Artix Fedora Gentoo with GURU overlay Nix OS
How do we install it?
first u need install git for clone my repo:
git clone https://github.com/exherbokerim-beep/SpoonySpoonicus-Dotfiles.git
and then cd onto it
ls
and look at file name and type:
cd SpoonySpoonicus-Dotfiles
and then type:
bash install.sh
if u use nix
Add it to your flake.nix inputs:
inputs.spoony.url = "path:/home/YOURNAME/SpoonySpoonicus";
Make sure inputs reaches Home Manager, for example with home-manager.extraSpecialArgs = { inherit inputs; };.
In configuration.nix:
programs.hyprland.enable = true;
programs.zsh.enable = true;
security.polkit.enable = true;
networking.networkmanager.enable = true;
services.pipewire = { enable = true; pulse.enable = true; };
Andd rebuild:
sudo nixos-rebuild switch --flake /etc/nixos#YOURHOST
Hook up your configs:

~/.config/hypr/hyprland.lua: require("spoonyspoonicus")
~/.config/kitty/kitty.conf: include spoonyspoonicus.conf
~/.zshrc: source ~/.config/zsh/spoonyspoonicus.zsh
~/.config/cava/config: under [color], add theme = 'spoonyspoonicus'
Neovim's init.lua, if you use it: require("spoonyspoonicus")
anddd Finally u installed #SPOONY
