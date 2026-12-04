"""Sphinx configuration of the Reactor site.

Built by `just docs` (see the justfile), which first builds the reactor checkout
the tutorials execute against and its Rust API docs.
"""
import os
import subprocess
from pathlib import Path

from docutils import nodes

ROOT = Path(__file__).resolve().parent.parent
# The reactor checkout the site is built against: the pinned submodule, unless the
# justfile is pointed to another one (`just REACTOR=../reactor docs`).
REACTOR = ROOT / os.environ.get("REACTOR_DIR", "reactor")
REACTOR_REPO = "https://github.com/zeroth-research/reactor"
# Launches the `binder` branch, which CI points to the image of main's tutorials.
BINDER_URL = "https://mybinder.org/v2/gh/zeroth-research/reactor-pages/binder"

project = "Reactor"
copyright = "2025 Zeroth Research"

extensions = ["myst_nb"]
exclude_patterns = [
    # need non-linear operations that no theory provides yet
    "tutorials/parked/**",
    "**/.ipynb_checkpoints",
]

# -- Markdown -----------------------------------------------------------------

myst_enable_extensions = ["dollarmath", "amsmath", "colon_fence", "deflist"]
myst_heading_anchors = 3

# -- Notebooks ----------------------------------------------------------------

# "cache" re-executes a notebook only when its code changes, which keeps local
# previews fast; CI sets "force", so that every build runs every notebook against
# the current reactor (the cache does not know reactor changed) and no output
# committed in a notebook ends up on the site.
nb_execution_mode = os.environ.get("NB_EXECUTION_MODE", "cache")
nb_execution_timeout = 600
# A failing cell fails the build: the site doubles as the tutorials' test suite.
nb_execution_raise_on_error = True
nb_execution_show_tb = True
nb_merge_streams = True
# Kernels inherit it: keeps `reactor.visual.show` from opening browser pages.
os.environ.setdefault("REACTOR_NO_BROWSER", "1")

# -- HTML ---------------------------------------------------------------------


def _reactor_commit():
    """The commit of the reactor checkout, and whether it has local changes."""
    git = ["git", "-C", str(REACTOR)]
    try:
        sha = subprocess.run(git + ["rev-parse", "HEAD"], capture_output=True,
                             text=True, check=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return None, False
    dirty = subprocess.run(git + ["diff", "--quiet", "HEAD"]).returncode != 0
    return sha, dirty


reactor_commit, reactor_dirty = _reactor_commit()

html_theme = "pydata_sphinx_theme"
html_title = "Reactor"
html_theme_options = {
    "navbar_align": "left",
    "icon_links": [
        {"name": "Reactor on GitHub", "url": REACTOR_REPO, "icon": "fa-brands fa-github"},
    ],
    # run-sidebar: the tutorials' launch button, which stays in view (see below)
    "secondary_sidebar_items": ["run-sidebar", "page-toc", "edit-this-page", "sourcelink"],
    "footer_start": ["copyright"],
    "footer_end": ["reactor-version"],
}
html_context = {
    "reactor_repo": REACTOR_REPO,
    "reactor_commit": reactor_commit,
    "reactor_dirty": reactor_dirty,
}
templates_path = ["_templates"]
html_static_path = ["_static"]
html_css_files = ["reactor.css"]
# crops long cell outputs, under a button that shows them whole
html_js_files = [("crop-outputs.js", {"defer": "defer"})]

# The rustdoc output, staged by `just rustdoc` as build/rustdoc/api/rust/, is
# copied verbatim to api/rust/ of the site.
_rustdoc = ROOT / "build" / "rustdoc"
html_extra_path = [str(_rustdoc)] if _rustdoc.is_dir() else []

# -- Running the tutorials ----------------------------------------------------

# Each tutorial gets, under its title, a banner that opens it in JupyterLab on
# Binder (_templates/run-banner.html), and the same launch button at the top of its
# right sidebar (run-sidebar.html).


def _binder_launch(app, docname):
    """The URL that opens the notebook of a tutorial on Binder; None for other pages."""
    if not docname.startswith("tutorials/") or app.env.doc2path(docname).suffix != ".ipynb":
        return None
    return f"{BINDER_URL}?urlpath=lab/tree/{docname}.ipynb"


def _add_run_banner(app, doctree, docname):
    launch = _binder_launch(app, docname)
    section = next(doctree.findall(nodes.section), None)
    if app.builder.format != "html" or launch is None or section is None:
        return
    html = app.builder.templates.render("run-banner.html", {
        "binder_launch": launch,
        "run_locally": app.builder.get_relative_uri(docname, "tutorials/index")
        + "#running-them-yourself",
    })
    # right after the title (section[0])
    section.insert(1, nodes.raw("", html, format="html"))


def _add_binder_launch(app, pagename, templatename, context, doctree):
    if pagename in app.env.all_docs:
        context["binder_launch"] = _binder_launch(app, pagename)


def setup(app):
    app.connect("doctree-resolved", _add_run_banner)
    # before the theme drops the sidebar items that render empty without it
    app.connect("html-page-context", _add_binder_launch, priority=400)
