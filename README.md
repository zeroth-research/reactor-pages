# reactor-pages

The site of [Reactor](https://github.com/zeroth-research/reactor): hand-written
documentation, tutorials as Jupyter notebooks executed when the site is built, and the API
docs of the Rust crates. It is published to GitHub Pages from `main`.

## Layout

```
docs/                  Sphinx sources (Markdown, via MyST)
  conf.py
  index.md
  guide/               hand-written documentation
  tutorials/           notebooks and their data files; tutorials/parked/ is left out of the site
  api/index.md         links into the rustdoc output, published under api/rust/
reactor/               git submodule: the reactor commit the site is built against
pyproject.toml, uv.lock  the environment: Sphinx, MyST-NB, and reactor built from the submodule
justfile               every build step, locally and in CI
Dockerfile             the image the tutorials run in on Binder
```

The site is built with [Sphinx](https://www.sphinx-doc.org/),
[MyST-NB](https://myst-nb.readthedocs.io/) (which executes the notebooks) and the
[PyData theme](https://pydata-sphinx-theme.readthedocs.io/); the Rust API docs are rustdoc's
own output, copied in as they are.

## Building locally

You need the Rust toolchain, [`uv`](https://github.com/astral-sh/uv) and
[`just`](https://just.systems/man/en/). Clone with the submodule
(`git clone --recurse-submodules`, or `git submodule update --init` afterwards), then:

```sh
just docs      # build the site into build/html
just serve     # preview it at a local URL while editing
just nb-run    # open the notebooks in Jupyter
```

Locally, a notebook re-executes only when its code changes. To execute all of them, as CI
does, run `NB_EXECUTION_MODE=force just docs`.

### Against another reactor checkout

To write a tutorial for changes of reactor that are not pinned yet, point the build to
another checkout, e.g. your working copy next to this repository:

```sh
just REACTOR=../reactor docs
just REACTOR=../reactor nb-run
```

The footer of the site names the reactor commit it was built against, and says when that
checkout had local changes.

## Notebooks

Committed notebooks may keep small text outputs, but no bulky generated ones: `just nb-strip`
checks this (CI runs it), and `just nb-strip-fix` strips them. The site never shows committed
outputs: CI executes every notebook afresh.

## Updating reactor

The submodule is pinned to a commit of reactor's `main`. Dependabot opens a pull request
when `main` moves; its build executes every tutorial against the new commit, so a change of
reactor that breaks a tutorial shows up there, before the site moves along. To move it by
hand:

```sh
git submodule update --remote reactor
uv lock        # if reactor's Python dependencies changed
```

## Binder

Each tutorial page has a *Launch on Binder* button (under its title, and at the top of its
right sidebar), which opens the notebook in JupyterLab on [mybinder.org](https://mybinder.org).
For each commit of `main`, CI builds the [`Dockerfile`](Dockerfile) (reactor built against
a CPU-only torch, JupyterLab, and the tutorials), publishes it as
`ghcr.io/zeroth-research/reactor-pages:<commit>` (and `:latest`), and force-pushes the
`binder` branch: a single Dockerfile `FROM` that image. The buttons launch that branch, so
Binder only pulls a ready image and serves exactly the tutorials, and the reactor, that the
site shows. The image runs locally too:

```sh
docker run --rm -p 8888:8888 ghcr.io/zeroth-research/reactor-pages
```

The `binder` branch is generated: do not commit to it.

## CI and deployment

[`.github/workflows/pages.yml`](.github/workflows/pages.yml) builds the site on every pull
request and push, and deploys it, with its Binder image, from `main`. Two settings are
needed once:

- in the repository settings, under *Pages*, the source must be *GitHub Actions*;
- after the first publish, the `reactor-pages` package on ghcr.io must be made public (in
  the package's settings), for Binder to pull the image.

On Linux, torch comes from PyTorch's CPU-only index: the site is built on CPU, and the CUDA
wheels would add several GB to each run.
