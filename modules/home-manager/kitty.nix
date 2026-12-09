{ config, ... }:
{
  imports = [ ./palette.nix ];

  home.sessionVariables.TERMINAL = "kitty";

  programs.kitty = {
    enable = true;

    settings = {
      font_family = "family=\"IosevkaTermSlab NF\" style=Medium";
      font_size = 16;
      background_opacity = "0.80";
      inactive_text_alpha = "1.0";
      hide_window_decorations = "yes";
      linux_display_server = "wayland";
      confirm_os_window_close = 0;
      enable_audio_bell = "no";
    }
    # Colors from the selected palette (modules/home-manager/palettes/); the
    # desktop-only extras are not Kitty settings.
    // builtins.removeAttrs config.palette.colors [ "accent2" "border" "critical_background" "warning_background" ];

    keybindings = {
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";
      "ctrl+shift+plus" = "change_font_size all +1";
      "ctrl+shift+minus" = "change_font_size all -1";
      "ctrl+shift+space" = "change_font_size all 0";
    };
  };
}
