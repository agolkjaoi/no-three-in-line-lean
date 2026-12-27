# Lean progress for the 481- and 715-phase constructions

`NoThreeLine481` contains work checked after the 3,242-module snapshot. It imports the relevant snapshot results. The archived 481-phase route targets `ceil(1.501 n)` for all sufficiently large grids. The [715-phase reduction](#expected-output-for-the-715-phase-parameters) gives a conditional result for `ceil(1.51206 n)`.

## Checked milestones

### Theorem 1.1 for finite rectangular schedules

`RectangularSchedule.theorem_1_1` proves the analytic reduction for the original stopped process. Fix the time partition, open rectangular cells, four parity rates in $`[0,1]`$ and the sieve before choosing $`n`$. If their terminal line capacities have the prescribed slack and the angular risk stays below $`r_* < d`$ at every used root's deadline, then the output is always legal, $`\mathbb E|S_n|/n\to A`$, and every sufficiently large $`n`$ admits a legal set of size at least $`cn`$ for each fixed $`c < A`$. The statement also covers an empty time partition. [Manuscript theorem](paper/481-phase/sections/01_overview.tex) · [Lean statement and admissibility](../NoThreeLine481/ManuscriptReduction.lean) · [Compiler and axiom record](../evidence/481-progress/NoThreeLine481.ManuscriptReduction.json)

- The capacity is the major-coordinate chord of the two terminal parity fields divided by twice the primitive height. Open cells already vanish on their edges. The `GridAligned` condition says that any explicitly erased grid lines also avoid their interiors. This gives the same capacity on axis lines lying on a cell boundary. The risk integrates all four fields to the same root's last-use time. [Field identities](../NoThreeLine481/ManuscriptReduction.lean)
- The continuum hypotheses give the lattice line and pair bounds uniformly in the root. The area Riemann sums converge to one quarter of the four terminal parity integrals. The sieve accepts any finite set of pairwise coprime odd integers greater than one with its prescribed density majorant. [Board geometry and mass](../NoThreeLine481/FractionalGeometry.lean) · [Finite sieve](../NoThreeLine481/FiniteSieveTransfer.lean)
- Each phase mask is the sum of at most four weighted parity pieces per rectangle. Estimates on the ordinary-line credits and designated-line clocks use these pieces as observations on the same board path. The exact expected-loss identity then gives convergence for the original fractional rates and deadlines. [Weighted ordinary lines](../NoThreeLine481/WeightedTag.lean) · [Weighted designated clocks](../NoThreeLine481/WeightedClock.lean) · [Output, expectation and existence](../NoThreeLine481/AnalyticReduction.lean)

For a particular coefficient such as $`1.55045`$, a Lean application must also construct its schedule, verify these continuum inequalities and prove that its mass exceeds the coefficient. The external replay supplies separate computational evidence for that input. [Two-stage construction and replay](paper/triangle-155045/README.md)

The local check rebuilt the ten modules of the new proof and the library entry point with Lean 4.32.2. Source and object hashes matched the archived records for all 1,206 previously compiled project modules in the theorem's import closure. A second kernel pass replayed the ten new modules together over their prior imports. The theorem's axiom report lists `propext`, `Classical.choice` and `Quot.sound`. A checkout with the pinned dependencies can build this theorem alone using `lake build NoThreeLine481.ManuscriptReduction`. [Build record](../evidence/481-progress/NoThreeLine481.ManuscriptReduction.json) · [Axiom report](../evidence/481-progress/NoThreeLine481.ManuscriptReduction.txt)

### Earlier milestones

- [Numerical margin](../NoThreeLine481/NumericalMargin.lean) proves the exact rational margin in Section 10, converts the manuscript's lattice mass estimate to a fixed mass floor for `n ≥ 2^24`, and converts the retained exposure bound to the integer cardinality inequality. The lattice mass and retention bounds are explicit hypotheses.

- [Ordinary-line capacity rows](../NoThreeLine481/CapacityRows.lean) certifies all 112 low-height rows of the common coarse capacity table. It adds 13 integer checker proofs and assembles them with the previously checked rows into a single theorem on every row.

- [Binary phase refinement](../NoThreeLine481/PhaseRefinement.lean) turns a list of fractional exposure phases into a finite schedule of binary masks. For each phase the construction uses the successive differences of its sorted positive weights. It preserves the total schedule duration and the terminal exposure at each point.

- [Conditional output theorem](../NoThreeLine481/BinaryOutput.lean) combines the five stopping bounds for any finite binary schedule. The [clock bound](../NoThreeLine481/BinaryClock.lean) is uniform over schedules of fixed phase count and bounded total time with strict designated-line capacity slack. The output theorem requires terminal line capacities and board mass, together with a discrete pair-sum bound at each root’s deadline. A family supplying these inputs for all sufficiently large boards implies `NoThreeLine.Target`.

- [Terminal field](../NoThreeLine481/FineGridOutput.lean) supplies the mass and both line capacities for any binary schedule realizing the manuscript’s terminal field. The [mass proof](../NoThreeLine481/TerminalMass.lean) evaluates the 1,024 common coarse weights in the kernel and controls the erased fine-grid lines. The [capacity proof](../NoThreeLine481/TerminalCapacity.lean) transfers the certified coarse bounds to the actual lattice line sums. The pair-sum premise is still explicit.

- [Ranked phase construction](../NoThreeLine481/RankedPhases.lean) realizes an arbitrary single-use rank assignment with a fixed number of binary layers and exact terminal exposure. The [deadline proof](../NoThreeLine481/PhaseDeadline.lean) bounds the discrete pair sum at a refined root deadline by the pair sum at the original phase endpoint. The [angular transfer](../NoThreeLine481/AngularTransfer.lean) absorbs the uniform lattice error when there is strict angular slack.

- [Archived 481-phase instance](../NoThreeLine481/Archived481.lean) proves the final target from a single geometric hypothesis. For every positive typed fine cell, its squared-chord risk at the archived rank endpoint must be at most `9999/10000` throughout the cell. The theorem constructs a binary schedule, permitting idle subphases to keep the number of layers uniform across boards. The [rank generator](../scripts/check_481_rank_literal.py) matches all 262,144 archived entries and 1,024 coarse weights. The [Lean runtime check](../scripts/check_481_rank_decoder.lean) independently reads the archived rank file and compares all 262,144 decoder outputs.

- [Angular checker lemmas](../NoThreeLine481/IntegerSlice.lean) show that integer endpoint and knot maxima at a positive slope bound the real chord throughout a root interval. The [chart proof](../NoThreeLine481/ReplayCharts.lean) uses the external checker’s four coordinate maps. [Bin and acceptance arithmetic](../NoThreeLine481/AngularPrices.lean) assembles certified bin prices into the cell risk bound. The [Farey partition](../NoThreeLine481/FareyPartition.lean) checks the 19,948 intervals at order 256 in the kernel, and [angular estimates](../NoThreeLine481/AngularBounds.lean) supply separate real bounds for tubes and positive Farey bins under their stated geometric premises.

- [Farey bin geometry](../NoThreeLine481/FareySecant.lean) proves the real chord bound throughout a closed root box on a positive Farey bin from its endpoint bounds. It also proves the first bin’s constant bound from the first positive endpoint. The hypotheses state the integer grid of the vertices and the endpoint chord inequalities.

The [compilation records](../evidence/481-progress/) identify the modules and their axiom reports. The checks used the pinned Lean toolchain and saved local compiled dependencies. To rebuild the entry module in a Lake checkout, run `lake build NoThreeLine481`.

The unconditional `NoThreeLine.Target` remains open in Lean. Its remaining premise on this route is `FineCellAngularCertificate archivedRanks481`, the continuum angular bound for every positive typed fine cell. The published C++ replay checks those inputs externally. The remaining Lean work is to bind the checker’s corner and tube data to the real bounds and certify the complete per-cell integer computations.

## Expected output for the 715-phase parameters

For a fixed positive number of binary phases, let $`A_n`$ be the board's normalized input mass and $`S_n`$ the selected set under the actual board clock law. For each tolerance $`e>0`$, all sufficiently large boards satisfying the deterministic bounds obey the inequality

```text
(1 − e) A_n ≤ E[|S_n|] / n ≤ A_n.
```

Thus if $`A_n`$ tends to a finite $`A`$, the expected loss in point count is $`o(n)`$. Every fixed coefficient below $`A`$ is attained on every sufficiently large board. The number of phases, total time bound, directions and guard parameters are fixed as the board grows. Masks and durations may depend on the board. The proof makes the five retirement probabilities small at every used root and uses the exact cardinality identity under the original clock measure. [Discrete reduction](../NoThreeLine481/DiscreteReduction.lean) · [Variable-capacity tail estimates](../NoThreeLine481/VariableCapacityTails.lean)

For the December parameters, a family of binary boards must meet four conditions for all sufficiently large $`n`$.

- The total duration is at most 2000.
- Normalized terminal loads are at most 1.9945 on designated lines and 0.8 on ordinary lines through each root (excluding the root on ordinary lines).
- The normalized pair sum at each used root's deadline is at most $`0.9999997\log n`$.
- The normalized board mass tends to the published exact mass.

Under these conditions Lean proves convergence of the mean and the integer bound `75603 * n ≤ 50000 * S.card` with `NoThree S`. The guard is $`K=1.995`$. The inequalities leave strict gaps above the published continuum bounds. [715 parameter specialization](../NoThreeLine481/Reduction715.lean) · [Published bounds and mass](paper/715-corollary/README.md)

Two reusable transfers handle finite-board errors. Equality of the terminal exposure to a fixed masked rectangular field gives mass convergence to one quarter of its four parity integrals. Domination by a fixed rectangular field with strict designated and ordinary chord bounds gives the two discrete line bounds. Both estimates are uniform in the board size and the line estimate is uniform in the root. [Terminal-field transfers](../NoThreeLine481/TerminalFieldReduction.lean)

The published 715-phase input uses $`D_*=30397/50000`$. The general theorem accepts this choice given a finite sieve of density at most $`D_*`$. Applying it to those rates still requires encoding the retained cells and verifying the sieve density, mass, terminal capacities and root-deadline inequalities for the actual schedule. The earlier binary route instead compares deadlines after phase refinement. [General finite-sieve transfer](../NoThreeLine481/FiniteSieveTransfer.lean) · [Binary deadline comparison](../NoThreeLine481/PhaseDeadline.lean) · [715 construction and sieve](paper/715-phase/README.md)
