#!/usr/bin/env bash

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
    dir="${1:-.}"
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
