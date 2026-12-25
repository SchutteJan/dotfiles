#!/usr/bin/env bash
# Install everything listed in packages.json on a fresh Manjaro/Arch system.
# Run as your normal user (sudo is used where needed). Safe to re-run.
#
# Usage: ./install-packages.sh [path/to/packages.json]

set -euo pipefail

PACKAGES_FILE="${1:-$(dirname "$(readlink -f "$0")")/packages.json}"
FAILED=()

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

# Print the entries of one section, one per line (nothing if it is missing).
packages() { jq -r --arg key "$1" '.[$key] // [] | .[]' "$PACKAGES_FILE"; }

# Run a command; on failure, record it and carry on.
try() {
    "$@" || FAILED+=("$*")
}

[[ $EUID -ne 0 ]] || die "do not run as root (makepkg and yay refuse to)"
command -v pacman >/dev/null || die "pacman not found; this needs Manjaro or Arch"
command -v sudo >/dev/null || die "sudo not found"
[[ -f $PACKAGES_FILE ]] || die "$PACKAGES_FILE not found"

# --- Prerequisites -----------------------------------------------------------
# The tools this script itself needs, whether or not packages.json lists them.
log "Updating system and installing prerequisites"
sudo pacman -Syu --needed --noconfirm \
    base-devel git jq flatpak pnpm rust go uv nodejs npm zip curl

jq empty "$PACKAGES_FILE" || die "$PACKAGES_FILE is not valid JSON"

