# syntax=docker/dockerfile:1
#
# The image the tutorials run in on Binder: reactor built against a CPU-only torch,
# JupyterLab, and the tutorials. CI publishes it from main (see the README); to run it
# locally: `docker build -t reactor-tutorials . && docker run --rm -p 8888:8888 reactor-tutorials`.

# Debian trixie, here and below: the arm64 wheels of z3-solver need glibc 2.38 (bookworm
# has 2.36, and building z3 from its sources takes long and much memory).
FROM rust:1-trixie AS build

COPY --from=ghcr.io/astral-sh/uv:0.13.12 /uv /usr/local/bin/uv

# Python and the venv live at the paths they keep in the final image: the reactor
# extension finds libtorch (and Python's libdir) by the absolute paths it was built
# against. The build profile is the one the site executes the notebooks with.
ENV UV_PYTHON_INSTALL_DIR=/opt/python \
    UV_PYTHON_PREFERENCE=only-managed \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    CARGO_TARGET_DIR=/tmp/target \
    MATURIN_PEP517_ARGS="--profile dev --strip"

WORKDIR /src
COPY pyproject.toml uv.lock .python-version ./
COPY reactor reactor
RUN --mount=type=cache,target=/root/.cache/uv \
    --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/tmp/target \
    uv sync --locked --no-default-groups --group binder

FROM debian:trixie-slim

# The user Binder expects: uid 1000, owning the home the tutorials are in.
ARG NB_USER=jovyan
ARG NB_UID=1000
ENV USER=${NB_USER} \
    NB_UID=${NB_UID} \
    HOME=/home/${NB_USER} \
    VIRTUAL_ENV=/opt/venv \
    PATH=/opt/venv/bin:${PATH} \
    REACTOR_NO_BROWSER=1
RUN useradd --create-home --uid ${NB_UID} ${NB_USER}

COPY --from=build /opt/python /opt/python
COPY --from=build /opt/venv /opt/venv
# (.dockerignore leaves out the parked tutorials)
COPY docs/tutorials ${HOME}/tutorials
RUN chown -R ${NB_UID} ${HOME}

USER ${NB_USER}
WORKDIR ${HOME}
EXPOSE 8888
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser"]
