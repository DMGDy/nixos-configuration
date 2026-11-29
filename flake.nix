{
  description = "Nixos config flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    nix-environments.url = "github:nix-community/nix-environments";
    # epic status bar i made
    epic-bar-rs.url = "github:DMGDy/epic-bar-rs";
    # herdr-app layouts, mods and themes (deployed by programs.herdr-app)
    herdr-layouts = {
      url = "github:DMGDy/herdr-layouts";
      flake = false;
    };
    # Digilent WaveForms + Adept runtime (Analog Discovery 2)
    waveforms = {
      url = "github:liff/waveforms-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # build-diff web service; its NixOS module runs it on framework_desktop
    build-diff = {
      url = "git+ssh://git@bitbucket.resideo.com/~276733/build-diff.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs = { self, nixpkgs, ... }@inputs: 
  let 
    system = "x86_64-linux";
    pkgs = import nixpkgs{
      inherit system;
      config = {
        allowUnfree = true;
      };
    };
  in
  {
    nixosConfigurations = {

      framework = nixpkgs.lib.nixosSystem {
        specialArgs = { 
          inherit inputs system; 
        };
        modules = [
          inputs.home-manager.nixosModules.default
          ./hosts/framework/configuration.nix
          # Custom Modules
          inputs.nixvim.nixosModules.nixvim
          ./modules/nixos/hardware.nix
        ];
      };

      t7910= nixpkgs.lib.nixosSystem {
        specialArgs = { 
          inherit inputs system; 
        };
        modules = [
          inputs.home-manager.nixosModules.default
          ./hosts/t7910/configuration.nix
          # Custom Modules
          inputs.nixvim.nixosModules.nixvim
          #./modules/nixos/hardware.nix
          ./modules/nixos/nvidia.nix
        ];
      };

      framework_desktop= nixpkgs.lib.nixosSystem {
        specialArgs = { 
          inherit inputs system; 
        };
        modules = [
          inputs.home-manager.nixosModules.default
          ./hosts/framework_desktop/configuration.nix
          inputs.nixvim.nixosModules.nixvim
        ];
      };

      ryzen_rtx = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit inputs system;
        };
        modules = [
          inputs.home-manager.nixosModules.default
          ./hosts/ryzen_rtx/configuration.nix
          # Custom Modules
          inputs.nixvim.nixosModules.nixvim
          ./modules/nixos/nvidia.nix
        ];
      };


    };
  };
}
