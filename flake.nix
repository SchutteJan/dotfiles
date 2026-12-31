{
  description = "Jan's NixOS and home-manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    # Keep on the same release as nixpkgs.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # The `release` branch is the one with prebuilt kernels in the binary cache.
    # Do not make its nixpkgs follow ours: that would cause cache misses.
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    # The latest release. Its nixpkgs is not overridden either, for the same reason.
    sonora.url = "github:sonorahq/sonora/stable";
  };

  outputs =
    { nixpkgs, home-manager, ... }@inputs:
    let
      mkHost =
        hostConfig:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            hostConfig
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit inputs; };
                users.jan = import ./home;
              };
            }
          ];
        };
    in
    {
      # Format all files with `nix fmt`.
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;

      nixosConfigurations = {
        nixos = mkHost ./hosts/nixos/configuration.nix;
        nixos-vm = mkHost ./hosts/nixos-vm/configuration.nix;
      };
    };
}
