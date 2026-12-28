{
  imports = [
    ./packages.nix
    ./fish.nix
    ./ghostty.nix
    ./git.nix
    ./scripts.nix
    ./sonora.nix
    ./starship.nix
    ./vim.nix
    ./zed.nix
  ];

  home = {
    username = "jan";
    homeDirectory = "/home/jan";

    # The release this configuration was first used with. Do not change it when
    # upgrading.
    stateVersion = "26.11";
  };
}
