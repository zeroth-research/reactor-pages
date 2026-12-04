# Building Reactor

Reactor is built from its sources, in a clone of
[its repository](https://github.com/zeroth-research/reactive-modules). You need the standard
Rust development environment and Cargo; for the Python interface, also Python 3.12 or 3.13.

The easiest way to build is with [`just`](https://just.systems/man/en/) (install it with
`brew install just` or `cargo install just`, or
[any other way](https://github.com/casey/just?tab=readme-ov-file#installation)), although the
project can be built manually too (see [below](#without-just-and-uv)).

## Rust crates only

```sh
just build
```

or `cargo build`, which builds the project with its default features.

## With the Python interface

The [justfile](https://github.com/zeroth-research/reactive-modules/blob/main/justfile) uses the
[`uv`](https://github.com/astral-sh/uv) package manager. The following command builds the
project including the Python interface, sets up the virtual environment and installs all
required Python packages:

```sh
just py-rebuild
```

Any later build of the `python` crate can be done with

```sh
just py-build
```

## Without `just` and `uv`

1. Get a supported Python version, e.g., with `pyenv`:

   ```sh
   pyenv install 3.13
   pyenv shell 3.13
   ```

2. Set up a virtual environment and install `maturin`:

   ```sh
   python3 -m venv .venv
   source .venv/bin/activate
   pip install maturin==1.9
   ```

3. Build the `python` crate, picking the features you want:

   ```sh
   cd python
   maturin develop
   ```

For more details, see the
[README of the `python` crate](https://github.com/zeroth-research/reactive-modules/blob/main/python/README.md).

## Running the tutorials

Each [tutorial](../tutorials/index.md) can be launched in the browser on Binder, with
Reactor installed. To run them locally, clone the
[reactor-pages repository](https://github.com/zeroth-research/reactor-pages), which pins the
version of Reactor they run against:

```sh
git clone --recurse-submodules https://github.com/zeroth-research/reactor-pages.git
cd reactor-pages
just nb-run
```

This builds Reactor into the repository's own environment and opens the notebooks in Jupyter.
