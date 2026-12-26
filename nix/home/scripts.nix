# Small helper scripts, available as commands.
{ lib, pkgs, ... }:

let
  detectNodePackageManager = pkgs.writeShellScriptBin "detect-node-package-manager" ''
    # Detect package manager for the git repository
    # Supports: npm, pnpm, bun
    # Works from any directory within the git repository

    detect_package_manager() {
      local dir

      # Check current directory first, then git root, then fallback to argument
      if [[ -f "./package.json" ]]; then
        dir="."
      elif dir=$(git rev-parse --show-toplevel 2>/dev/null); then
        : # Successfully found git root
      else
        dir="''${1:-.}"
      fi

      # Check if package.json exists
      if [[ ! -f "$dir/package.json" ]]; then
        echo "No package.json found in $dir" >&2
        return 1
      fi

      # Method 1: Check packageManager field in package.json
      if command -v jq &> /dev/null; then
        local pm_field
        local git_root
        pm_field=$(jq -r '.packageManager // empty' "$dir/package.json" 2>/dev/null)

        # If not found in current dir, try git root's package.json
        if [[ -z "$pm_field" ]] && git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
          if [[ "$git_root" != "$dir" && -f "$git_root/package.json" ]]; then
            pm_field=$(jq -r '.packageManager // empty' "$git_root/package.json" 2>/dev/null)
          fi
        fi

        if [[ -n "$pm_field" ]]; then
          # Extract package manager name (e.g., "pnpm@10.0.0" -> "pnpm")
          if [[ "$pm_field" =~ ^pnpm ]]; then
            echo "pnpm"
            return 0
          elif [[ "$pm_field" =~ ^npm ]]; then
            echo "npm"
            return 0
          elif [[ "$pm_field" =~ ^bun ]]; then
            echo "bun"
            return 0
          fi
        fi
      fi

      # Method 2: Check for lockfiles
      if [[ -f "$dir/pnpm-lock.yaml" ]]; then
        echo "pnpm"
        return 0
      elif [[ -f "$dir/bun.lock" ]]; then
        echo "bun"
        return 0
      elif [[ -f "$dir/package-lock.json" ]]; then
        echo "npm"
        return 0
      fi

      # No package manager detected
      echo "Unable to detect package manager" >&2
      return 1
    }

    # Run detection
    detect_package_manager "$@"
  '';
in
{
  home.packages = [
    detectNodePackageManager

    # Resolve a lockfile conflict during a rebase (npm, pnpm and bun)
    (pkgs.writeShellScriptBin "bunlock" ''
      set -xe

      # Find git repository root
      if ! git_root=$(git rev-parse --show-toplevel 2>/dev/null); then
          echo "Not in a git repository" >&2
          exit 1
      fi

      cd "$git_root"

      # Check if we're in a rebase
      git rebase --show-current-patch > /dev/null

      # Check if package.json exists
      if [[ ! -f "package.json" ]]; then
          echo "No package.json found in $git_root" >&2
          exit 1
      fi

      # Detect package manager
      if ! pm=$(${lib.getExe detectNodePackageManager}); then
          echo "Failed to detect package manager" >&2
          exit 1
      fi

      echo "Detected package manager: $pm"

      # Determine lockfile name and install command based on package manager
      case "$pm" in
          bun)
              # Try bun.lockb first (binary format), fall back to bun.lock (text format)
              if [[ -f "bun.lockb" ]]; then
                  lockfile="bun.lockb"
              elif [[ -f "bun.lock" ]]; then
                  lockfile="bun.lock"
              else
                  echo "No bun lockfile found in $git_root" >&2
                  exit 1
              fi
              install_cmd="bun install"
              ;;
          pnpm)
              lockfile="pnpm-lock.yaml"
              install_cmd="pnpm install"
              ;;
          npm)
              lockfile="package-lock.json"
              install_cmd="npm install"
              ;;
          *)
              echo "Unsupported package manager: $pm" >&2
              exit 1
              ;;
      esac

      # Check if lockfile exists
      if [[ ! -f "$lockfile" ]]; then
          echo "No $lockfile found in $git_root" >&2
          exit 1
      fi

      # Resolve conflict by taking theirs
      git checkout --theirs "$lockfile"

      # Reinstall to regenerate lockfile with current package.json
      $install_cmd

      # Add resolved lockfile
      git add "$lockfile"

      echo "Resolved $lockfile conflict successfully"
    '')
  ];
}
