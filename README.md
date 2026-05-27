# Galois Group Decomposition Demo

This repository contains a MATLAB demo for visualizing solvability through
derived series of finite permutation groups.

## What the Demo Shows

The script constructs several small permutation groups:

- `S3`: symmetric group on 3 elements
- `S4`: symmetric group on 4 elements
- `S5`: symmetric group on 5 elements
- `A5`: alternating group on 5 elements

It then computes the derived series for `S3`, `S4`, and `A5` by repeatedly
taking commutator subgroups:

```text
G, [G,G], [[G,G],[G,G]], ...
```

The group sizes are printed in the MATLAB console and plotted in a figure.

## Mathematical Interpretation

For `S3` and `S4`, the derived series eventually reaches the identity group.
This indicates that these groups are solvable: their non-abelian structure can
be decomposed into abelian layers.

For `A5`, the derived subgroup remains `A5` itself:

```text
[A5, A5] = A5
```

This reflects that `A5` is a non-abelian simple group, and it is the classical
obstruction behind the fact that the general quintic equation is not solvable
by radicals.

## How to Run

Open MATLAB, navigate to this repository, and run:

```matlab
galois_group_decomposition_demo
```

The script is self-contained and does not require additional toolboxes.

## Files

- `galois_group_decomposition_demo.m`: main MATLAB demo script, including local
  helper functions for permutation composition, inverses, parity, commutator
  subgroups, and subgroup generation.

