{ config, ... }:

let
  c = config.palette.colors;
  # Fuzzel wants rrggbbaa without the leading #.
  f = color: "${builtins.substring 1 6 color}ff";
in
{
  imports = [ ./palette.nix ];

  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        namespace = "desktop-launcher";
        font = "IosevkaTermSlab NF:style=Medium:pixelsize=18";
        dpi-aware = "no";
        terminal = "kitty -e";
        icon-theme = "Papirus-Light";
        icons-enabled = true;
        list-executables-in-path = true;
        fields = "filename,name,generic,exec,keywords";
        match-mode = "fzf";
        match-counter = true;
        anchor = "center";
        width = 58;
        lines = 8;
        horizontal-pad = 24;
        vertical-pad = 18;
        inner-pad = 12;
        line-height = 28;
        prompt = ''"Search: "'';
        placeholder = "Apps and commands";
      };
      colors = {
        background = f c.background;
        text = f c.foreground;
        prompt = f c.cursor;
        placeholder = f c.color8;
        input = f c.foreground;
        match = f c.cursor;
        selection = f c.selection_background;
        selection-text = f c.foreground;
        selection-match = f c.cursor;
        counter = f c.color8;
        border = f c.active_border_color;
      };
      border = {
        width = 2;
        radius = 10;
        selection-radius = 4;
      };
    };
  };
}
