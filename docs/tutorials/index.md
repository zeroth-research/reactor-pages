# Tutorials

Jupyter notebooks that walk through Reactor step by step. Each page is its notebook as
executed when this site was built, against the version of Reactor named in the footer.

## Basics

- [Environments and neural networks](counter.ipynb): wrapping environments and neural
  networks, training a ranking function, formal verification with Z3.
- [The same ranking function, two front-ends](gym_and_sugar.ipynb): one ranking function
  verified identically against a gym environment and an equivalent `sugar.Module`: the two
  front-ends produce the same transition.

## Termination

Worked examples that model a C program as a `sugar.Module`, load a ranking function, and
verify termination with Z3:

- [Cairo](termination/cairo/cairo.ipynb): `while (x != 0) x = x - 1`, a disjunctive guard;
  terminates over the integers.
- [Decrement](termination/decrement_1d/decrement_1d.ipynb): the simplest terminating loop,
  `while (x > 0) x = x - 1`.
- [Singapore-2](termination/singapore-2/Singapore-2.ipynb): a two-variable loop; verification
  carries the loop invariant `x + y <= 0`.

## Running them yourself

- **In the browser:** the *Launch on Binder* button at the top of each tutorial opens it in
  JupyterLab on [mybinder.org](https://mybinder.org), with Reactor installed. Binder is a free
  public service: starting a session can take a few minutes, longer just after this site
  changed, and a session ends after a few idle minutes, with your changes.
- **With Docker:** `docker run --rm -p 8888:8888 ghcr.io/zeroth-research/reactor-pages` runs the
  same environment locally; open the URL it prints.
- **From a clone** of the [reactor-pages repository](https://github.com/zeroth-research/reactor-pages)
  (with its submodule: `git clone --recurse-submodules`): `just nb-run` builds Reactor into the
  repository's environment and opens the notebooks in Jupyter. To use them from VS Code
  instead, run `just setup`, then open a notebook and select the `.venv` kernel.

```{toctree}
:hidden:
:caption: Basics

counter
gym_and_sugar
```

```{toctree}
:hidden:
:caption: Termination

termination/cairo/cairo
termination/decrement_1d/decrement_1d
termination/singapore-2/Singapore-2
```
