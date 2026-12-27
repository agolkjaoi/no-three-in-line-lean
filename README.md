# No-three-in-line on the square grid

[English paper (PDF)](docs/research-notes/shared-157802/shared-157802.pdf) · [Reproduce the checks](docs/REPRODUCING.md) · [Verification status](STATUS.md) · [Open problems](OPEN_PROBLEMS.md) · [日本語](README_JA.md)

How many points can you choose from an $n\times n$ integer grid if no three may lie on a line? In 1975, [Hall, Jackson, Sudbery and Wild](https://www.sciencedirect.com/science/article/pii/0097316575900436) proved a lower bound of $(3/2-o(1))n$.

The [current draft](docs/research-notes/shared-157802/README.md) proposes **at least $\lceil 1.57802n\rceil$ points for every sufficiently large $n$**, assuming the [shared-modulus probability lemma](docs/research-notes/shared-157802/FILTER_LEMMA.md) and its supporting arguments. The draft is AI-generated and awaits independent review.

## What has been checked?

| As of 27 December 2026 | Result |
|---|---|
| [Numerical replay](docs/research-notes/shared-157802/source/review/replay.log) | A [counterexample](docs/research-notes/shared-157802/ORIGINAL_WITNESS.md) led to two corrections in the clock table. The external verifier recomputed all 15,074,340 terminal bounds for the corrected table. All passed. |
| [Lean theorem](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) | Lean proves the rounded bound from **geometric cell certificates alone**, without assuming the draft’s probability lemma. [Constructing the certificates](OPEN_PROBLEMS.md#construct-the-missing-lean-witnesses) for the corrected table remains open in Lean. |

## Where to start

- **Review the argument.** The [reading guide](docs/research-notes/shared-157802/README.md#reading-guide) connects the [construction](docs/research-notes/shared-157802/PROOF.md), probability estimates and geometric bounds.
- **Check the data.** [Verify the saved records](docs/REPRODUCING.md#external-replay) with Python or run the full numerical replay. [Download the verifier and data (ZIP)](https://raw.githubusercontent.com/agolkjaoi/no-three-in-line-lean/main/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip).
- **Build the Lean proof.** Use the [standalone project](docs/REPRODUCING.md#standalone-lean-build) for 1.57802. The [root project](docs/REPRODUCING.md#lean-reading-paths) covers earlier constructions.

[History of the bounds](HISTORY.md) · [Configuration counts](HISTORY.md#configuration-counts) · [Finite grids](HISTORY.md#finite-grids) · [Research notes](docs/research-notes/README.md)

[Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [AI use](AI_USAGE.md) · [MIT license](LICENSE)
