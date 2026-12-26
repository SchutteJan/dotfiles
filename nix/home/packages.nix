# NixOS counterpart of system-packages/packages.json. Applications with their own
# module (fish, ghostty, vim, ...) are installed by that module instead.
{ lib, pkgs, ... }:

{
  home.packages = with pkgs; [
    # Desktop applications
    (callPackage ../pkgs/adwaita-launcher.nix { })
    addwater
    audacity
    blender
    chromium
    discord
    foliate
    gimp
    gnome-tweaks
    godot
    icon-library
    inkscape
    logseq
    openscad
    prusa-slicer
    scrcpy
    signal-desktop
    slack
    spotify
    telegram-desktop
    tigervnc
    wordbook
    zathura

    # Command line
    csvlens
    curl
    cyme
    dnsutils
    fastfetch
    fd
    ffmpeg
    gnuplot
    graphviz
    hyperfine
    jq
    libsecret # secret-tool
    lsd
    lshw
    nix-index
    nmap
    numbat
    pandoc
    screen
    sqlite
    stow
    tree
    typst
    wl-clipboard
    yq
    zip

    # Source Control
    delta
    gh
    git
    git-absorb
    git-lfs
    git-secrets
    jujutsu
    lefthook
    pre-commit
    tig

    # Dev
    claude-code
    dive
    docker-compose
    gdb
    just
    nodejs
    perf
    pgcli
    pi-coding-agent
    postgresql
    python3
    ruff
    uv
    zig

    # C toolchain
    (lib.hiPrio gcc)
    clang
    autoconf
    automake
    binutils
    bison
    flex
    gnumake
    patch
    pkg-config

    # Go
    go
    go-tools # staticcheck
    golangci-lint
    gopls
    govulncheck

    # Rust
    cargo
    clippy
    rustc
    rustfmt

    # ESP32
    (callPackage ../pkgs/esp-config.nix { })
    esp-generate
    espflash
    espup
  ];
}
