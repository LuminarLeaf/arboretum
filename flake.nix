{
  description = "Leaf's Collection of Trees";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";

    helium = {
      url = "github:amaanq/helium-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixCats.url = "github:LuminarLeaf/nixCats-nvim";

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    adw-catppuccin = {
      url = "github:LuminarLeaf/adw-catppuccin";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: let
    userSettings = {
      username = "leaf";
      name = "Luminar Leaf";
      git_email = "80571430+LuminarLeaf@users.noreply.github.com";
    };
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        android_sdk.accept_license = true;
      };
    };

    catppuccin-config = {
      catppuccin = {
        enable = true;
        autoEnable = false;
        sources = inputs.catppuccin.packages.${system}.overrideScope (_: _: {
          whiskers = pkgs.catppuccin-whiskers;
        });
      };
    };

    hm-modules = [
      ./home/home.nix
      inputs.catppuccin.homeModules.catppuccin
      catppuccin-config
    ];
  in {
    formatter.${system} = pkgs.alejandra;

    nixosConfigurations = {
      maple = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit userSettings;
          inherit inputs;
        };
        modules = [
          ./hosts/maple/configuration.nix
          inputs.catppuccin.nixosModules.catppuccin
          inputs.nix-index-database.nixosModules.default
          catppuccin-config

          inputs.home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.${userSettings.username}.imports = hm-modules;
              backupFileExtension = "backup-hm";

              extraSpecialArgs = {inherit userSettings inputs;};
              verbose = true;
            };
          }
        ];
      };
    };

    homeConfigurations = {
      ${userSettings.username} = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules =
          hm-modules
          ++ [
            {
              programs.home-manager.enable = true;
            }
          ];
        extraSpecialArgs = {
          inherit userSettings;
          inherit inputs;
        };
      };
    };

    packages.x86_64-linux = {
      nixCats = import ./pkgs/nixCats {
        inherit (inputs) nixCats nixpkgs;
        inherit inputs system;
      };
      tmux-mighty-scroll = pkgs.callPackage ./pkgs/tmux-mighty-scroll {};
      boorusama = pkgs.callPackage ./pkgs/boorusama {};
    };
  };
}
