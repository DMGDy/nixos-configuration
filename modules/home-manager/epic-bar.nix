{ config, inputs, lib, ... }:

let
  palette = config.palette.colors;
in
{
  imports = [
    inputs.epic-bar-rs.homeManagerModules.default
    ./palette.nix
  ];

  # epic-bar-rs (top status bar + bottom task bar on every display), run as a
  # systemd user service with the Hyprland session. Each display's bars show
  # the workspaces Hyprland's workspace rules give it (see hyprland.nix).
  programs.epic-bar = {
    enable = true;
    # Matches Kitty's Autumn Light palette; hosts can pick "autumn-dark".
    theme = lib.mkDefault "autumn-light";
    # Other light palettes reuse the Autumn Light stylesheet, whose colors are
    # all @define-color names; redefining them after its import recolors it.
    extraCss = lib.mkIf (config.palette.name != "autumn-light") ''
      @define-color autumn_background ${palette.background};
      @define-color autumn_foreground ${palette.foreground};
      @define-color autumn_secondary ${palette.color8};
      @define-color autumn_accent ${palette.cursor};
      @define-color autumn_selection ${palette.selection_background};
      @define-color autumn_surface ${palette.inactive_tab_background};
      @define-color autumn_border ${palette.border};
      @define-color autumn_warning ${palette.color3};
      @define-color autumn_warning_background ${palette.warning_background};
      @define-color autumn_critical_background ${palette.critical_background};
    '';
    settings = {
      # hyprland.nix binds workspaces 1-9; modifier+0 is the scratchpad.
      workspaces = 9;
    };
  };
}
