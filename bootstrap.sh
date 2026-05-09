#!/usr/bin/env bash
# bootstrap.sh — One-shot Rust environment setup for a new Arch Linux machine.
# Run this once after a fresh install to get an identical environment.
#
# What it does:
#   1. Installs rustup (if not present) and sets up stable toolchain
#   2. Installs required rustup components (clippy, rustfmt, rust-analyzer)
#   3. Installs cargo tools (cargo-generate, cargo-edit, cargo-watch)
#   4. Installs your global ~/.cargo/config.toml from your dotfiles repo
#   5. Installs new_project.sh to ~/.local/bin
#   6. Installs mold linker for faster builds
#
# Usage:
#   chmod +x bootstrap.sh && ./bootstrap.sh
#
# Prerequisites: git must be installed (sudo pacman -S git)

set -euo pipefail

# ─── Config — set these to your repo ────────────────────────────────────────
DOTFILES_REPO="gh:smccaffery0/dotfiles"   # where cargo_config.toml lives
SCRIPTS_REPO="gh:smccaffery0/scripts"     # where new_project.sh lives
# If you keep both in one repo, set them to the same value and adjust paths below.
# ─────────────────────────────────────────────────────────────────────────────

echo "══════════════════════════════════════"
echo " Rust Environment Bootstrap"
echo "══════════════════════════════════════"

# ─── Step 1: rustup ──────────────────────────────────────────────────────────
if command -v rustup &>/dev/null; then
    echo "✓ rustup already installed — updating"
    rustup update stable
else
    echo "── Installing rustup ──"
    # The official install script from rustup.rs
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- \
        --default-toolchain stable \
        --no-modify-path \
        -y
    # Load rustup into current shell session
    source "$HOME/.cargo/env"
    echo "✓ rustup installed"
fi
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 2: rustup components ───────────────────────────────────────────────
echo "── Installing rustup components ──"
rustup component add clippy rustfmt rust-analyzer
echo "✓ clippy, rustfmt, rust-analyzer installed"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 3: cargo tools ─────────────────────────────────────────────────────
echo "── Installing cargo tools ──"

# cargo-generate: template-based project scaffolding (your new_project.sh uses this)
cargo install cargo-generate

# cargo-edit: adds `cargo add`, `cargo rm`, `cargo upgrade` commands
# Without this you edit Cargo.toml by hand to add dependencies.
cargo install cargo-edit

# cargo-watch: reruns commands when files change.
# Usage: cargo watch -x check    (re-runs check on every save)
# Pairs well with your Neovim workflow for a second terminal panel.
cargo install cargo-watch

echo "✓ cargo tools installed"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 4: mold linker (faster builds on Linux) ────────────────────────────
echo "── Installing mold linker ──"
if command -v mold &>/dev/null; then
    echo "✓ mold already installed"
else
    sudo pacman -S --noconfirm mold
    echo "✓ mold installed"
fi
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 5: ~/.cargo/config.toml from dotfiles ──────────────────────────────
echo "── Setting up ~/.cargo/config.toml ──"
# Adjust the path below to match where config.toml lives in your dotfiles repo.
# Example assumes dotfiles/cargo/config.toml
if [[ -f "$HOME/rust-dotfiles/cargo/config.toml" ]]; then
    cp "$HOME/rust-dotfiles/cargo/config.toml" "$HOME/.cargo/config.toml"
    echo "✓ ~/.cargo/config.toml installed from dotfiles"
else
    echo "⚠ dotfiles not found at ~/dotfiles — skipping cargo config."
    echo "  Clone your dotfiles repo first, or copy config.toml manually."
fi
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 6: new_project.sh to PATH ──────────────────────────────────────────
echo "── Installing new_project script ──"
mkdir -p "$HOME/.local/bin"
if [[ -f "$HOME/dotfiles/scripts/new_project.sh" ]]; then
    cp "$HOME/dotfiles/scripts/new_project.sh" "$HOME/.local/bin/new_project"
    chmod +x "$HOME/.local/bin/new_project"
    echo "✓ new_project installed to ~/.local/bin"
else
    echo "⚠ new_project.sh not found in dotfiles — skipping."
fi
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 7: ensure ~/.local/bin is on PATH ──────────────────────────────────
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo ""
    echo "⚠ ~/.local/bin is not in your PATH."
    echo "  Add this to your shell config (~/.bashrc or ~/.zshrc or ~/.config/fish/config.fish):"
    echo ""
    echo '  export PATH="$HOME/.local/bin:$PATH"'
fi
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "══════════════════════════════════════"
echo " Bootstrap complete."
echo " Open a new terminal to reload PATH."
echo "══════════════════════════════════════"
