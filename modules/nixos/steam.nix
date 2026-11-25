{ lib, ... }:
{
  blue.allow-unfree-packages = [
    "steam"
    "steam-original"
    "steam-unwrapped"
    "steam-run"
  ];
  programs.steam.enable = true;
}
