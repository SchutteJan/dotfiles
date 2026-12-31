# System-level configuration shared by all hosts: kernel, services, and programs
# that need more than a package. Everything that only concerns the user is in
# ../../home.
{ pkgs, inputs, ... }:

let
  gnomeExtensions = with pkgs.gnomeExtensions; [
    wallpaper-slideshow # azwallpaper@azwallpaper.gitlab.com
    blur-my-shell
    color-picker
    emoji-copy
    just-perfection
    (pkgs.callPackage ../../pkgs/shatter-shell.nix { })
  ];
in
{
  # --- Nix -------------------------------------------------------------------
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Third-party binary caches: CachyOS kernels and Sonora.
    substituters = [
      "https://cache.lantian.pub/lantian"
      "https://sonora.cachix.org"
    ];
    trusted-public-keys = [
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
    ];

    # Hard-link identical files in the store.
    auto-optimise-store = true;
  };

  # Rebuild with `nh os switch` (shows a diff of changed packages first).
  # Old generations are cleaned up weekly, keeping the last 10 and those from
  # the last two weeks.
  programs.nh = {
    enable = true;
    flake = "/home/jan/dotfiles";
    clean = {
      enable = true;
      extraArgs = "--keep 10 --keep-since 14d";
    };
  };

  # --- Kernel ----------------------------------------------------------------
  # The version is pinned in flake.lock: nix flake update nix-cachyos-kernel
  nixpkgs.overlays = [ inputs.nix-cachyos-kernel.overlays.pinned ];
  boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;

  # --- Programs and services -------------------------------------------------
  services.tailscale.enable = true;

  # Includes the buildx and compose plugins. Started on first use of the socket.
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

  programs.steam.enable = true;

  # Needed here for the login shell; configured in home/fish.nix.
  programs.fish.enable = true;
  users.users.jan.shell = pkgs.fish;

  # --- GNOME extensions ------------------------------------------------------
  environment.systemPackages = [ pkgs.gnome-shell-extensions ] ++ gnomeExtensions;

  # Enable the extensions by default. Once enabled-extensions is changed in a
  # user's own dconf (e.g. with the Extensions app), that value wins.
  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = map (e: e.extensionUuid) gnomeExtensions;
      };

      # Shatter Shell works better with workspaces spanning all displays.
      settings."org/gnome/mutter".workspaces-only-on-primary = false;
    }
  ];
}
