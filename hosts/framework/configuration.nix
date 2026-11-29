# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, options, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      inputs.home-manager.nixosModules.home-manager
      ../../modules/nixos/display-manager.nix
      ../../modules/nixos/package-config/openssh.nix
      ../../modules/nixos/common-packages.nix
      ../../modules/nixos/fonts.nix
      ../../modules/nixos/steam.nix
      ../../modules/nixos/virtual.nix
      ../../modules/nixos/environment.nix
      ../../modules/nixos/nginx.nix
      ../../modules/nixos/python.nix
      ../../modules/nixos/docker.nix
      ../../modules/nixos/tailscale.nix
      ../../modules/nixos/embedded.nix
      ../../modules/nixos/distributed-builds.nix
    ];

  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/";
    };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
    };
  };

  boot.kernelParams = [ "nvme_core.default_ps_max_latency_us=0" ];
  boot.kernelPackages = pkgs.linuxPackages_6_12;
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];


  # Run unpatched prebuilt binaries; the extra libraries are for the Herdr
  # desktop app in ~/.local/share/herdr-app.
  programs.nix-ld = {
    enable = true;
    libraries = options.programs.nix-ld.libraries.default ++ (with pkgs; [
      libxcb
      libxkbcommon
      vulkan-loader
      wayland
      libGL
    ]);
  };
  services.logind = {
    settings.Login = {
      HandleLidSwitch = "hibernate";
    };
  };

  services.gnome.gnome-keyring.enable = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    download-buffer-size = 262144000;
  };

  networking.hostName = "super-nixos"; # Define your hostname.
  # Pick only one of the below networking options.

  networking.networkmanager.enable = true;  # Easiest to use and most distros use this by default.

  # Set your time zone.
  #time.timeZone = "Asia/Jakarta";
  time.timeZone = "America/New_York";
  #time.timeZone = "America/Chicago";

  # Enable CUPS to print documents.
  # services.printing.enable = true;
  # Enable touchpad support (enabled default in most desktopManager).

  services.libinput = {
    enable = true;
    touchpad.disableWhileTyping = false;
  };

  services.blueman.enable = true;

  programs.zsh.enable = true;
  nixpkgs.config.allowUnfree = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
   users.users.dylandy= {
     shell = pkgs.zsh;
     isNormalUser = true;
     extraGroups = [ "wheel"
       "sudo" 
       "input" 
       "networkmanager" 
       "vboxusers"
     ];
   };
   home-manager = {
     extraSpecialArgs = { inherit inputs; };
     users = {
       dylandy = import ./home.nix { username = "dylandy"; };
     };
   };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
   environment.systemPackages = with pkgs; [
     vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
     wget
     alacritty
     wezterm
     foot
     discord
     powerline
     powerline-fonts
     oh-my-zsh
     awww
     python3
     gccgo
     karere
     whatsapp-emoji-font
     stm32cubemx
     stm32flash
     linuxKernel.packages.linux_6_6.virtualbox
     libusb1
     perf
     vscode
     jdk
     ant
     noisetorch
     android-tools
     tor-browser
     raylib
     wineWow64Packages.waylandFull
     openshot-qt
     python312Packages.anyqt
     calibre
     ghostty
     pwvucontrol
     teleport
     prismlauncher
   ];

  programs.hyprland = {
    enable = true;
    package = inputs.hyprland.packages."${pkgs.stdenv.hostPlatform.system}".hyprland;
    xwayland.enable = true;
  };

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    audio.enable = true;
    wireplumber.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  xdg.portal.enable = true;
  
  environment.sessionVariables = {
    WLR_NO_HARDWARE_CURSORS = "1";
    NIXOS_OZONE_WL = "1";
  };

  services.udev.enable =true;

  system.stateVersion = "24.05"; # Did you read the comment?

}
