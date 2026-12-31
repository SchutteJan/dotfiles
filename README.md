# dotfiles

NixOS configuration, includes also packages installed and their respective configurations.

The whole configuration is a `flake`, meaning the whole system is defined through this 
top-level module and `flake.lock` lock dependencies.

When you need a specific build toolchain, do not add these to the system but per project 
using a nix-shell. See https://nixos.wiki/wiki/Development_environment_with_nix-shell

(Use in combination with direnv)


```
flake.nix          inputs, and the machine definitions
hosts/             system config for specific machines, and shared config in common/
home/              home-manager: shell, editors, git, user packages
pkgs/              custom packages, not in nixpkgs
```

## Making changes

Make sure files are staged in git, otherwise they are ignored when applying.

Apply with nix-helper:

```sh
nh os switch
```

Other commands:

```sh
nh os switch --update      # update flake.lock (all inputs) and apply
nh os test                 # apply until reboot, without making it the default
nh search <name>           # find a package
nix fmt                    # format all .nix files
```

Without nh: `sudo nixos-rebuild switch --flake ~/dotfiles#<host>` (`nixos` or `nixos-vm`).

Custom fonts go in `~/.local/share/fonts`
