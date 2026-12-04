# Modelling

## The modelling language

The modelling language is centred on, and inspired by,
[reactive modules](https://www.cis.upenn.edu/~alur/FMSD99.pdf) (Alur & Henzinger).
As there, a module is made of *atoms*, each controlling a set of variables through an initial
action, an update action, and a delay activity for continuous-time evolution. Reactor adapts the
formalism where it serves modelling and analysis:

- atoms are defined as wiring diagrams over typed terms;
- terms are parametrised by a theory (e.g., linear integer or real arithmetic and bit-vectors),
  which fixes what can be expressed and how it can be analysed;
- values can also be tensors, so learned components such as neural networks live in the same
  model as the rest of the system.

## Rust core and Python interface

The core is written in Rust (see the [API reference](../api/index.md)), with a Python interface
that lets you:

- build modules directly, or by subclassing in a lightweight DSL (`reactor.sugar`);
- extract modules from existing code: [Gymnasium](https://gymnasium.farama.org/) environments
  (`reactor.gym`), [PyTorch](https://pytorch.org/) networks (`reactor.torch`) and SMV models;
- simulate them, train learned components in the loop, and verify properties with SMT solvers
  such as Z3 (`reactor.z3`);
- visualise them (`reactor.visual`).

The [tutorials](../tutorials/index.md) work through these step by step.
