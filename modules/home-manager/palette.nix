# Desktop color palette shared by Kitty, tmux, Herdr, Hyprland, Fuzzel, Dunst,
# Stylix and Epic Bar. Palettes live in ./palettes/<name>.nix; a host picks
# one with `palette.name`. Autumn Light stays the default.
{ config, lib, ... }:

let
  palettes = {
    autumn-light = import ./palettes/autumn-light.nix;
    winter-light = import ./palettes/winter-light.nix;
  };
in
{
  options.palette = {
    name = lib.mkOption {
      type = lib.types.enum (builtins.attrNames palettes);
      default = "autumn-light";
      description = "Desktop color palette (see modules/home-manager/palettes/).";
    };

    colors = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      readOnly = true;
      default = palettes.${config.palette.name};
      defaultText = lib.literalExpression "palettes.\${config.palette.name}";
      description = "The selected palette's colors as #rrggbb strings.";
    };
  };
}
