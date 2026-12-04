# No-three-in-line on the square grid

The unrefereed December corollary claims that every sufficiently large integer grid of side `n` contains at least **`ceil(1.51206 n)` points with no three collinear**. It rescales the published 715-phase construction and applies Theorem 1.1 of the November manuscript. The manuscripts, finite computations and research notes were prepared with substantial AI assistance. [Read the corollary and reproduce its exact arithmetic](docs/paper/715-corollary/README.md) · [日本語](README_JA.md)

**Finite grids above 1.522n.** Three coordinate certificates give 61,104 points for side 40,037, 67,688 for side 44,453 and 73,374 for side 48,149. On each board, a family of disjoint, independently applicable small exchanges also exceeds 1.522n. [English research note, coordinates and verifier](docs/research-notes/finite-exchanges/README.md)

The original 1.512 supplement includes a full replay of all 60,968 angular bounds, covering 242,176 typed cells by symmetry and retaining 242,172. The rescaling reuses that ledger. [Original supplement](docs/paper/715-phase/README.md) · [Original supplement ZIP](docs/paper/releases/no_three_line_15120_proof_supplement_20261204.zip) · [Replay record](docs/paper/715-phase/replay_receipt.json)

## The 1.501 manuscript

The [English PDF](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) proves the analytic reduction used in the supplement and presents the 481-phase construction for `ceil(1.501 * n)`. [Reproduce reverse rank 205](docs/REPRODUCING.md#reproduce-reverse-rank-205) · [481-phase ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip)

The single-phase replay rebuilds the checker and verifies 542 cells on Linux or WSL. It includes the cell with the largest recorded angular upper bound in the 481-phase construction.

The complete finite replay accepted **all 481 phases and 242,176 positive typed cells**. Its 481 accepted CSVs matched the original records byte for byte. The [paper page](docs/paper/README.md) links to the editable manuscript, exact arithmetic checks, full replay and execution records.

## Lean formalization

`target_of_archived481_cell_certificate` derives the exact `NoThreeLine.Target` from the continuum angular bound for every positive typed cell in the published input. The schedule, mass, line capacities and probability argument are connected in Lean. The angular certificate remains the premise for an unconditional Lean proof. [Conditional theorem](NoThreeLine481/Archived481.lean) · [Lean progress and compilation records](docs/FORMALIZATION_481.md)

The 3,242-module audit covers the original Lean snapshot. Its 15,348-phase construction and coverage counts are documented in [STATUS.md](STATUS.md). The newer 481-phase formalization is in [`NoThreeLine481`](NoThreeLine481/).

## Build or contribute

With Elan, Git and the pinned Lean dependencies available, `lake build NoThreeLine.Target NoThreeLine.AffineBranch` checks two small entry points. See the [Lean setup and build commands](docs/REPRODUCING.md#first-lean-build-on-a-new-machine) for dependencies and larger builds. [Lean reading paths](docs/REPRODUCING.md#lean-reading-paths) list useful proof entry points.

[Contribution guide](CONTRIBUTING.md) · [Research notes](docs/research-notes/README.md) · [Changelog](CHANGELOG.md) · [AI use](AI_USAGE.md) · [MIT license](LICENSE)
