# How the constructions evolved

[Overview](README.md) · [Verification status](STATUS.md) · [Reproduction](docs/REPRODUCING.md) · [Open problems](OPEN_PROBLEMS.md) · [Changelog](CHANGELOG.md)

## Asymptotic bounds

Let $F(n)$ be the largest number of points on an $n\times n$ integer grid with no three collinear. [Hall, Jackson, Sudbery and Wild (1975)](https://www.sciencedirect.com/science/article/pii/0097316575900436) obtained $F(n)\ge (3/2-o(1))n$. Each coefficient $c$ below gives a **proposed** bound $F(n)\ge\lceil cn\rceil$ for all sufficiently large $n$ under the corresponding argument. These AI-assisted drafts are unrefereed.

### From phases to wavefronts

The November manuscript develops an analytic reduction, Theorem 1.1. The following constructions use it with different schedules. The finite checks cover the geometric and arithmetic inputs. The probability argument needs separate review.

| Date in 2026 | $c$ | What changed | Paper and evidence |
|---|---:|---|---|
| 10 Nov | 1.501 | A 481-phase input replaced the [earlier conditional example](docs/paper/output/pdf/no_three_in_line_proof_draft_en.pdf). The full replay accepted all 242,176 positive typed cells. | [English PDF](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) · [Sources](docs/paper/README.md) · [Replay one phase](docs/REPRODUCING.md#reproduce-reverse-rank-205) · [ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip) |
| 4 Dec | 1.512 → 1.51206 | A [715-phase supplement](docs/paper/715-phase/README.md) supplied 60,968 angular bounds. Rescaling retained 242,172 typed cells. | [Rescaling proof](docs/paper/715-corollary/README.md) · [Replay record](docs/paper/715-phase/replay_receipt.json) · [Supplement ZIP](docs/paper/releases/no_three_line_15120_proof_supplement_20261204.zip) |
| 5 Dec | 1.51501 → 1.517 | The wavefront construction moved from a two-band density to a $40\times40$ density. | [Two bands](docs/paper/wavefront/README.md) · [1.517 certificate](docs/paper/wavefront-1517/README.md) |
| 6 Dec | 1.5317 → 1.54041 → 1.54509 | Successive corrections modified the square-root clock, ending with a $20\times20$ correction. | [Warped wavefront and replay](docs/paper/warped-wavefront/README.md) |
| 7 Dec | 1.55045 | The design increased density near the northeast corner and moved 36 cells to a final stage with a different arrival order. | [Two-stage proof and replay](docs/paper/triangle-155045/README.md) |

### Filtering and local orders

On 23 December, the [52-layer paper](docs/research-notes/layered-15716/layered.pdf) introduced correlated thinning. The double filter and the three local orders explore separate changes to that same construction. All three drafts depend on Alswek123's ordinary160 angular bound (A) and their probabilistic arguments.

| Date in 2026 | $c$ | What changed | Paper and evidence |
|---|---:|---|---|
| 23 Dec | 1.5716 | A shared random filter selects candidates in 52 layers before a compensated sweep. | [Assumptions and checks](docs/research-notes/layered-15716/README.md) |
| 23 Dec | 1.57163016 | A second filter tests part of the first layer. | [Double filter](docs/research-notes/double-filter/README.md) · [Replay](docs/research-notes/double-filter/README.md#reproduce-the-checks) |
| 23 Dec | 1.572234 | The design keeps one filter and changes the order within each of the first three layers. | [Three local orders](docs/research-notes/three-orders/README.md) · [PDF](docs/research-notes/three-orders/three-orders.pdf) · [Replay](docs/research-notes/three-orders/README.md#reproduce-the-checks) |
| 24 Dec | 1.573008 | The [eight-layer design](docs/research-notes/structural-1573/README.md) retains the 52-layer probability argument. Direct checks of all 10,954 later cells up to symmetry remove assumption (A). | [Illustrated summary](docs/research-notes/structural-1573/structural-1573.pdf) · [Proof](docs/research-notes/structural-1573/PROOF.md) · [Replay](docs/research-notes/structural-1573/README.md#reproduce-the-checks) |
| 25 Dec | 1.57802 | Two clocks separate role assignment from processing order. Sharing nine moduli across 21 roles requires a [new probability lemma](docs/research-notes/shared-157802/FILTER_LEMMA.md). | [English PDF](docs/research-notes/shared-157802/shared-157802.pdf) · [Derivation](docs/research-notes/shared-157802/PROOF.md) · [Replay](docs/research-notes/shared-157802/README.md#reproduce-the-checks) |

**Correction to 1.57802.** A [counterexample](docs/research-notes/shared-157802/ORIGINAL_WITNESS.md) invalidated the first table. Changing two late-clock entries preserved the mass. The [external replay](docs/research-notes/shared-157802/source/review/replay.log) passed all 15,074,340 terminal bounds for the corrected table. On 27 December, a [standalone Lean project](docs/research-notes/shared-157802/lean/README.md) proved the rounded conclusion conditional on geometric certificates that [remain open in Lean](docs/research-notes/shared-157802/lean/CELLS.md#6-reproduction-and-scope).

## Configuration counts

Two drafts also ask how many distinct **unordered** sets achieve a specified size for every sufficiently large $n$. These proposed counts carry the assumptions of the respective 23 December drafts. The later 1.573008 and 1.57802 designs make no counting claim.

| Design | Exact size of each set | Proposed minimum number of sets |
|---|---:|---:|
| [Double filter](docs/research-notes/double-filter/README.md) | $\lceil1.57163016n\rceil$ | $n^{0.03312n}$ |
| [Three local orders, larger mass](docs/research-notes/three-orders/README.md) | $\lceil1.572234n\rceil$ | $n^{0.05101n}$ |
| [Three local orders, comparison](docs/research-notes/three-orders/README.md) | $\lceil1.572219n\rceil$ | $n^{0.05274n}$ |

## Finite grids

The [4 December note, coordinates and verifier](docs/research-notes/finite-exchanges/README.md) cover three specific boards. The configurations have 61,104 points for side 40,037, 67,688 for side 44,453 and 73,374 for side 48,149. Disjoint, independently applicable exchanges suffice to exceed $1.522n$ on each of these boards. Extending the construction to all sufficiently large grids remains open.

## Earlier Lean proofs

The [root Lean project](docs/REPRODUCING.md#lean-reading-paths) includes the original 15,348-phase work and the later [481- and 715-phase proofs](docs/FORMALIZATION_481.md) in [NoThreeLine481](NoThreeLine481/). The [3,242-module audit](STATUS.md) concerns the original snapshot.

- [481 phases](NoThreeLine481/Archived481.lean) require continuum angular bounds for every positive typed cell.
- [715 phases](NoThreeLine481/Reduction715.lean) require [discrete line loads, pair sums and a limiting mass bound](docs/FORMALIZATION_481.md#expected-output-for-the-715-phase-parameters) for the published schedule.
- [Theorem 1.1](NoThreeLine481/ManuscriptReduction.lean) covers [finite rectangular schedules with fractional rates](docs/FORMALIZATION_481.md#theorem-11-for-finite-rectangular-schedules). Applying it to 1.55045 still requires a Lean verification of the geometric input and mass.
