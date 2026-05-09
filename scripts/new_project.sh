#!/usr/bin/env bash
# new_project.sh — Rust project scaffolding via cargo-generate.
# Usage:
#   ./new_project.sh <project-name>          # binary project (default)
#   ./new_project.sh <project-name> --lib    # library project
#
# What it does:
#   1. Creates a new Cargo project with the right structure
#   2. Injects your opinionated Cargo.toml (lints, metadata)
#   3. Creates a structured src/ layout
#   4. Adds a .gitignore, README.md skeleton, and rustfmt.toml
#   5. Initializes a git repo with an initial commit
#
# Install: put this script somewhere on your PATH, e.g. ~/.local/bin/new_project.sh
# Then: chmod +x ~/.local/bin/new_project.sh

set -euo pipefail  # Exit on error, undefined var, or pipe failure.

# ─── Config — edit these ──────────────────────────────────────────────────────
AUTHOR="Sam McCaffery"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Argument parsing ────────────────────────────────────────────────────────
if [[ $# -lt 1 ]]; then
    echo "Usage: new_project.sh <project-name> [--lib]"
    exit 1
fi

PROJECT_NAME="$1"
IS_LIB=false

if [[ "${2:-}" == "--lib" ]]; then
    IS_LIB=true
fi
# ─────────────────────────────────────────────────────────────────────────────

echo "── Creating Rust project: $PROJECT_NAME ──"

# ─── Step 1: cargo new ───────────────────────────────────────────────────────
if $IS_LIB; then
    cargo new --lib "$PROJECT_NAME"
else
    cargo new "$PROJECT_NAME"
fi

cd "$PROJECT_NAME"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 2: Write Cargo.toml with lint config ───────────────────────────────
cat > Cargo.toml << TOML
[package]
name        = "${PROJECT_NAME}"
version     = "0.1.0"
edition     = "2021"
authors     = ["${AUTHOR}"]
description = ""

[dependencies]

[dev-dependencies]

[lints.rust]
unsafe_code     = "forbid"
missing_docs    = "warn"
unused_must_use = "warn"

[lints.clippy]
pedantic    = { level = "warn", priority = -1 }
cargo       = { level = "warn", priority = -1 }
unwrap_used = "warn"
expect_used = "warn"
todo        = "warn"
TOML
echo "  ✓ Cargo.toml written"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 3: Structured src/ layout ─────────────────────────────────────────
if $IS_LIB; then
    # Library: lib.rs + a module placeholder
    cat > src/lib.rs << 'RUST'
//! # <crate-name>
//!
//! A brief description of what this library does.

// Remove this once you have real public items:
#![allow(clippy::missing_docs_in_private_items)]
RUST
else
    # Binary: main.rs with an explicit error-handling entry point
    cat > src/main.rs << 'RUST'
//! Entry point for <project-name>.

fn main() {
    if let Err(e) = run() {
        eprintln!("Error: {e}");
        std::process::exit(1);
    }
}

fn run() -> Result<(), Box<dyn std::error::Error>> {
    // Your logic goes here.
    println!("Hello from {project}!", project = env!("CARGO_PKG_NAME"));
    Ok(())
}
RUST
fi
echo "  ✓ src/ layout written"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 4: rustfmt.toml ────────────────────────────────────────────────────
# These are stable rustfmt options. Some options (e.g. imports_granularity)
# require nightly rustfmt — they're commented out below.
cat > rustfmt.toml << 'TOML'
edition           = "2021"
max_width         = 100      # Default is 80; 100 is common for modern screens.
use_small_heuristics = "Default"

# Nightly-only options (uncomment if you switch to nightly rustfmt):
# imports_granularity = "Crate"   # Groups imports cleanly.
# group_imports       = "StdExternalCrate"  # std → external → crate ordering.
TOML
echo "  ✓ rustfmt.toml written"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 5: .gitignore ──────────────────────────────────────────────────────
cat > .gitignore << 'IGNORE'
/target
Cargo.lock        # Remove this line if this is a binary crate (binaries should commit lockfile)
.env
*.swp
IGNORE
echo "  ✓ .gitignore written"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 6: README.md skeleton ──────────────────────────────────────────────
cat > README.md << MD
# ${PROJECT_NAME}

> Brief description here.

## Usage

\`\`\`bash
cargo run
\`\`\`

## Development

\`\`\`bash
cargo c    # fast type-check
cargo cl   # clippy (full lint pass)
cargo f    # format in place
cargo t    # run tests
\`\`\`
MD
echo "  ✓ README.md written"
# ─────────────────────────────────────────────────────────────────────────────

# ─── Step 7: Git init and initial commit ─────────────────────────────────────
git init -q
git add .
git commit -q -m "chore: initial scaffold"
echo "  ✓ git repo initialised with initial commit"
# ─────────────────────────────────────────────────────────────────────────────

echo ""
echo "── Done! Project ready at ./${PROJECT_NAME} ──"
echo ""
echo "Quick commands:"
echo "  cargo c     → type-check only (fast)"
echo "  cargo cl    → clippy full lint pass"
echo "  cargo f     → format"
echo "  cargo t     → tests"
echo "  cargo lint  → fmt --check (CI-style check)"
