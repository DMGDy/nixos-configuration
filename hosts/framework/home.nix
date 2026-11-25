{ username ? "dylandy" }:
{ config, pkgs, inputs, lib, ... }:

{
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.stylix.homeModules.stylix
    ./../../modules/home-manager/fuzzel.nix
    ./../../modules/home-manager/hyprland.nix
    ./../../modules/home-manager/xdg-apps.nix
    ./../../modules/home-manager/epic-bar.nix
    ../../modules/home-manager/nixvim.nix
    ../../modules/home-manager/stylix.nix
#    ../../modules/home-manager/eww.nix
    ../../modules/home-manager/tmux.nix
    ../../modules/home-manager/herdr.nix
    ../../modules/home-manager/hyprlock.nix
    ../../modules/home-manager/ghostty.nix
    ../../modules/home-manager/kitty.nix
  ];

  stylix.enable = true;

  # The built-in panel is the primary display (the lain lock screen draws
  # its typing log and status there). Check `hyprctl monitors` if it differs.
  hyprland.monitors.primary = "eDP-1";

  # Animated Copland OS lock screen (Serial Experiments Lain). Run
  # modules/home-manager/hyprlock/lain-assets.sh once for the show's frame.
  hyprlock.style = "lain";

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.preferXdgDirectories = true;
  home.sessionPath = 
    [
      "$HOME/.cargo/bin/"
      "$HOME/Scripts/"
      # Installer-managed tools (herdr-app, hc, codex).
      "$HOME/.local/bin"
    ];

  xdg = {
    configHome = "/home/${username}/.config";
    userDirs = {
      enable = true;
      setSessionVariables = true;
      pictures = "$~/Pictures";
      download = "$~/Downloads";
    };
  };

  programs.starship = { 
    enable = true;
    settings = {
      hostname = {
        ssh_only=false;
        ssh_symbol="🔐 ";
        format="[$ssh_symbol$hostname]($style) in ";
      };
      directory = {
        truncation_length = 0;
        truncate_to_repo = true;
      };
      username = {
        disabled = false;
        show_always = true;
        format="[$user]($style) using ";
      };
    };
  };
  programs.zsh = {
    enable = true;

    dotDir = "${config.home.homeDirectory}/.zshdir/";
    autosuggestion.enable = true;
    enableCompletion = true;
    syntaxHighlighting.enable = false;

    shellAliases = {
      ls = "ls --color=auto";
      shutdown = "sudo shutdown -h now";
      nix-reflake= "nix-reflake() { sudo nixos-rebuild switch --flake .#$1 };nix-reflake";
    };

    history = {
      share = true;
      size  = 50000;
      ignoreDups = true;
      expireDuplicatesFirst = true;
    };
    historySubstringSearch.enable = true;

    initContent = lib.mkMerge [
      (lib.mkBefore ''
        pfetch
        eval "$(starship init zsh)"
      '')
      ''
        VI_MODE_SET_CURSOR=true
        bindkey '^[[A' history-substring-search-up # or '\eOA'
        bindkey '^[[B' history-substring-search-down # or '\eOB'
        HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
      ''
    ];

    antidote = {
      enable = true;
      plugins = [
          "jeffreytse/zsh-vi-mode"
          "zpm-zsh/colors"
          "zpm-zsh/figures"
          "zsh-users/zsh-autosuggestions"
          "zsh-users/zsh-syntax-highlighting"
          "unixorn/fzf-zsh-plugin"
          "Aloxaf/fzf-tab"
          "zsh-users/zsh-history-substring-search"
      ];
    };

  };
  home.stateVersion = "24.05"; # Please read the comment before changing.

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {

   };

  programs.home-manager.enable = true;
}
