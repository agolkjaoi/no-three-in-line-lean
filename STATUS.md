# Verification status

[Overview](README.md) · [Reproduction](docs/REPRODUCING.md) · [Open problems](OPEN_PROBLEMS.md) · [History](HISTORY.md)

## Comparison of the proposed bounds

Each coefficient $c$ refers to a proposed lower bound of $\lceil cn\rceil$ points for all sufficiently large grid sizes $n$. These AI-assisted drafts await independent review. The table separates the assumptions in the papers, the recorded computations and the scope of the Lean proofs as of 27 December 2026.

| Construction | Written argument or assumption | External checks | Lean status |
|---|---|---|---|
| [**1.57802**](docs/research-notes/shared-157802/README.md) | Shared-modulus lemma and compensated sweep | All 15,074,340 terminal bounds passed after correction | [Conditional theorem](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) needs geometric witnesses |
| [1.573008](docs/research-notes/structural-1573/README.md) | Correlated thinning with a direct angular estimate | All 10,954 later cells up to symmetry | Outside the formalization |
| [1.572234](docs/research-notes/three-orders/README.md) | Three local orders with angular bound (A) | Order comparisons, counting integral and late cover | Outside the formalization |
| [1.57163016](docs/research-notes/double-filter/README.md) | Double filter with (A) | Label assignments, early boxes and late cells | Outside the formalization |
| [1.5716](docs/research-notes/layered-15716/README.md) | Correlated thinning with (A) | Local patch replayed. Original cover checked from records only | Outside the formalization |
| [1.55045](docs/paper/triangle-155045/README.md) | Theorem 1.1 for rectangular schedules | All three geometric covers passed | [General theorem](#rectangular-schedules) proved. Geometry and mass for this input remain open |
| [1.51501](docs/paper/wavefront/README.md), [1.517](docs/paper/wavefront-1517/README.md), [1.54509](docs/paper/warped-wavefront/README.md) | Theorem 1.1 with wavefront schedules | Angular covers and arithmetic | Individual corollaries remain open |
| [1.51206](docs/paper/715-corollary/README.md) | Rescaled 715-phase construction | 60,968 angular bounds and rescaling checks | [Conditional theorem](NoThreeLine481/Reduction715.lean) needs schedule, load, pair and mass estimates |
| [1.501](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) | Theorem 1.1 with 481 phases | [All 242,176 positive typed cells](HISTORY.md#fresh-finite-computation-for-the-481-phase-input) | [Conditional theorem](NoThreeLine481/Archived481.lean) needs continuum angular bounds |

**(A)** is the external ordinary160 angular bound used with a local patch. The 1.573008 and 1.57802 designs use direct angular checks. [Counts of distinct configurations](HISTORY.md#configuration-counts) and [three explicit finite grids](HISTORY.md#finite-grids) answer separate questions.

## The corrected 1.57802 design

### Conditional Lean theorem for 1.57802 · 27 December 2026

The [standalone Lean project](docs/research-notes/shared-157802/lean/README.md) gives a separate proof for the corrected two-clock table. It [constructs the probability model](docs/research-notes/shared-157802/lean/NTL157/TuneTarget.lean) and uses a [finite sweep](docs/research-notes/shared-157802/lean/NTL157/FiniteSweep.lean) without assuming the draft’s shared-modulus probability lemma. This proof concerns the specific design. The general lemma in the draft still needs independent review.

[Node.target_of_cells](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) proves that `NTL157.Node.Certificates` implies [Target157802](docs/research-notes/shared-157802/lean/NTL157/Assembly.lean). Given those witnesses, every sufficiently large grid admits a set with no collinear triple and `157802 * n ≤ 100000 * s.card`. This theorem covers the rounded coefficient 1.57802. The longer decimal below belongs to the written argument. The Lean proof includes the filter estimates, the exact mass and the required line-load inequalities.

**Open in Lean.** Each representative root needs a subdivision covering the relevant triangles, with valid geometric enclosures and a passing normalized score for each eligible role. The [structural check](docs/research-notes/shared-157802/lean/MIRROR.md) counts 15,074,340 leaves and 15,106,123 triangle and role pairs. It does not supply the [missing witnesses](docs/research-notes/shared-157802/lean/CELLS.md#6-reproduction-and-scope). The [numerical replay](docs/research-notes/shared-157802/source/review/replay.log) is external.

The [recorded audit](docs/research-notes/shared-157802/lean/AUDIT.json) covers 520 modules. Its 1,943 reports cover 1,616 distinct declarations and use only `propext`, `Classical.choice` and `Quot.sound` or a subset. Hypotheses remain visible in the theorem types. [Build and verification instructions](docs/research-notes/shared-157802/lean/README.md#reproduction) apply to this project separately from the older root package.

### Shared moduli and two clocks · 25 December 2026

The [new draft](docs/research-notes/shared-157802/README.md) proposes $\liminf F(n)/n \ge 1.578020000010003515625$, conditional on the [shared-modulus lemma](docs/research-notes/shared-157802/source/theory/shared.md) and its dependencies. The argument allows modulus exponents above $1/3$. The [derivation](docs/research-notes/shared-157802/PROOF.md) identifies where the extension is needed.

The [first table fails on a square of positive area](docs/research-notes/shared-157802/ORIGINAL_WITNESS.md). Two transpose-related clock entries were changed without changing the density. For the corrected input the maximum primitive line load was 1.99961453108835. The [full replay](docs/research-notes/shared-157802/source/review/replay.log) recomputed all 15,074,340 terminal bounds covering 23,949 root triangles up to symmetry. All passed. This checks the finite certificate using the same enclosure method as the search. The probabilistic proof, geometric estimates and implementation still require independent review. The 25 December release left the Lean statements and configuration counts unchanged.

A [consolidated filter argument](docs/research-notes/shared-157802/FILTER_LEMMA.md) identifies how the high-direction estimates replace the earlier exponent restriction. The [audit notes](docs/research-notes/shared-157802/AUDIT.md) and [reproducible cross-checks](docs/research-notes/shared-157802/independent/README.md) distinguish the second floating-point evaluator from the published verifier. The new short run parsed all subdivision trees and used the published verifier for 400 random terminals and 795 terminals using three infrequent methods. Exact rational checks cover the 21 score matrices and the phase offsets. These are AI consistency checks. Those cross-checks left the certificate, numerical claim and scope of the Lean proof unchanged.

## Earlier filtering arguments

### Eight layers · 24 December 2026

The [eight-layer note](docs/research-notes/structural-1573/README.md) proposes a liminf bound of 1.573008277656578420… . It uses Sections 2–10 of the correlated thinning paper and a direct angular certificate. The upstream clock and solver are pinned inputs. No old sector maximum is assumed. The [comparison](docs/research-notes/structural-1573/PROOF.md#6-what-changing-the-order-buys) only excludes increasing coordinate sum within the three early layers for this fixed density shape, label assignment and late clock.

The [complete late run](docs/research-notes/structural-1573/evidence/verified.log) accepted 7,523,838 triangles across 10,954 cells with zero unresolved. The [publication audit](docs/research-notes/structural-1573/evidence/replay.txt) checked the input and solver hashes and all integer records, then reran the three early covers, the eight comparison witnesses and cell (117, 56). The probabilistic argument and interpretation of the enclosures remain unrefereed and outside Lean. No configuration count is claimed for this design.

### Three local orders · 23 December 2026

The [three-order draft](docs/research-notes/three-orders/README.md) proposes a liminf bound of 1.572234023874828… and at least $n^{0.05101n}$ legal sets of exactly $\lceil1.572234n\rceil$ points for all sufficiently large $n$. A second design gives $n^{0.05274n}$ at size $\lceil1.572219n\rceil$. Both use the 52-layer probability argument, the external ordinary160 angular bound (A) and its local patch. They do not use the double filter. The claims are unrefereed and outside the Lean formalization.

The [early and integral run](docs/research-notes/three-orders/evidence/angles-integral.txt) reproduced the angular bounds, the 7,504 terminal-cell comparisons and the counting integral. The [later run](docs/research-notes/three-orders/evidence/late.txt) reproduced the 17 bands and the [terminal cover](docs/research-notes/three-orders/late.log) with zero unresolved boxes. A [second implementation](docs/research-notes/three-orders/evidence/capacity.txt) verified the maximum line load. The 32 upstream summaries and 38-cell patch record were checked against the shared inputs. The probability lemmas and the geometric reductions are mathematical arguments.

### Double filter and configuration counts · 23 December 2026

The [extension](docs/research-notes/double-filter/README.md) proposes a liminf bound of 1.571630161176485… and at least $n^{0.03312n}$ distinct legal subsets with exactly $\lceil1.57163016n\rceil$ points for all sufficiently large $n$. It inherits the ordinary160 input (A) and the compensated sweep below. The new probability argument is specialized to the stated exponents. The [replay](docs/research-notes/double-filter/evidence/replay.txt) reproduced the 52-layer early and late checks, extra label assignments, 4,861 late cells and 58,780 early boxes. The upstream cover and the patch have the same status as below. Neither claim has been formally verified or independently refereed.

### Correlated thinning for 1.5716 · 23 December 2026

The [research draft](docs/research-notes/layered-15716/README.md) proposes a liminf bound of 1.5716078471716789… under the original ordinary160 angular bound (A). The [local patch](docs/research-notes/layered-15716/evidence/patch.txt) and [new angular and arithmetic tests](docs/research-notes/layered-15716/evidence/replay.txt) were replayed. The 14,536,936 original upstream triangle evaluations were checked at transcript level only. The two probability lemmas in Sections 3–10 are unrefereed mathematical arguments. Neither the candidate filter nor the site-dependent sweep is covered by the current Lean result.

## Theorem 1.1 and its applications

### Rectangular schedules

Lean proves the manuscript's Theorem 1.1 for arbitrary admissible finite rectangular schedules, including fractional rates. The theorem gives legality, convergence of the expected output density to the continuum mass, and eventual existence for every fixed $c<A$. The $1.55045$ instance still needs its own geometric certificate and mass bound in Lean. [Formal theorem](NoThreeLine481/ManuscriptReduction.lean) · [Proof and build record](docs/FORMALIZATION_481.md#theorem-11-for-finite-rectangular-schedules)

### Wavefront corollary for 1.51501

The unrefereed wavefront corollary applies Theorem 1.1 to a new schedule of mass 1.5150145. Its geometric input has a complete local angular replay, exact line capacities and a uniform bound for the error from discretizing the wavefront. A Lean formalization of this corollary and independent review remain open. [Proof, attribution and replay](docs/paper/wavefront/README.md)

### December 2026 corollary and finite grids

The unrefereed rescaling corollary gives the manuscript claim of `ceil(1.51206 n)` for every sufficiently large side, using the existing angular ledger and the stated analytic reduction. The finite-grid note verifies explicit configurations above `1.522 n` for three specified sides. A uniform lower bound on the supply of independent moves remains open. [Corollary and arithmetic check](docs/paper/715-corollary/README.md) · [Finite-grid evidence](docs/research-notes/finite-exchanges/README.md)

The Lean theorem for the 715-phase parameters derives convergence of the expected output density and the `ceil(1.51206 n)` lower bound from deterministic hypotheses on a family of binary schedules. Instantiating those hypotheses with the retained rank data, line capacities and root-deadline bounds is open. [Lean statement](NoThreeLine481/Reduction715.lean) · [Proof obligations](docs/FORMALIZATION_481.md#expected-output-for-the-715-phase-parameters)

### December 2026 supplement

The [715-phase supplement](docs/paper/715-phase/README.md) applies the November manuscript's analytic reduction to obtain a claimed lower bound of `ceil(1.512 n)` for all sufficiently large integers `n`. A fresh native replay matched all 60,968 angular bounds byte for byte, and an additional capacity checker reproduced the rational bounds. The written analytic reduction is unrefereed. [Exact results](docs/paper/715-phase/result.json) · [Replay record](docs/paper/715-phase/replay_receipt.json)

For the archived 481-phase input, [Lean derives the target](NoThreeLine481/Archived481.lean) conditional on the continuum angular certificate for all positive typed cells. The [481-phase Lean progress page](docs/FORMALIZATION_481.md) documents the checked steps and the remaining angle checker work.

## November 2026 records

<a name="november-2026-english-manuscript"></a>
<a name="fresh-finite-computation-for-the-481-phase-input"></a>

**481-phase manuscript** · [Argument and exact mass](HISTORY.md#november-2026-english-manuscript) · [Full finite replay](HISTORY.md#fresh-finite-computation-for-the-481-phase-input)

<a name="historical-lean-snapshot"></a>
<a name="established-lean-interfaces-in-the-fixed-snapshot"></a>
<a name="historical-lean-numerical-coverage"></a>
<a name="remaining-work-on-the-historical-15348-phase-route"></a>
<a name="what-the-lean-compilation-evidence-means"></a>

**15,348-phase Lean snapshot** · [Audit](HISTORY.md#historical-lean-snapshot) · [Theorems](HISTORY.md#established-lean-interfaces-in-the-fixed-snapshot) · [Coverage](HISTORY.md#historical-lean-numerical-coverage) · [Open inputs](HISTORY.md#remaining-work-on-the-historical-15348-phase-route) · [Compilation records](HISTORY.md#what-the-lean-compilation-evidence-means)
