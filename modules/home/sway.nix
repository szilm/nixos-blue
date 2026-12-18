{ pkgs, flake, osConfig, lib, ... }: let
  inherit (lib) getExe getExe';
in {
  # big pointer on hidpi
  home.pointerCursor = lib.mkIf osConfig.blue.hidpi {
    enable = true;
    package = pkgs.vanilla-dmz;
    name = "Vanilla-DMZ";
    size = 64;
  };

  # TODO: generalize this to gui in home modules
  services.gammastep = {
    enable = true;

    # Coordinates based location
    provider = "manual";

    latitude = "48.43";
    longitude = "-123.36";
  };

  wayland.windowManager.sway = {
    enable = true;
    package = null; # sway installed by NixOS

    config = let
      mod = "Mod4";

      terminal = getExe pkgs.kitty;
      menu = getExe pkgs.fuzzel;

      brightnessctl = getExe pkgs.brightnessctl;
      brightnessUp = "${brightnessctl} s 5%+";
      brightnessDown = "${brightnessctl} s 5%-";
      brightnessMin = "${brightnessctl} s 1%";

      wpctl = getExe' pkgs.wireplumber "wpctl";
      volumeUp =  "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%+ --limit 1.0";
      volumeDown = "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
      audioMute = "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
      audioMuteMic = "${wpctl} set-mute @DEFAULT_AUDIO_SOURCE@ toggle";

      shotman = getExe' pkgs.shotman "shotman"; # NOTE getExe' as shotman doesn't declare meta.mainProgram
      screenshot = "${shotman} --capture output";
      screenshotRegion = "${shotman} --capture region";
    in {
      modifier = mod; # affects modifier in default keybinds
      bars = [
        {
          position = "top";
          statusCommand = "i3status-rs config-top";
        }
      ];
      input = {
        "type:keyboard" = {
          xkb_layout = "us";
          xkb_options = "caps:escape,custom:sticky_win,custom:swap_win_alt";
        };
        "1046:58148:ZHHTech_Varmilo_Mechanical_Keyboard" = {
          xkb_variant = "dvorak";
          xkb_options = "caps:escape,custom:sticky_win,custom:varmilo";
        };
        "type:touchpad" = {
          natural_scroll = "enabled";
        };
      };
      output = {
        "*" = {
          bg = flake + /assets/wallpaper.jpg + " fill";
        };
      };
      keybindings = let
        exec = v: "exec ${v};"; # NOTE: trailing semicolon is because nix quote escapes seem to break emacs evil prepositions
      in lib.mkOptionDefault {
        "${mod}+Return" = exec terminal; # NOTE: the default keybinds use Return capitalized...

        "Menu" = exec menu;
        "${mod}+space" = exec menu; # NOTE: ... but space un-capitalized, causing bind redefinition warnings if we don't replace them

        "${mod}+Shift+e" = ''exec fish -c 'fuzzel-ask-p " really exit sway? " "  yes, exit sway  " "        no        "' && swaymsg exit'';

        "${mod}+Comma" = "layout tabbed";
        "${mod}+Period" = "layout splith";
        "${mod}+Slash" = "layout splitv";

        "${mod}+Tab" = "workspace back_and_forth";

        "XF86MonBrightnessUp" = exec brightnessUp;
        "XF86MonBrightnessDown" = exec brightnessDown;
        "${mod}+XF86MonBrightnessDown" = exec brightnessMin; # night mode

        "XF86AudioRaiseVolume" = exec volumeUp;
        "XF86AudioLowerVolume" = exec volumeDown;
        "XF86AudioMute" = exec audioMute;
        "XF86AudioMicMute" = exec audioMuteMic;

        "Print" = exec screenshot;
        "Shift+Print" = exec screenshotRegion;
      };

      defaultWorkspace = "workspace number 1";
      workspaceAutoBackAndForth = true;
      focus = {
        followMouse = true;
        mouseWarping = true;

        wrapping = "yes";

        # newWindow = "focus"; # NOTE: is this what we wanted once?
      };
    };
    extraConfig = let
      swaybg = getExe pkgs.swaybg;
    in ''
      swaybg_command ${swaybg}
    '';
  };
  services.swayidle = let
    swaymsg = getExe' pkgs.sway "swaymsg";
    display = status: "${swaymsg} 'output * power ${status}'";
  in {
    enable = true;
    timeouts = [
      { timeout = 300; command = display "off"; resumeCommand = display "on"; }
    ];
    events = {
      before-sleep = display "off"; # NOTE: added to work around https://github.com/swaywm/swayidle/issues/198
      after-resume = display "on";
    };
  };

  programs.i3status-rust = {
    enable = true;
    bars = {
      top = {
        blocks = [
          {
            block = "net";
            format = " $icon {$signal_strength $ssid|Wired connection} via $device ";
          }
          {
            block = "disk_space";
            path = "/";
            info_type = "available";
            interval = 60;
            warning = 20.0;
            alert = 10.0;
          }
          {
            block = "load";
            interval = 1;
            format = " $icon $1m.eng(w:4) ";

            info = 0.5;
            warning = 1.0;
            critical = 2.0;
          }
          { block = "sound"; }
          {
            block = "battery";
            format = " $icon $percentage ";
          }
          {
            block = "time";
            interval = 60;
            format = " $timestamp.datetime(f:'%a %d/%m %R') ";
          }
        ];
        icons = "material-nf";
      };
    };
  };

  ## supporting fish funtions
  # NOTE: how about our fuzzel exit prompt though? how to make that dependancy pure?
  programs.fish.functions = {
    fuzzel-ask-p = {
      argumentNames = "ask yes no";
      body = ''
            function _longest
                math max\((string length $argv | string join ',')\)
            end
            set width (_longest $ask $yes $no)

            set choice (string join0 $yes $no | fuzzel --dmenu0 --index --minimal-lines --width $width --prompt $ask)

            if test $choice = 0
                return 0
            end

            return 1
          '';
    };
  };

  ## software
  # NOTE: this could probably leave sway and join gui
  programs = {
    kitty = {
      enable = true;
      themeFile = "tokyo_night_night";
      settings = {
        shell = "${pkgs.fish}/bin/fish";
        font_size = 14.0;
        background_opacity = 0.9;
        confirm_os_window_close = 0;
      };
      keybindings = lib.mkOptionDefault {
        "shift+up" = "scroll_line_up";
        "shift+down" = "scroll_line_down";
        "shift+page_up" = "scroll_page_up";
        "shift+page_down" = "scroll_page_down";
      };
    };

    fuzzel = {
      enable = true;
      settings.main.dpi-aware = "no";
    };
  };
}
