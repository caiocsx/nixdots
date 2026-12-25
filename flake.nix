{
  description = "caiocsx's NixOS and Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim.url = "github:nix-community/nixvim";
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixcord = {
      url = "github:4evy/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hyprexpo = {
      url = "github:sandwichfarm/hyprexpo";
      flake = false;
    };
    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wlctl = {
      url = "github:aashish-thapa/wlctl";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    {
      templates = import ./templates;
      formatter.x86_64-linux =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
        in
        pkgs.writeShellApplication {
          name = "format-nixdots";
          runtimeInputs = [ pkgs.findutils ];
          text = ''
            if (( $# == 0 )); then
              set -- .
            fi
            find "$@" -name .git -prune -o -type f -name '*.nix' \
              ! -name hardware-configuration.nix -exec ${pkgs.nixfmt}/bin/nixfmt {} +
            find "$@" -name .git -prune -o -type f -name '*.qml' \
              -exec ${pkgs.qt6.qtdeclarative}/bin/qmlformat -i {} +
          '';
        };
      nixosConfigurations =
        let
          user = rec {
            name = "caiocsx";
            home = "/home/${name}";
          };

          commonModules = [
            home-manager.nixosModules.home-manager
            inputs.stylix.nixosModules.stylix
            ./modules/nixos/theme
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs user; };
                users.${user.name} = import ./modules/home;
              };
            }
          ];
        in
        {
          atlas = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit inputs user; };
            modules = commonModules ++ [ ./hosts/atlas/configuration.nix ];
          };
          hyperion = nixpkgs.lib.nixosSystem {
            system = "x86_64-linux";
            specialArgs = { inherit inputs user; };
            modules = commonModules ++ [ ./hosts/hyperion/configuration.nix ];
          };
        };
    };
}