# --- pacman ------------------------------------------------------------------
log "Installing pacman packages"
# yay is handled below: Manjaro ships it in its repos, plain Arch does not.
mapfile -t pkgs < <(packages pacman | grep -vx yay || true)
if ((${#pkgs[@]})); then
    # One transaction is fast; if it fails, retry one by one to isolate the culprit.
    if ! sudo pacman -S --needed --noconfirm "${pkgs[@]}"; then
        for pkg in "${pkgs[@]}"; do
            try sudo pacman -S --needed --noconfirm "$pkg"
        done
    fi
fi

# --- AUR ---------------------------------------------------------------------
if ! command -v yay >/dev/null; then
    log "Installing yay"
    if pacman -Si yay >/dev/null 2>&1; then
        sudo pacman -S --needed --noconfirm yay
    else
        build_dir=$(mktemp -d)
        git clone https://aur.archlinux.org/yay-bin.git "$build_dir"
        (cd "$build_dir" && makepkg -si --noconfirm)
        rm -rf "$build_dir"
    fi
fi

log "Installing AUR packages"
# No --noconfirm, so you get the chance to review PKGBUILDs.
mapfile -t pkgs < <(packages yay)
for pkg in "${pkgs[@]}"; do
    try yay -S --needed "$pkg"
done

# --- flatpak -----------------------------------------------------------------
log "Installing flatpaks"
try sudo flatpak remote-add --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo
mapfile -t pkgs < <(packages flatpak)
for pkg in "${pkgs[@]}"; do
    try sudo flatpak install -y --noninteractive flathub "$pkg"
done

# --- pnpm --------------------------------------------------------------------
log "Installing global pnpm packages"
export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"
export PATH="$PNPM_HOME/bin:$PNPM_HOME:$PATH"
mkdir -p "$PNPM_HOME/bin"
mapfile -t pkgs < <(packages pnpm)
for pkg in "${pkgs[@]}"; do
    try pnpm add -g "$pkg"
done

# --- cargo -------------------------------------------------------------------
log "Installing cargo crates"
mapfile -t pkgs < <(packages cargo)
for pkg in "${pkgs[@]}"; do
    # An entry may carry options, e.g. "esp-config --features=tui".
    read -ra args <<<"$pkg"
    try cargo install --locked "${args[@]}"
done

# --- go ----------------------------------------------------------------------
log "Installing go tools"
mapfile -t pkgs < <(packages go)
for pkg in "${pkgs[@]}"; do
    try go install "$pkg@latest"
done

# --- uv ----------------------------------------------------------------------
log "Installing uv tools"
mapfile -t pkgs < <(packages uv)
for pkg in "${pkgs[@]}"; do
    try uv tool install "$pkg"
done

# --- GNOME Shell extensions --------------------------------------------------
# Add an extension to the enabled list. Unlike `gnome-extensions enable`, this
# also works before the running shell has noticed a freshly installed one.
enable_extension() {
    local current updated
    current=$(gsettings get org.gnome.shell enabled-extensions) || return
    [[ $current == *"'$1'"* ]] && return
    if [[ $current == *"[]" ]]; then
        updated="['$1']"
    else
        updated="${current%]}, '$1']"
    fi
    gsettings set org.gnome.shell enabled-extensions "$updated"
}

# Clone (into ~/apps), build and install an extension from source.
build_extension() {
    local repo=$1 branch=$2 dir
    dir="$HOME/apps/$(basename "$repo" .git)"
    # An existing checkout is built as it is, so local work is left alone.
    if [[ ! -d $dir ]]; then
        git clone --branch "$branch" "$repo" "$dir" || return
    fi
    make -C "$dir" local-install
}

# Download an extension from extensions.gnome.org and install it.
download_extension() {
    local uuid=$1 url tmp status=0
    url=$(curl -fsS "https://extensions.gnome.org/extension-info/?uuid=$uuid&shell_version=$SHELL_VERSION" |
        jq -er .download_url) || return
    tmp=$(mktemp --suffix=.zip) || return
    curl -fsSL -o "$tmp" "https://extensions.gnome.org$url" &&
        gnome-extensions install --force "$tmp" || status=$?
    rm -f "$tmp"
    return "$status"
}

# Build from source if a repo is given, use the pacman-provided copy if there
# is one, and otherwise download it.
install_extension() {
    local uuid=$1 enabled=$2 repo=$3 branch=$4
    if [[ $repo != - ]]; then
        build_extension "$repo" "$branch" || return
    elif [[ ! -d /usr/share/gnome-shell/extensions/$uuid ]]; then
        download_extension "$uuid" || return
    fi
    if [[ $enabled == true ]]; then
        enable_extension "$uuid"
    fi
}

if command -v gnome-shell >/dev/null; then
    log "Installing GNOME Shell extensions"
    SHELL_VERSION=$(gnome-shell --version | grep -oE '[0-9]+' | head -n1)
    try gsettings set org.gnome.shell disable-user-extensions false
    mapfile -t exts < <(jq -r '."gnome-extensions" // [] | .[]
        | "\(.uuid) \(.enabled != false) \(.repo // "-") \(.branch // "-")"' "$PACKAGES_FILE")
    for ext in "${exts[@]}"; do
        read -r uuid enabled repo branch <<<"$ext"
        try install_extension "$uuid" "$enabled" "$repo" "$branch"
    done
else
    log "GNOME Shell not found, skipping extensions"
fi

# --- Install scripts ---------------------------------------------------------
log "Running install scripts"
export PATH="$HOME/.local/bin:$PATH"
run_install_script() { curl -fsSL "$1" | bash; }
mapfile -t scripts < <(jq -r '.scripts // [] | .[] | "\(.command) \(.url)"' "$PACKAGES_FILE")
for script in "${scripts[@]}"; do
    read -r cmd url <<<"$script"
    # Skip what is already there, so re-running the whole script stays cheap.
    command -v "$cmd" >/dev/null || try run_install_script "$url"
done

# --- Summary -----------------------------------------------------------------
if ((${#FAILED[@]})); then
    log "${#FAILED[@]} command(s) failed"
    printf '  %s\n' "${FAILED[@]}"
    exit 1
fi

log "All packages installed"
echo "Make sure these are on your PATH:"
echo "  $PNPM_HOME/bin  ~/.cargo/bin  ~/go/bin  ~/.local/bin"
echo "Log out and back in to load new GNOME Shell extensions."
