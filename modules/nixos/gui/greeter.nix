# TUI login greeter
{ lib, pkgs, config, ... }:
let
  # NOTE: this specialization for generating TOML could/should live in the tuigreet package itself
  inherit (lib) generators isString isList;

  mkTOMLValueString =
    v:
    if isString v then
      ''"${v}"''
    else if isList v then
      "[" + lib.strings.join ", " (map mkTOMLValueString v) + "]"
    else
      generators.mkValueStringDefault {} v;

  toTOML = generators.toINI {
    mkKeyValue = generators.mkKeyValueDefault {
      mkValueString = mkTOMLValueString;
    } " = ";
  };

  tuigreetText = toTOML tuigreet.config;
  tuigreetConfig = pkgs.writeText "tuigreet.toml" tuigreetText;

  # The actual config
  dm = config.services.displayManager.sessionData.desktops;
  tuigreet.config = {
    display = { show_time = true; };
    user_menu = {
      enabled = true;
      min_uid = 1000;
      max_uid = 2000;
    };
    secret = {
      mode = "characters";
      characters = "*";
    };
    background = {
      kind = "matrix";
      fps = 60;
    };
    "background.matrix" = {
      min_speed = 0.15;
      max_speed = 0.55;
    };
    session = {
      session_dirs = ["${dm}/share/xsessions" "${dm}/share/wayland-sessions"];
    };
    remember = {
      username = false;
      session = false;
      user_session = false;
    };
  };
in
{
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = (lib.getExe pkgs.tuigreet) + " --config ${tuigreetConfig}";
      };
    };
  };
}
