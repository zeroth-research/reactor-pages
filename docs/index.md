# Reactor

Reactor is a library for formally modelling and analysing reactive systems, including
cyber-physical and multi-agent ones. It describes a system as a composition of *modules*:
components that interact with their environment in a never-ending loop, reading inputs,
updating their state and producing outputs. A controller, the physical plant it drives, a
neural-network policy, or one agent among many are each a module, and larger systems are built
by wiring the outputs of some modules to the inputs of others.

:::{warning}
The project is under heavy development and unstable. It lacks documentation in many places
and can change at any moment.
:::

## This site

- **[Guide](guide/index.md)**: what Reactor models and how, and how to build it.
- **[Tutorials](tutorials/index.md)**: Jupyter notebooks, executed against Reactor when this
  site was built, from wrapping an environment and a neural network to proving termination of
  small programs with learned ranking functions.
- **[API reference](api/index.md)**: the documentation of the Rust crates.

## What it models

Reactor is a common ground for systems that are usually modelled with separate tools:

Software, hardware and communication
: **communication protocols**, as parties exchanging messages over channels;
  **distributed algorithms**, such as consensus, leader election and mutual exclusion, as
  processes communicating through shared or message-passing variables;
  **embedded and real-time software**, as control loops and interrupt handlers updated tick by
  tick over integers and bit-vectors;
  **hardware (RTL) designs**, as registers and combinational logic over bit-vectors, updated
  clock by clock.

Control and autonomy
: **control systems**, as controllers in closed loop with plants evolving in discrete or
  continuous time;
  **autonomous and robotic systems**, as perception, planning and actuation modules, with
  neural components in the loop;
  **reinforcement learning**, as environments and policies interacting in closed loop, for
  training and for verification;
  **automotive and avionics**, as ECUs and flight controllers coupled with vehicle dynamics;
  **medical devices**, such as pacemakers and insulin pumps, in closed loop with a
  physiological model.

Infrastructure
: **power grids and energy systems**, as generators, storage and loads balancing supply and
  demand over time;
  **traffic and transportation**, as vehicles, intersections and signals coordinating flows;
  **industrial automation**, as PLC logic driving machines and conveyors on a production line;
  **smart buildings and IoT**, as sensors, thermostats and actuators coordinating comfort and
  energy use.

Economic, social and natural systems
: **supply chains**, as interacting agents (suppliers, warehouses, retailers) moving goods and
  orders between them;
  **financial and market systems**, as traders, exchanges and clearing houses reacting to
  orders and prices;
  **epidemics and social systems**, as agent-based models of populations and their
  interactions;
  **biological systems**, such as gene regulatory networks and cell populations, as
  interacting dynamic components.

```{toctree}
:hidden:

guide/index
tutorials/index
api/index
```
