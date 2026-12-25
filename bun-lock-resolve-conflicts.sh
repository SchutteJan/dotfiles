#!/bin/bash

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
script_dir="$(dirname "${BASH_SOURCE[0]}")"
if ! pm=$("$script_dir/detect-node-package-manager.sh"); then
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
