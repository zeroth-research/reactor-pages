# `docs` builds the whole site into build/html, `serve` previews it while you edit;
# `nb-` recipes are for the tutorial notebooks, and a `-fix` suffix marks the recipes
# that modify files in the repository.

# Default recipe (runs when `just` is invoked with no args)
default:
    @just --list

# -------------------------------------------------
# Variables
# -------------------------------------------------

# The reactor checkout the site is built against: the pinned submodule by default.
# Point it to another checkout to try changes of reactor that are not pinned yet,
# e.g. `just REACTOR=../reactor docs` (relative to this directory).
REACTOR := "reactor"

# Every build of reactor for this site goes here, from whichever checkout: it links the
# torch of this project's venv, so it must not share a target dir with reactor's own builds.
export CARGO_TARGET_DIR := justfile_directory() / "target"
# Debug builds, as reactor's own `py-build`: they compile faster, and the notebooks are small.
export MATURIN_PEP517_ARGS := "--profile dev"
# Keeps `reactor.visual.show` from opening browser pages while the notebooks execute.
export REACTOR_NO_BROWSER := "1"
# Read by docs/conf.py, for the footer that names the reactor commit.
export REACTOR_DIR := REACTOR

NBSTRIPOUT := "uvx nbstripout@0.9.1 --max-size 16k --drop-empty-cells"

# -------------------------------------------------
# Site
# -------------------------------------------------

# Build the site into build/html: the guide, the executed tutorials and the Rust API docs
docs: rustdoc
    uv run --no-sync sphinx-build -W --keep-going -b html docs build/html

# Preview the site at a local URL while editing it (notebooks re-execute when their code changes)
serve: rustdoc
    uv run --no-sync sphinx-autobuild docs build/html

# Install the environment and build reactor into it, from the REACTOR checkout
setup:
    #!/usr/bin/env bash
    set -euo pipefail
    if [ "{{ REACTOR }}" = "reactor" ]; then
        test -f reactor/python/pyproject.toml || git submodule update --init
        # uv does not notice changes to reactor's Rust sources: rebuild every time
        # (cargo's own caching keeps it quick)
        uv sync --reinstall-package reactor
    else
        # reactor's dependencies come from the lock, which follows the submodule
        uv sync --no-install-package reactor
        uv pip install --no-build-isolation --no-deps --reinstall "{{ REACTOR }}/python"
    fi

# The rustdoc output, staged as build/rustdoc/api/rust for docs/conf.py to copy into the site

# Build the API docs of the Rust crates (broken intra-doc links are errors)
rustdoc: setup
    cd "{{ REACTOR }}" && RUSTDOCFLAGS="-D warnings" uv run --no-sync --project "{{ justfile_directory() }}" \
        cargo doc --no-deps -p base -p dataflow -p reactive -p theory --features theory/torch
    rm -rf build/rustdoc && mkdir -p build/rustdoc/api
    cp -R "$CARGO_TARGET_DIR/doc" build/rustdoc/api/rust
    rm -f build/rustdoc/api/rust/.lock

# Remove the built site and the notebook execution cache (keeps the cargo target dir)
clean:
    rm -rf build

# -------------------------------------------------
# Notebooks (nb-)
# -------------------------------------------------

# Open the tutorial notebooks in Jupyter
nb-run: setup
    uv run --no-sync jupyter notebook docs/tutorials/

# Fail when a committed notebook carries outputs the stripper would remove (used by CI)
nb-strip:
    {{ NBSTRIPOUT }} --verify $(git ls-files '*.ipynb')

# Strip bulky generated notebook outputs in place; text outputs under 16k (verification results, module prints) survive
nb-strip-fix:
    {{ NBSTRIPOUT }} $(git ls-files '*.ipynb')
