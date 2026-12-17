### Common to all nixos host configs
# outputs nixosConfigurations.<hostName>(.config)

{ lib, pkgs, config, hostName, ... }:
{
  options.blue = {
    # (our first :) config option, allowing steam and nvidia unfree package lists to merge
    allow-unfree-packages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Unfree packages allowed in this configuration";
    };
    # (our second :) config option, hidpi screen
    hidpi = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Displays with high dpi need some tweaks, like a big pointer";
    };
  };

  config = {
    # create unfree package config from options
    nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) config.blue.allow-unfree-packages;

    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    time.timeZone = "Canada/Pacific";
    i18n.defaultLocale = "en_CA.UTF-8"; # TODO install CA locale
    # console = {
    #   font = "Lat2-Terminus16";
    #   keyMap = "us";
    #   useXkbConfig = true; # use xkb.options in tty.
    # };

    # firmware updater
    services.fwupd.enable = true;

    # emergency editor
    environment.systemPackages = with pkgs; [
      vim
    ];

    services.joycond.enable = true; # FIXME this doesn't seem to work (with bluetooth)

    users.users.kitty = {
      isNormalUser = true;
      extraGroups = [ "networkmanager" "adbusers" "wheel" "audio" ];

      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOBHw5th4Vk0sC2mJyXX8OqxXIjdnczNqCpuqB8QPFEd kitty@wintermute"
        "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBE/gJepT9mvoavcLeovJJgTh+7fhblJ4lR9d7+tA5adDBvJyLyBV95dHIlBLpNcUuRHgm6jjQ4UyUXKm/aT95m4AAAAUc3NoOmVlcDAwLndpbnRlcm11dGU= eep00@wintermute"

        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGFERq2UBqlVXV5MniABHPFzV3oEMb75g9z6UgDXnCjd kitty@deckard"
        "sk-ecdsa-sha2-nistp256@openssh.com AAAAInNrLWVjZHNhLXNoYTItbmlzdHAyNTZAb3BlbnNzaC5jb20AAAAIbmlzdHAyNTYAAABBBKBrhHBh+PgKhv45oXj11CUtF65joGywYSEZ8VNgH8C/u3fiFF4RJZ/PsdqLBXnWdeDhG824baNYF1HUjmYYegkAAAARc3NoOmVlcDAwLmRlY2thcmQ= eep00.deckard"
      ];
    };
  };
}
