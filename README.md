# No-three-in-line on the square grid

**Research draft · 25 December 2026.** [Shared moduli and two clocks](docs/research-notes/shared-157802/README.md) proposes **at least $\lceil1.57802n\rceil$ points** with no three collinear on every sufficiently large $n\times n$ grid, conditional on a [probability lemma for shared moduli](docs/research-notes/shared-157802/FILTER_LEMMA.md). The first table failed. After correcting two clock entries, we recomputed all 15,074,340 terminal bounds. The AI-generated draft is unrefereed.

**Partial Lean formalization · 27 December 2026.** A [separate Lean project](docs/research-notes/shared-157802/lean/README.md) proves the 1.57802 conclusion assuming geometric certificates for the corrected table. The [theorem](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) includes the transfer to all sufficiently large grids. The [external replay](docs/research-notes/shared-157802/README.md#reproduce-the-checks) has checked the numerical bounds. Constructing those certificates in Lean [remains open](docs/research-notes/shared-157802/lean/CELLS.md#6-reproduction-and-scope).

[English paper (PDF)](docs/research-notes/shared-157802/shared-157802.pdf) · [Filtering proof](docs/research-notes/shared-157802/FILTER_LEMMA.md) · [Derivation](docs/research-notes/shared-157802/PROOF.md) · [Full replay log](docs/research-notes/shared-157802/source/review/replay.log) · [Reproduce the checks](docs/research-notes/shared-157802/README.md#reproduce-the-checks) · [Download ZIP](https://raw.githubusercontent.com/agolkjaoi/no-three-in-line-lean/main/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip) · [日本語](docs/research-notes/shared-157802/README_JA.md) · [Cross-checks](docs/research-notes/shared-157802/independent/README.md)

## Earlier eight-layer construction

**Research draft · 24 December 2026.** [Eight layers for the no-three-in-line problem](docs/research-notes/structural-1573/README.md) proposes **at least $\lceil1.573008n\rceil$ points** on every sufficiently large $n\times n$ grid with no three collinear. The direct angular check covered all 10,954 later cells up to symmetry. The draft uses the [correlated thinning argument](docs/research-notes/layered-15716/layered.pdf), without assuming the earlier angular bound (A). It is AI-generated, unrefereed and outside the Lean formalization.

[Illustrated summary](docs/research-notes/structural-1573/structural-1573.pdf) · [Proof](docs/research-notes/structural-1573/PROOF.md) · [Reproduce the checks](docs/research-notes/structural-1573/README.md#reproduce-the-checks) · [日本語](docs/research-notes/structural-1573/README_JA.md)

## Earlier bound on the number of configurations

**Research draft · 23 December 2026** — [Three local orders for the no-three-in-line problem](docs/research-notes/three-orders/README.md) proposes a lower bound of **$\lceil1.572234n\rceil$ points** for every sufficiently large $n$, with at least $n^{0.05101n}$ distinct legal sets of that size. It changes the order within the first three layers of the [52-layer construction](docs/research-notes/layered-15716/README.md). This AI-generated, unrefereed draft assumes Alswek123's angular bound and the probabilistic arguments in the papers. The existing Lean theorem does not cover it.

[English PDF](docs/research-notes/three-orders/three-orders.pdf) · [Reproduce the checks](docs/research-notes/three-orders/README.md#reproduce-the-checks) · [日本語](docs/research-notes/three-orders/README_JA.md) · [Earlier double-filter bound of 1.57163016](docs/research-notes/double-filter/README.md)

## Theorem 1.1 and the 1.55045 construction

How many points can you choose from an $n\times n$ integer grid with no three on a straight line? In 1975, Hall, Jackson, Sudbery and Wild constructed sets of size at least $(3/2-o(1))n$. This **unrefereed, AI-assisted manuscript** now claims **at least $\lceil 1.55045n\rceil$ points for every sufficiently large integer $n$**, assuming its analytic reduction (Theorem 1.1). [1975 paper](https://www.sciencedirect.com/science/article/pii/0097316575900436) · [1.55045 proof and replay](docs/paper/triangle-155045/README.md) · [日本語](README_JA.md)

The construction increases the density near the northeast corner and moves 36 cells to a final stage with a different arrival order. The exact mass is 1.550453205372615067… and the angular covers leave zero unresolved boxes. The earlier 1.54509 construction uses a single warped square-root clock. [Two-stage input and verification](docs/paper/triangle-155045/README.md) · [Earlier 1.54509 proof](docs/paper/warped-wavefront/README.md) · [1.517 certificate](docs/paper/wavefront-1517/README.md) · [Lean status](docs/FORMALIZATION_481.md)

**Finite grids above 1.522n.** Three coordinate certificates give 61,104 points for side 40,037, 67,688 for side 44,453 and 73,374 for side 48,149. On each board, a family of disjoint, independently applicable small exchanges also exceeds 1.522n. [English research note, coordinates and verifier](docs/research-notes/finite-exchanges/README.md)

The earlier 715-phase construction gives a separate coefficient of **1.51206** using 60,968 angular bounds. Its ledger covers 242,176 typed cells by symmetry and its rescaled schedule retains 242,172. [Rescaling proof](docs/paper/715-corollary/README.md) · [Supplement ZIP](docs/paper/releases/no_three_line_15120_proof_supplement_20261204.zip) · [Replay record](docs/paper/715-phase/replay_receipt.json)

## The 1.501 manuscript

The [English PDF](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) proves the analytic reduction used in the supplement and presents the 481-phase construction for `ceil(1.501 * n)`. [Reproduce reverse rank 205](docs/REPRODUCING.md#reproduce-reverse-rank-205) · [481-phase ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip)

The single-phase replay rebuilds the checker and verifies 542 cells on Linux or WSL. It includes the cell with the largest recorded angular upper bound in the 481-phase construction.

The complete finite replay accepted **all 481 phases and 242,176 positive typed cells**. Its 481 accepted CSVs matched the original records byte for byte. The [paper page](docs/paper/README.md) links to the editable manuscript, exact arithmetic checks, full replay and execution records.

## Lean formalization

For 1.57802, use the [standalone build instructions](docs/research-notes/shared-157802/lean/README.md#reproduction). The repository root builds the earlier formalizations below.

Lean proves Theorem 1.1 for fixed finite rectangular schedules with rates in $[0,1]$. From the continuum line-capacity bounds and the angular risk at each used point's deadline, it derives legality on every clock path and $\mathbb E|S_n|/n\to A$ for the original stopped process. Applying the theorem to the $1.55045$ schedule still requires verifying that schedule's geometric data in Lean. [Formal theorem](NoThreeLine481/ManuscriptReduction.lean) · [Proof guide and compilation record](docs/FORMALIZATION_481.md#theorem-11-for-finite-rectangular-schedules)

The earlier 715-phase theorem derives $\lceil 1.51206n\rceil$ from bounds on the discrete line loads, pair sums and limiting mass of a family of binary boards. Verifying these inputs for the published 715-phase data remains open. [715-phase theorem](NoThreeLine481/Reduction715.lean) · [Exact hypotheses](docs/FORMALIZATION_481.md#expected-output-for-the-715-phase-parameters)

`target_of_archived481_cell_certificate` derives the exact `NoThreeLine.Target` from the continuum angular bound for every positive typed cell in the published input. The schedule, mass, line capacities and probability argument are connected in Lean. The angular certificate remains the premise for an unconditional Lean proof. [Conditional theorem](NoThreeLine481/Archived481.lean) · [Lean progress and compilation records](docs/FORMALIZATION_481.md)

The 3,242-module audit covers the original Lean snapshot. Its 15,348-phase construction and coverage counts are documented in [STATUS.md](STATUS.md). The newer 481-phase formalization is in [`NoThreeLine481`](NoThreeLine481/).

## Build or contribute

With Elan, Git and the pinned Lean dependencies available, `lake build NoThreeLine.Target NoThreeLine.AffineBranch` checks two small entry points. See the [Lean setup and build commands](docs/REPRODUCING.md#first-lean-build-on-a-new-machine) for dependencies and larger builds. [Lean reading paths](docs/REPRODUCING.md#lean-reading-paths) list useful proof entry points.

[Contribution guide](CONTRIBUTING.md) · [Research notes](docs/research-notes/README.md) · [Changelog](CHANGELOG.md) · [AI use](AI_USAGE.md) · [MIT license](LICENSE)
