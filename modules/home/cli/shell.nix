### Provides a favourable shell environment
{ pkgs, flake, ... }:
{
  programs = {
    bash = { # TODO: bash by default for compatability?
      enable = true;
      initExtra = ''
        # Custom bash profile goes here
      '';
    };

    fish = {
      enable = true;
      functions = {
        __last_history_item = {
          body = "echo $history[1]";
        };
        q = { body = "exit"; };
      };
      shellAbbrs = {
        "!!" = {
          position = "anywhere";
          function = "__last_history_item";
        };
      };
      shellAliases = {
        # less = "nvimpager";
      };
      interactiveShellInit = ''
        fish_vi_key_bindings
      '';
    };

    nushell = {
      enable = true;
      loadSessionVariables = true;
    };

    # Type `z <pat>` to cd to some directory
    zoxide.enable = true;

    # Fancy shell prompt
    starship = {
      enable = true;
      # import TOML for preset and merge with settings
      # TODO: migrate preset into nix
      settings = pkgs.lib.importTOML (flake + /assets/starship-preset-tokyo-night.toml) // {
        # TODO: palette = 'kitty', palettes.kitty = {...} OR stylix?
        username = {
          style_user = "blue bold";
          style_root = "red bold";
          format = "[$user]($style) ";
          disabled = false;
          show_always = true;
        };
        hostname = {
          ssh_only = false;
          ssh_symbol = "🌐 ";
          format = "[$hostname](blue) ";
          trim_at = ".";
          disabled = false;
        };
      };
    };
  };
}
