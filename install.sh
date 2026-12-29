#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
USERNAME="bikkyue"
CHANNELS_DIR="$HOME/.nix-defexpr/channels"

install_nix() {
    if command -v nix &> /dev/null; then
        echo "[skip] Nix is already installed."
        return
    fi

    case "$(uname -s)" in
        Darwin)
            echo "[install] Installing Nix in daemon mode..."
            curl -L https://nixos.org/nix/install | sh -s -- --daemon
            # shellcheck source=/dev/null
            . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
            ;;
        *)
            echo "[install] Installing Nix in single-user mode..."
            curl -L https://nixos.org/nix/install | sh -s -- --no-daemon
            # shellcheck source=/dev/null
            . "$HOME/.nix-profile/etc/profile.d/nix.sh"
            ;;
    esac
}

setup_channels() {
    # NixOS では <nixpkgs> にシステム（nixos-config）の nixpkgs を使う
    if [ ! -e /etc/NIXOS ]; then
        echo "[setup] Adding nixpkgs channel..."
        nix-channel --add https://nixos.org/channels/nixpkgs-unstable nixpkgs
    fi

    echo "[setup] Adding home-manager channel..."
    nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
    nix-channel --update
}

apply_home_manager() {
    if [ "$(whoami)" != "$USERNAME" ]; then
        echo "[error] Home Manager is configured for ${USERNAME}." >&2
        exit 1
    fi

    case "$(uname -s)" in
        Darwin|Linux) ;;
        *)
            echo "[error] Unsupported operating system: $(uname -s)" >&2
            exit 1
            ;;
    esac

    local config="${DOTFILES_DIR}/home.nix"
    if [ -e /etc/NIXOS ]; then
        config="${DOTFILES_DIR}/hosts/$(hostname)/home.nix"
    fi

    # 初回は home-manager コマンドがないため、チャンネルからビルドして使う
    local hm
    hm="$(nix-build --no-out-link "${CHANNELS_DIR}/home-manager" -A home-manager)"

    echo "[install] Applying Home Manager configuration ${config}..."
    "${hm}/bin/home-manager" switch -f "${config}" -b backup
}

main() {
    echo "=== Dotfiles Setup ==="

    if [ ! -e /etc/NIXOS ]; then
        install_nix
    fi
    setup_channels
    apply_home_manager

    echo "=== Setup Complete ==="

    if command -v zsh &> /dev/null; then
        exec zsh
    fi
}

main "$@"
