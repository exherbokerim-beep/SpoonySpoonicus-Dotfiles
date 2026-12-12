{
  description = "SpoonySpoonicus Hyprland dotfiles (NixOS)";
  outputs = { self }: { homeModules.default = import ./nix/home.nix; };
}
