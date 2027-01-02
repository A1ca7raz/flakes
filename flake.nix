{
  description = "A1ca7raz's NixOS Configuration";

  inputs = {
    pkgs.url = "github:A1ca7raz/nurpkgs";
    modules.url = "github:A1ca7raz/nur-modules";
    flamework.url = "github:A1ca7raz/flamework";
    nix-secrets.url = "git+ssh://git@github.com/A1ca7raz/nix-secrets?shallow=1";
    nixpkgs.follows = "pkgs/nixpkgs";
    flake-parts.follows = "pkgs/flake-parts";
    dns.follows = "pkgs/dns";
  };

  outputs =
    inputs@{ self, nixpkgs, flake-parts, flamework, dns, ... }:
    let
      lib = flamework.lib nixpkgs.lib;
    in
    flake-parts.lib.mkFlake {
      inherit inputs;
      specialArgs = { inherit lib; };
    } {
      systems = [
        "x86_64-linux"
      ];

      imports = with flamework.flakeModules; [
        profiles
        modules
        packages
      ];

      flamework = {
        profiles = {
          profilesPath = ./profiles;
          presetsPath = ./profiles/__templates;
          constantsPath = ./constant;
          enableColmenaHive = true;
          extraSpecialArgs = {
            inherit (inputs.nix-secrets) variables secrets;
            zones = inputs.nix-secrets.zones { inherit dns lib; };
            std = inputs.pkgs.lib;
          };
        };
        packages.pkgsPath = ./pkgs;
        modules.path = ./modules;
      };

      flake = {
        nixosModules = with inputs.pkgs.nixosModules; {
          colmena = colmena;
          disko = disko;
          home = home-manager;
          impermanence = impermanence;
          lanzaboote = lanzaboote;
          niri = niri;
          quadlet = quadlet;
          sops = sops;
          umbriel = umbriel;

          nur = { ... }: {
            imports = [
              default
              inputs.modules.nixosModules.all
            ];
          };
        };

        inherit (inputs.pkgs) homeModules;
      };

      perSystem = { config, pkgs, system, ... }: {
        _module.args.pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
          overlays = [
            inputs.pkgs.overlays.default
            self.overlays.pkgs
          ];
        };

        formatter = pkgs.nixpkgs-fmt;

        devShells.default = with pkgs; mkShell {
          nativeBuildInputs = [
            colmena
            flameworkPackages.deploykit
            nixos-anywhere
          ];
        };
      };
    };

  nixConfig = {
    extra-substituters = [
      # "https://cache.garnix.io"
      "https://a1ca7raz-nur.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
      "a1ca7raz-nur.cachix.org-1:twTlSh62806B8lfG0QQzge4l5srn9Z8/xxyAFauOZnQ="
    ];
  };
}
