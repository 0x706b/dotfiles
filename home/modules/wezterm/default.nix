{ config, pkgs, ... }:
{
  home.packages = with pkgs; [ wezterm ];
  xdg.configFile."wezterm/wezterm.lua".source =
    config.lib.file.mkOutOfStoreSymlink /home/peter/dotfiles/home/modules/wezterm/wezterm.lua;
  xdg.configFile."wezterm/themes".source =
    config.lib.file.mkOutOfStoreSymlink /home/peter/dotfiles/home/modules/wezterm/themes;
}
