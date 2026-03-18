{
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs-lib.follows = "flake-parts/nixpkgs-lib";

    fmod-planet       = { flake = false; url = ./flake-modules/planet.nix;      };
    fmod-lagrange-l1  = { flake = false; url = ./flake-modules/lagrange/l1.nix; };
    fmod-lagrange-l2  = { flake = false; url = ./flake-modules/lagrange/l2.nix; };
    fmod-lagrange-l3  = { flake = false; url = ./flake-modules/lagrange/l3.nix; };
    fmod-lagrange-l4  = { flake = false; url = ./flake-modules/lagrange/l4.nix; };
    fmod-lagrange-l5  = { flake = false; url = ./flake-modules/lagrange/l5.nix; };
    fmod-station      = { flake = false; url = ./flake-modules/station.nix;     };
    fmod-satellite    = { flake = false; url = ./flake-modules/satellite.nix;   };
    fmod-vessel       = { flake = false; url = ./flake-modules/vessel.nix;      };
  };

  outputs = { nixpkgs-lib, flake-parts, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [];

      imports = [ flake-parts.flakeModules.flakeModules ];

      flake.flakeModules =
        let inherit (nixpkgs-lib) lib; in
        lib.mapAttrs'
          (name: value: {
            name = lib.removePrefix "fmod-" name;
            value = import value.outPath;
          })
          { inherit (inputs)
              fmod-planet
              fmod-lagrange-l1
              fmod-lagrange-l2
              fmod-lagrange-l3
              fmod-lagrange-l4
              fmod-lagrange-l5
              fmod-station
              fmod-satellite
              fmod-vessel
              ;
          };
    };
}
