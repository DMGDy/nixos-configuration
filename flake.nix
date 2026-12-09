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
      # Use the 27.05 commit from nix-community/stylix#2570 until it lands.
      # The next commit in the PR both defines and removes the Cavalier target.
      url = "github:nix-community/stylix/8e0f79f88cd6d22f116f5db14eae82e67725872d";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    nixvim = {
      url = "github:nix-community/nixvim";
    };
    # The 2.5.0 lock includes upstream's dependency hash fix (anomalyco/opencode#66375).
    opencode = {
      url = "github:anomalyco/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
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
