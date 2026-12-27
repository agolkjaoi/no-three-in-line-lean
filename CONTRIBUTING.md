# Contributing to the no-three-in-line project

[Overview](README.md) · [Verification status](STATUS.md) · [Open problems](OPEN_PROBLEMS.md) · [Reproduction](docs/REPRODUCING.md)

<a name="a-bounded-first-contribution"></a>

## First tasks for 1.57802

The [current draft](docs/research-notes/shared-157802/README.md) proposes the coefficient 1.57802. A review of one argument or a reproducible check of one part of the construction is useful on its own.

| Task | Start here | What to report |
|---|---|---|
| Check the corrected data | [Saved records and numerical replay](docs/REPRODUCING.md#external-replay) | Give the command, archive hash and coverage. Say whether you checked saved reports, recomputed 120 selected bounds or reran the full verifier. |
| Review a probability estimate | [Dependencies](docs/research-notes/shared-157802/AUDIT.md#1-which-arguments-apply) and [filtering proof](docs/research-notes/shared-157802/FILTER_LEMMA.md) | Trace one high-direction estimate through pruning to the sweep. State which hypotheses hold on the same draw and identify any missing step. |
| Check the geometry | [Enclosures](docs/research-notes/shared-157802/ENCLOSURES.md), [near-axis estimates](docs/research-notes/shared-157802/AXIS_PROOF.md) and [verifier](docs/research-notes/shared-157802/source/fullcheck/) | Pick a triangle and role. Compare the implemented rounding and interval bounds with the inequalities in the proof. Include the input and a way to repeat the check. |
| Prove a strip bound in Lean | [Standalone build](docs/REPRODUCING.md#standalone-lean-build) and [worked input for root 1680](OPEN_PROBLEMS.md#first-task-for-a-lean-contributor) | Prove the bound for one slope interval and connect it to `Shared.strip`. Identify the pieces still needed for the leaf score. |

The [Lean theorem](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean) assumes geometric cell certificates. The [open problems](OPEN_PROBLEMS.md) explain how a single strip estimate contributes to that goal and how to review the written probability argument separately.

## Language of research contributions

Include an English version of every new or revised research note, proof, audit and set of reproduction instructions. Readers should be able to check the claim in English, including the supporting lemmas, assumptions and limitations. Link the English text from the relevant overview. Japanese versions are optional. If an archived input includes essential material in another language, add an English companion and keep the archived bytes intact.

## Review information to include

- Give the exact statement, assumptions and dependencies. Identify what your contribution establishes and what remains open.
- For numerical work, include input provenance, acceptance conditions, coverage and the commands you ran.
- For Lean work, record the operating system, compiler version, Mathlib revision, modules built, commands and `#print axioms` output for the new theorems. Build the relevant dependencies first.
- Describe any AI assistance and the extent of human review accurately. Contributions can include corrections or unsuccessful checks with reproducible examples.

Keep the definitions of `Grid`, `NoThree` and `Target` intact. Keep the physical state, deadlines and probability measures aligned when combining stochastic lemmas. State every unresolved assumption explicitly. A weaker target or an added axiom cannot establish the requested theorem.

## Earlier constructions

[History of the bounds](HISTORY.md) · [481- and 715-phase formalization](docs/FORMALIZATION_481.md) · [Historical Lean audit](HISTORY.md#historical-lean-numerical-coverage)

<details>
<summary>Tasks for the root Lean project and earlier verification packages</summary>

| Construction | Suggested contribution |
|---|---|
| 481 phases | [Reproduce reverse rank 205](docs/REPRODUCING.md#reproduce-reverse-rank-205) or [rebuild and check all 481 phases](docs/REPRODUCING.md#the-481-phase-paper). Retain source, input and executable hashes, coverage and exact comparisons for all 242,176 positive typed cells. |
| 481-phase argument | Review the [moment estimates](docs/paper/481-phase/sections/04a_moments.tex) through the [tag bounds](docs/paper/481-phase/sections/04d_tags.tex), tracking the common stopping times, saved credits and point laws. |
| 481-phase certificate | Connect the integer data to the real chord bounds for one positive typed cell. The [full target](NoThreeLine481/Archived481.lean) needs `FineCellAngularCertificate archivedRanks481`. |
| 715 phases | Extend the lattice pair-sum estimate to sieve density $30397/50000$ and identify which [schedule hypotheses](docs/FORMALIZATION_481.md#expected-output-for-the-715-phase-parameters) remain. |
| Historical Lean snapshot | Review [concentration](NoThreeLine/ProtectedCellOnePhasePowerTail.lean) and [clock stopping](NoThreeLine/FrozenClockCauseSmall.lean), including readiness, uniform thresholds and frozen inputs. For geometry, extend [one group](NoThreeLine/Phase15301Group4750Risk.lean) with complete family coverage, risk aggregation and child containment. Avoid double-counting. |
| 15,348-phase assembly | Supply the [remaining inputs](HISTORY.md#remaining-work-on-the-historical-15348-phase-route) for [the output theorem](NoThreeLine/FrozenFiveCauseOutput.lean), including all low rows, schedule matching, mass and deadline pair bounds. |
| Reproduction tools | Test the [pinned snapshot](docs/REPRODUCING.md#historical-snapshot) or the [root build](docs/REPRODUCING.md#first-lean-build-on-a-new-machine) on a fresh machine. Improvements to [verification](scripts/verify_snapshot.py) and [build tooling](scripts/build_snapshot.py) should preserve the acceptance conditions. |

The [issue drafts](docs/ISSUE_DRAFTS.md) give additional starting points for these older constructions.

</details>

This is a hobby project. Forks, experiments and occasional contributions are welcome. Response times may vary.
