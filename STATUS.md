# Verification status

[Overview](README.md) · [Reproduction](docs/REPRODUCING.md) · [Open problems](OPEN_PROBLEMS.md) · [History](HISTORY.md)

## Comparison of the proposed bounds

Each coefficient $c$ refers to a proposed lower bound of $\lceil cn\rceil$ points for all sufficiently large grid sizes $n$. These AI-assisted drafts await independent review. The table separates the assumptions in the papers, the recorded computations and the scope of the Lean proofs as of 27 December 2026.

| Construction | Main argument or assumption | External checks | Lean status |
|---|---|---|---|
| [**1.57802**](docs/research-notes/shared-157802/README.md) | Shared-modulus lemma and compensated sweep | All 15,074,340 terminal bounds passed after correction | [Conditional theorem](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) needs geometric witnesses |
| [1.573008](docs/research-notes/structural-1573/README.md) | Correlated thinning with a direct angular estimate | All 10,954 later cells up to symmetry | Outside the formalization |
| [1.572234](docs/research-notes/three-orders/README.md) | Three local orders with angular bound (A) | Order comparisons, counting integral and late cover | Outside the formalization |
| [1.57163016](docs/research-notes/double-filter/README.md) | Double filter with (A) | Label assignments, early boxes and late cells | Outside the formalization |
| [1.5716](docs/research-notes/layered-15716/README.md) | Correlated thinning with (A) | Local patch replayed. Original cover checked from records only | Outside the formalization |
| [1.55045](docs/paper/triangle-155045/README.md) | Theorem 1.1 for rectangular schedules | All three geometric covers passed | [General theorem](#rectangular-schedules) proved. Geometry and mass for this input remain open |
| [1.51501](docs/paper/wavefront/README.md), [1.517](docs/paper/wavefront-1517/README.md), [1.54509](docs/paper/warped-wavefront/README.md) | Theorem 1.1 with wavefront schedules | Angular covers and arithmetic | Individual corollaries remain open |
| [1.51206](docs/paper/715-corollary/README.md) | Rescaled 715-phase construction | 60,968 angular bounds and rescaling checks | [Conditional theorem](NoThreeLine481/Reduction715.lean) needs schedule, load, pair and mass estimates |
| [1.501](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) | Theorem 1.1 with 481 phases | [All 242,176 positive typed cells](#fresh-finite-computation-for-the-481-phase-input) | [Conditional theorem](NoThreeLine481/Archived481.lean) needs continuum angular bounds |

**(A)** is the external ordinary160 angular bound used with a local patch. The 1.573008 and 1.57802 designs use direct angular checks. [Counts of distinct configurations](HISTORY.md#configuration-counts) and [three explicit finite grids](HISTORY.md#finite-grids) answer separate questions.

## The corrected 1.57802 design

### Conditional Lean theorem for 1.57802 · 27 December 2026

The [standalone Lean project](docs/research-notes/shared-157802/lean/README.md) uses a finite sweep for the corrected two-clock table. [Node.target_of_cells](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) proves that `NTL157.Node.Certificates` implies [Target157802](docs/research-notes/shared-157802/lean/NTL157/Assembly.lean). Given those witnesses, every sufficiently large grid admits a set with no collinear triple and `157802 * n ≤ 100000 * s.card`. This theorem covers the rounded coefficient 1.57802. The longer decimal below belongs to the written argument. The Lean proof includes the filter estimates, the exact mass and the required line-load inequalities.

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

The **10 November 2026 English manuscript** uses the 481-phase input. The historical Lean audit below covers the snapshot taken at **2026-11-09 15:22:46 UTC (2026-11-10 00:22:46 JST)**.

## November 2026 English manuscript

The [36-page paper](docs/paper/481-phase/output/pdf/no_three_in_line_481_en.pdf) presents an ordinary computer-assisted mathematical proof that, for every sufficiently large integer `n`, there is a set in `{0,...,n-1}²` with no three distinct collinear points and at least `ceil(1501*n/1000)` points. [Sources, input, checkers and reproduction instructions](docs/paper/README.md) and a [complete ZIP](docs/paper/releases/no_three_line_481_complete_en_20261110.zip) accompany it.

Its mathematical argument includes the stopped process, saved-credit identity, uniform lattice comparison, common-stopping moment bounds, protected-clock concentration and all five stopping-loss estimates. The final application uses fixed moment orders and a fixed total loss budget `10^-5`. The concrete input mass is

```text
A = 3842853135627/2560000000000 = 1.501114506104296875.
```

For `n ≥ 2^24`, in addition to the sufficiently-large-`n` probability thresholds, the final exact comparison is

```text
(1 - 10^-5) * A * (1 - 2^-15)^2 - 1501/1000
  = 2165079963272809251797/274877906944000000000000000 > 0.
```

The proof concerns all sufficiently large integers, without parity or divisibility restrictions. A numerical threshold for the entire theorem has not been computed. No practical small-grid generation guarantee is asserted.

The new manuscript uses a **481-phase input**, replacing the earlier paper's 15,348-phase candidate. The [31-page conditional version](docs/paper/output/pdf/no_three_in_line_proof_draft_en.pdf) is retained as history. Its unresolved concrete-input status should not be copied forward as the status of the new mathematical manuscript.

This is a mathematical proof claim in a research manuscript. The probability lemmas are justified by the written arguments, not certified by the numerical program. There has been no independent human peer review and no complete Lean verification of the manuscript.

### Fresh finite computation for the 481-phase input

The new run built the checker from source and used **no cached phase results**. It evaluated all four direction families directly, without assuming reflection or type symmetry, using exact integer arithmetic with UBSan enabled.

| Check | Recorded result |
| --- | --- |
| Angular phases | All 481 accepted |
| Positive type/cells | All 242,176 covered; no missing, duplicate or failing cell |
| Accepted methods | 385 tube, 95 Farey, one global tube |
| Finite capacity rows | All 144 checked, including axes |
| Infinite-direction tail | All six type-pair bounds checked |
| Arithmetic and actual input reconstruction | 69 exact checks passed |
| Fresh accepted CSV comparison | All 481 byte-identical to the supplied dossier records |
| Fresh angular replay time | 1,355.4 seconds on the recorded GCC 13.3.0 / Ubuntu-WSL / four-thread environment |

The maximum angular upper bound is `93740574637267/93750000000000`, strictly below `9999/10000` by `50362733/93750000000000`. It occurs at reverse rank 205, type 2, microcell `(5,238)`.

The [final finite report](docs/paper/481-phase/verification/evidence/FINAL_REPORT.json), [complete phase summary](docs/paper/481-phase/verification/evidence/REPLAY_0_481.json), [execution provenance](docs/paper/481-phase/verification/evidence/EXECUTION_PROVENANCE.json), [output comparison](docs/paper/481-phase/evidence/replay_comparison.json) and [arithmetic ledger](docs/paper/481-phase/evidence/arithmetic.json) record these checks. The bundle contains the individual phase CSVs, logs, source and input. The reproduction driver requires a fresh output directory and rebuilds the executable.

These are complete finite execution checks for the new input. They are not a programmatic certification of the stochastic proofs, a human review, or a Lean proof of the final target. Source and output hashes establish identity and provenance; the paper's checker-soundness argument explains their mathematical use.

## Historical Lean snapshot

Use the [pinned archive and distribution check](docs/REPRODUCING.md#historical-snapshot) to reproduce the inventory behind these records.

### Established Lean interfaces in the fixed snapshot

**`NoThreeLine.Target` remains unproved in Lean.** The snapshot contains 3,242 modules / 839,734 source lines from its frozen audit. The descriptions below are reading aids; the actual hypotheses in the linked source determine each theorem's scope.

| Component | Scope established in Lean | Remaining restriction |
| --- | --- | --- |
| Rectangle and branch checking | Actual rectangle fields lead to rational branch checks, integral bounds and uniform margins; a small concrete example is included | Full formal numerical coverage remains incomplete |
| Sieve and lattice estimates | Finite pairwise-coprime odd-factor sieve, parity sums and uniform lattice/BV estimates reach the actual pair sum | Structural hypotheses and the large-n range remain explicit |
| Long-line and short-star risks | Repetitions, exceptional configurations, integral errors and combined tail estimates are connected to the actual process | A uniform deterministic root-deadline angular budget is an input |
| Saved credit and output | Expected cardinality equals exposure minus stopping/retirement loss, with extraction of a legal output | The identity alone does not give the numerical lower bound |
| Protected credit | History-dependent stopped exponential bounds, continuous one-phase tails and uniform bounds by `2*n^(-r)` for every fixed positive r | Horizon/direction/cap/gap constants, readiness and the large-n range remain explicit |
| Clock stopping | The one-phase estimates feed the actual finite schedule and frozen clock-cause smallness theorem | Frozen matching, chronology, duration caps and a fixed total-time bound are inputs |
| Tag stopping | General all-time/height estimates under explicit discrete-input slack | 99/112 concrete low-height rows are included in the historical formal route; its final assembly requires all 112 |
| Conditional 1.501n output | Five actual causes share the schedule and point law and imply the integer cardinality target | Concrete formal premises listed below still need to be supplied |

The concentration and output endpoints are [ProtectedCellOnePhasePowerTail](NoThreeLine/ProtectedCellOnePhasePowerTail.lean), [FrozenClockCauseSmall](NoThreeLine/FrozenClockCauseSmall.lean) and [FrozenFiveCauseOutput](NoThreeLine/FrozenFiveCauseOutput.lean). [ScheduleFiveCauseOutput](NoThreeLine/ScheduleFiveCauseOutput.lean) remains the general loss-assembly interface. These were included in the previous snapshot update; this paper publication does not newly formalize them.

### Historical Lean numerical coverage

The following counts belong to the **15,348-phase formalization route**, not the new 481-phase external replay:

- At benchmark **phase 15301**, 20 of 80 canonical reference leaves are certified, with their 80 of 320 symmetry images. The leaf indices are 47–50, 55–58, 65–68 and 72–79.
- This is one benchmark phase, not 25% of the complete 155,402-leaf certificate.
- The low-height capacity computation has 99 of 112 rows completed at the cutoff. The specified non-axis capacity table has 28 of 28 rows completed.
- Additional family checks for benchmark group 22–25 are included, but its final complete-leaf certificate is not; these do not increase the 20/80 count. [coverage.json](evidence/coverage.json) records the distinction.
- Full matching, accepted-union mass and all root-deadline pair bounds have not been assembled into a Lean proof of the target.

Lean literals in the data modules are build inputs. Their extraction is not certified by a general JSON-parser theorem. Proven lookup, field-matching and certificate statements must be used at their stated scope. The successful 481-phase C++/Python replay does not create new Lean proofs for these data or transfer automatically to the old formal input.

### Remaining work on the historical 15,348-phase route

The theorem `exists_uniform_accepted_frozen_output_of_inputs` supplies probabilistic estimates and loss assembly under concrete assumptions. To prove `NoThreeLine.Target` using the existing frozen interface, construct the required inputs for every sufficiently large `n` and discharge:

1. `RowAccepted i` for all 112 low-height rows.
2. Checked accepted phases matching the frozen reference, strictly increasing reference indices, phase-duration caps and a fixed total-time bound.
3. Actual board input mass at least a fixed `mass > 1501/1000`.
4. The actual normalized pair-sum bound at every used root's deadline, at most `a*log n`, with admissible fixed `0 <= a < d < gamma < 1` and `0 < zeta < 1-d`.

For the archived 481-phase route, see the [current Lean progress and remaining angular certificate](docs/FORMALIZATION_481.md).

The earlier one-phase concentration gap is no longer an unsupplied theorem premise in this Lean snapshot. Complete formal input assembly remains substantial work. A conditional output theorem is an interface, not the unconditional formal target. Corrections or necessary amendments to either the manuscript or the formalization should be recorded openly.

### What the Lean compilation evidence means

All 3,242 Lean sources retain their audited contents. The preceding snapshot update preserved the first publication's 3,148 sources and added 94 modules. This paper update changes neither set. Original successful compilation records and public, path-redacted logs remain in `evidence/`. The 24 early modules with local imports use a saved dependency-hash/timestamp audit instead of compile-time import-digest records; that difference is recorded per module.

Packaging checks source/log hashes and dependency closure. It does not regenerate every `.olean` or independently reconstruct the entire toolchain. Compiled Lean imports are not shipped. The bounded reproduction probes are reported in [publication-validation.json](evidence/publication-validation.json); a fresh rebuild of all modules on a second machine has not been performed. [Lean reproduction instructions](docs/REPRODUCING.md) remain separate from the paper's C++/Python replay instructions.

The project discloses substantial AI use, has no named author, and distributes original code and associated documents under the [MIT License](LICENSE). Historical research notes preserve earlier stages; inclusion alone does not formally prove their prose assertions.
