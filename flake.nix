{
  description = "penance's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixcord.url = "github:4evy/nixcord";

    # The cachix branch points at the latest commit with prebuilt binaries
    # (cache set in common.nix). Don't make its nixpkgs follow ours: that
    # changes the store path, so it'd be compiled locally.
    luciole.url = "github:noctalia-dev/luciole/cachix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      mkHost =
        { hostname, username }:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs hostname username; };
          modules = [ ./hosts/${hostname}/configuration.nix ];
        };
    in
    {
      nixosConfigurations = {
        siracusa = mkHost {
          hostname = "siracusa";
          username = "penance";
        };
      };

      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt;
    };
}
