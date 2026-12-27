# A conditional Lean proof for the 1.57802 design

**27 December 2026 · Partial formalization · AI-assisted and unrefereed**

[Theorem](NTL157/NodeTarget.lean) · [Geometric assumptions](CELLS.md) · [Build and checks](#reproduction) · [Recorded audit](AUDIT.json) · [Original paper and external replay](../README.md)

For the [corrected table](paper/candidate.npz), Lean proves that geometric cell certificates imply at least $\lceil 1.57802n\rceil$ points with no three collinear on every sufficiently large $n\times n$ grid. The final statement in the namespace `NTL157.Node` is

~~~lean
theorem target_of_cells (h : Certificates) : Target157802
~~~

**The hypothesis remains open in Lean.** Each positive representative triangle needs a subdivision with valid chord estimates and a passing score for every relevant role at every leaf. The [external numerical replay](../source/review/replay.log) passed all 15,074,340 terminal triangles. Its saved method codes alone cannot establish those estimates in Lean. The [structural check](MIRROR.md) counts 15,106,123 required triangle and role pairs.

## Reading the proof

The [earlier English reduction](paper/PROOF.md) gives the argument in one file. The following guides track the formal version, including changes to that argument. For a bounded contribution, see [where to resume](#where-to-resume).

The statement in [Assembly.lean](NTL157/Assembly.lean) asks for a set in `Fin n × Fin n` with no three distinct collinear points and `157802 * n ≤ 100000 * s.card` for every sufficiently large integer board. Collinearity uses the integer signed area in the existing [Target.lean](NTL157/Target.lean). That module is an unchanged copy of the older 1.501 target and finite extraction lemmas, used here under the same namespace.

[The finite sweep theorem](NTL157/FiniteSweep.lean) proves an explicit size bound for any finite set of weighted sites with unique lines through distinct pairs. All of its tests concern the initial data. [SWEEP.md](SWEEP.md) and [BLOCKS.md](BLOCKS.md) give the English proof.

**Start with [CELLS.md](CELLS.md).** [Node.target_of_cells](NTL157/NodeTarget.lean) now derives the target from geometric cell certificates and passing finite scores. This includes signed face interpolation, cancellation at shared corners, error bounds for the quotient and an open-edge improvement of the strip scan. **The construction of these witnesses for the full corrected design is still open.**

[FOLD.md](FOLD.md) gives the cost calculation. [Fold.target_of_endpoints](NTL157/FoldTarget.lean) derives the target from uniform chord enclosures and passing scores on a subdivision. Lean now proves how to convert the geometric inputs to leaf bounds, including the 21-role compression, the upward rounding steps, direct quadratic integration, optional uniform strips and restriction of normalized scores to child triangles.

[MIRROR.md](MIRROR.md) describes the preceding step. [Mirror.target_of_half](NTL157/MirrorFixed.lean) reduces the angular test to supported pivots with $x>y$, preserving the original ordering at ties. [Mirror.target_of_forest](NTL157/MirrorTarget.lean) proves the target given verified leaf bounds in complete midpoint subdivisions for the positive root triangles in that half. The [saved-tree check](check_mirror.py) accounts for every required role test but leaves their angular inequalities unproved.

[KNOTS.md](KNOTS.md) gives the preceding reduction. [Knot.target_of_prices](NTL157/KnotActual.lean) proves `fixed.priced actual → Target157802`. The density, two phases, clocks and roles are fixed by literal data. The exact mass, all real line loads required by the theorem and the finite cover of omissions are proved. **The remaining input is a uniform angular bound at every supported real pivot.** The large angular computation remains external.

[ANGLES.md](ANGLES.md) explains the general theorem [Angle.target_of_static](NTL157/AngleStatic.lean) and the [triangular cover](NTL157/AngleCover.lean). The specialization [Knot.target_of_triangles](NTL157/KnotActual.lean) needs only a cover of the supported pivots, valid chord enclosures and the cost inequalities for the tiles.

The passage from these angular bounds to discrete risk is proved in Lean. The proof uses adjacent radial samples and a common quadrature for all primitive slopes and height cutoffs in each chart. [REFINEMENT.md](REFINEMENT.md) gives an earlier paper variant. [TUNING.md](TUNING.md) describes the next implication [Tune.target_of_pixels](NTL157/TuneTransfer.lean), which takes a grid risk bound and supplies the mass estimate, tie breaking, primes, windows, shared quadratic draw and all short and long tests. [Tune.target_of_geometry](NTL157/TuneTarget.lean) allows a more general deterministic grid input.

The preceding [GridLine.target_of_discount](NTL157/DiscountTarget.lean) and [RANGES.md](RANGES.md) give the internal reduction using the role-dependent primitive-height cutoff. The new construction discharges its auxiliary hypotheses.

The previous [labeled board theorem](NTL157/LabelTarget.lean) and [LIFTS.md](LIFTS.md) give the local high-pair comparison. Its weighted remainder and budget hypotheses are discharged by the new reduction.

The intermediate theorem is [GridLine.target_of_proxy](NTL157/ProxyTarget.lean). [EXCEPTIONS.md](EXCEPTIONS.md) gives the English proof. It replaces the high-line mean test by a comparison per actual group and a weighted cost test on the signed pivot tick and phase. The grid supplies the multiplicities. The mesh and divisibility costs are paid inside the proof. The earlier [bundled version](NTL157/PartnerTarget.lean) and [short-pair and shared-form proof](SHORT.md) remain available.

This builds on [GridLine.target_of_shifts](NTL157/ShiftTarget.lean). [SHIFTS.md](SHIFTS.md) explains how to subtract the large-coefficient kernel sum before estimating the averaged remainder. The simultaneous-shift and domain comparisons are proved for all four branches of the finite tests. [PatchTarget](NTL157/PatchTarget.lean) now constructs these domains and supplies the remaining bounds under the partition and role hypotheses.

The underlying weighted theorem is [GridLine.target_of_aggregate](NTL157/ScaleAggregate.lean). With the original layout, role bounds, mass and low-line slack, it suffices to bound **one weighted sum of failure probabilities** on the original board. A [pointwise version](NTL157/ScaleFinish.lean) is also available. [SCALES.md](SCALES.md) gives the hypotheses and proof. All sweep parameters and all three kinds of penalty records are constructed internally. **The angular input remains open in Lean.** No unconditional 1.57802 lower bound has been formalized.

[The grid proof](LINES.md) supplies the filtered field, line bounds and incidence estimates on the same draw. [FOUR_POINTS.md](FOUR_POINTS.md) and [REDUCTIONS.md](REDUCTIONS.md) document the supporting arguments. Section references follow the companion paper of 27 December.

## What compiles

| Scope | Checked content | Important boundary |
|---|---|---|
| A, finite losses | [Filter](NTL157/Filter.lean), [Moments](NTL157/Moments.lean) and [Handoff](NTL157/Handoff.lean) give the pivot loss, directional second moment, one common draw, a fixed tolerance and the integer conclusion | The later reductions supply these estimates under the stated inputs |
| B, pixels | [TunePixel](NTL157/TunePixel.lean), [TuneMissing](NTL157/TuneMissing.lean), [TuneSpan](NTL157/TuneSpan.lean), [TuneChords](NTL157/TuneChords.lean) and [TuneLines](NTL157/TuneLines.lean) convert continuous capacities, mass and boundary count into board estimates | The concrete plan now supplies these inputs to [PixelInputs](NTL157/TuneTransfer.lean) |
| B, clock and risk | [TuneClock](NTL157/TuneClock.lean), [TunePicture](NTL157/TunePicture.lean) and [TuneRisk](NTL157/TuneRisk.lean) construct ranks and identify the full discounted sum | [AngleTarget](NTL157/AngleTarget.lean) now derives the discrete inequality from angular enclosures |
| B, rational arithmetic | [Slack](NTL157/Slack.lean) proves the three-term telescoping lower bound for a billion terms, the two-node identity and its partition sum | Used in [AnglePrime](NTL157/AnglePrime.lean) and [AngleQuad](NTL157/AngleQuad.lean) |
| B, primitive slopes | [AnglePulse](NTL157/AnglePulse.lean), [AngleProducts](NTL157/AngleProducts.lean), [AngleReach](NTL157/AngleReach.lean) and [AngleFinish](NTL157/AngleFinish.lean) give the primitive sum, grouped count and angular risk | Requires valid bin bounds on the continuous cost |
| B and F, fixed plan | [AnglePlanFit](NTL157/AnglePlanFit.lean), [AnglePlanCut](NTL157/AnglePlanCut.lean) and [AngleStatic](NTL157/AngleStatic.lean) lift the same geometry to every grid | [KnotPieces](NTL157/KnotPieces.lean) and [KnotWalls](NTL157/KnotWalls.lean) supply these for the fixed plan |
| B, literal density | [KnotData](NTL157/KnotData.lean), [KnotVerify](NTL157/KnotVerify.lean) and [KnotTarget](NTL157/KnotTarget.lean) prove the exact mass and full low-direction line inequalities using packed integers and real interpolation | [The input comparison](check_knot.py) checks the correspondence of all four arrays with the pinned file |
| F, clock sharing | [KnotAligned](NTL157/KnotAligned.lean), [KnotTotal](NTL157/KnotTotal.lean) and [KnotBins](NTL157/KnotBins.lean) prove one total chord bound per triangle for early and late pivots | The bin bounds used in the external calculation still need Lean verification |
| F, reflection | [MirrorTie](NTL157/MirrorTie.lean), [MirrorCost](NTL157/MirrorCost.lean) and [MirrorBudget](NTL157/MirrorBudget.lean) preserve budgets under chart permutation and finite exceptions | [MirrorFixed](NTL157/MirrorFixed.lean) applies them to the literal table and clock |
| F, coverage | [MirrorScope](NTL157/MirrorScope.lean), [MirrorSplit](NTL157/MirrorSplit.lean), [MirrorMask](NTL157/MirrorMask.lean) and [MirrorTree](NTL157/MirrorTree.lean) cover the half-square pivots and retain every necessary role | Each tested band of each leaf requires a valid angular enclosure and six coefficient bounds |
| F, leaf bounds | [FoldMesh](NTL157/FoldMesh.lean) and [FoldSum](NTL157/FoldSum.lean) handle shared and direct integer costs. [FoldRoute](NTL157/FoldRoute.lean) permits parent restriction before testing | [Fold.Inputs](NTL157/FoldTarget.lean) asks for geometric enclosures, subdivisions and finite comparisons |
| F, cell certificates | [NodePlan](NTL157/NodePlan.lean) groups selected pixels and individual pieces. [NodeAxis](NTL157/NodeAxis.lean) and [NodeTrim](NTL157/NodeTrim.lean) prove two strip tests | [Node.Certificates](NTL157/NodeTarget.lean) requires valid geometric choices and passing scores over a full subdivision |
| F, verifier rules | [AngleDirect](NTL157/AngleDirect.lean), [AngleDual](NTL157/AngleDual.lean), [AngleBand](NTL157/AngleBand.lean), [AngleBlend](NTL157/AngleBlend.lean) and [AngleTriangle](NTL157/AngleTriangle.lean) give direct, shared and boundary-band costs and six Bernstein tests | The [tile theorem](NTL157/AngleCover.lean) requires the cover, uniform enclosure and price tests for the actual triangles |
| C, two-window count | [Tilt](NTL157/Tilt.lean), [Kernel](NTL157/Kernel.lean) and [TiltBound](NTL157/TiltBound.lean) prove the integer injection, strip bound, discrepancy, support, averaging, enlargement and normalized bound (B) | [MeshKernel](NTL157/MeshKernel.lean) bounds the original two-site averages at specified widths and slopes |
| D1–D2, one draw | [JointLift](NTL157/JointLift.lean), [Cyclic](NTL157/Cyclic.lean), [Intercept](NTL157/Intercept.lean), [Label](NTL157/Label.lean) and [Fibre](NTL157/Fibre.lean) identify the joint law and prove the exact passing-pivot expectation and label projection formulas | [TuneSetup](NTL157/TuneSetup.lean), [TuneSample](NTL157/TuneSample.lean) and [TuneDesign](NTL157/TuneDesign.lean) now construct the entire draw |
| D2 and A, slope plane | [Slope](NTL157/Slope.lean), [Plane](NTL157/Plane.lean), [Local](NTL157/Local.lean) and [Board](NTL157/Board.lean) supply unbiased masses and weighted zero mixed moments on one sample space | The grid supplies separation and the line alarm. The labeled reduction derives the mean input under the aggregate cost test |
| D3, one direction | [Covariance](NTL157/Covariance.lean), [Cancel](NTL157/Cancel.lean), [Factors](NTL157/Factors.lean), [Stride](NTL157/Stride.lean), [Variance](NTL157/Variance.lean), [TickTest](NTL157/TickTest.lean) and [LineVariance](NTL157/LineVariance.lean) give (V) for the original cyclic windows with fixed shifts and signed offsets | The grid application uses the single-draw aggregation below |
| D3, alarms | [Crowding](NTL157/Crowding.lean) and [Doubled](NTL157/Doubled.lean) give the same-class subtraction and a bound on the few-triple event. [Low](NTL157/Low.lean) and [Mark](NTL157/Mark.lean) give deterministic sufficient conditions on low and high lines | These intermediate statements are used in the common draw below |
| D3, four points | [FromPass](NTL157/FromPass.lean), [Tube](NTL157/Tube.lean), [NormalPrice](NTL157/NormalPrice.lean), [NormalCount](NTL157/NormalCount.lean) and [FourDraw](NTL157/FourDraw.lean) derive the expected count of triples with distinct nonzero residues from the same-role test | Applies to the role of the passing pivot and its signed residual |
| D3, high lines | [HighAlarm](NTL157/HighAlarm.lean), [HighRate](NTL157/HighRate.lean), [Absorb](NTL157/Absorb.lean) and [Rounded](NTL157/Rounded.lean) prove the sum over heights, the table-specific rate and a finite probability cutoff. The same rounded count bounds the load allowance | The grid supplies the segments and counts. [TuneGain](NTL157/TuneGain.lean) provides the table scales |
| D4, actual pairs | [AtlasMean](NTL157/AtlasMean.lean) and [AtlasGroups](NTL157/AtlasGroups.lean) count each earlier high pair once and bound the number of groups for each denominator | The weights are those of the supplied grid layout |
| D4, exclusions | [ExceptionWeight](NTL157/ExceptionWeight.lean), [ExceptionFee](NTL157/ExceptionFee.lean) and [ExceptionRate](NTL157/ExceptionRate.lean) give the summed mesh and arithmetic allowance | Uses the prime and logarithm cutoffs in [ProxyTarget](NTL157/ProxyTarget.lean) |
| D4, distinct labels | [AtlasRawWide](NTL157/AtlasRawWide.lean) and [ProxyPhase](NTL157/ProxyPhase.lean) give the exact wide mean and a local comparison on retained codes | Requires the phase factorization, scales and label data |
| D4, directions | [Excess](NTL157/Excess.lean) and [Anisotropic](NTL157/Anisotropic.lean) prove the mixed moment, exact count and uniformity of anisotropic forms, and the conditional excess estimate | The next rows supply the parallel classes and a summed allowance |
| D4–D5, short pairs | [ShortTests](NTL157/ShortTests.lean), [ShortRate](NTL157/ShortRate.lean), [ShortResidual](NTL157/ShortResidual.lean) and [ShortCommon](NTL157/ShortCommon.lean) eliminate the raw two-site product on the clear event and exclude distinct-label resonance at every denominator | [AtlasRawZero](NTL157/AtlasRawZero.lean) and [AtlasRawZeroCommon](NTL157/AtlasRawZeroCommon.lean) apply these to covered groups under the stated label hypotheses |
| D4, parallel classes | [PartnerSmall](NTL157/PartnerSmall.lean), [PartnerLarge](NTL157/PartnerLarge.lean) and [PartnerExcess](NTL157/PartnerExcess.lean) discharge the row estimate and bound the conditional positive part | Requires a displacement box excluding zero residues |
| D4, common draw | [PartnerTicks](NTL157/PartnerTicks.lean), [PartnerSite](NTL157/PartnerSite.lean), [PartnerBundle](NTL157/PartnerBundle.lean) and [PartnerBudget](NTL157/PartnerBudget.lean) give a summed bound at fixed accuracy on the original sample | [ProxyBox](NTL157/ProxyBox.lean) supplies box bounds for retained groups. [LabelShared](NTL157/LabelShared.lean) applies this bound using the lift below |
| D4, shared lift | [LabelCRT](NTL157/LabelCRT.lean), [MeshLift](NTL157/MeshLift.lean) and [AtlasLiftBox](NTL157/AtlasLiftBox.lean) extract the common integer shift even at a pivot of a different label | The draw must realize the CRT data at every site |
| D4, all groups | [LabelLocal](NTL157/LabelLocal.lean) supplies every local comparison and [LabelTarget](NTL157/LabelTarget.lean) constructs the proxy internally | [LabelDomains](NTL157/LabelDomains.lean) reduces the remaining test to a sufficient cover and weight bound |
| D5, middle and thin ranges | [RangeCut](NTL157/RangeCut.lean) and [RangeBoard](NTL157/RangeBoard.lean) pay for the omitted codes | Uses the logarithmic ratio and thin cutoffs |
| D5, tiling | [RayPatches](NTL157/RayPatches.lean), [RunCells](NTL157/RunCells.lean), [RunGlue](NTL157/RunGlue.lean) and [RunTiled](NTL157/RunTiled.lean) give the disjoint matched domains and the budget | Requires a partition and agreement of the keys with the grid rank |
| D5, discounted height | [HeightBudget](NTL157/HeightBudget.lean) and [DiscountTarget](NTL157/DiscountTarget.lean) charge each tile to the correct primitive height interval | The geometric estimate on that interval is still an input |
| D5, role tests | [RunRoles](NTL157/RunRoles.lean) reduces the arithmetic to representatives. [RoleCases](NTL157/RoleCases.lean) proves the exponent splits | [TuneValid](NTL157/TuneValid.lean) proves all tests for the implemented scales |
| D5, simultaneous shifts | [Phase](NTL157/Phase.lean), [Frequency](NTL157/Frequency.lean), [OverlapMixed](NTL157/OverlapMixed.lean) and [OverlapCases](NTL157/OverlapCases.lean) bound failure in the wide, common, simple and mixed cases | [TuneShift](NTL157/TuneShift.lean) supplies the four rule tests |
| D5, large coefficients | [ShiftDomain](NTL157/ShiftDomain.lean), [ShiftError](NTL157/ShiftError.lean) and [ShiftPiece](NTL157/ShiftPiece.lean) give the normalized kernel comparison with the boundary, sieve and sign costs | [RunFits](NTL157/RunFits.lean) supplies the domain conditions from the role tests |
| D5, grouped charges | [ShiftLaw](NTL157/ShiftLaw.lean), [ShiftBatch](NTL157/ShiftBatch.lean) and [ShiftTarget](NTL157/ShiftTarget.lean) subtract the grouped costs in the original outer average | [ShortTarget](NTL157/ShortTarget.lean) and [PartnerTarget](NTL157/PartnerTarget.lean) reduce this to a pointwise comparison and the remaining first moment |
| D6, selection | [Pairs](NTL157/Pairs.lean), [Rare](NTL157/Rare.lean) and [Clip](NTL157/Clip.lean) cap raw pair mass, remove slope multiplicity in the mean test, and select an array satisfying both the mass and risk requirements | The weighted reduction below derives the mean input and margins |
| D3, common draw | [LowLayout](NTL157/LowLayout.lean), [LowAlarm](NTL157/LowAlarm.lean), [PivotRole](NTL157/PivotRole.lean), [HighFamily](NTL157/HighFamily.lean), [Incident](NTL157/Incident.lean) and [Lines](NTL157/Lines.lean) derive the alarm frequency, complete line bounds and low risk from the two tests | Needs the role projections and factorizations. The numerical costs follow below |
| D3–D6, grid | [GridFamily](NTL157/GridFamily.lean), [GridDesign](NTL157/GridDesign.lean) and [GridTransfer](NTL157/GridTransfer.lean) construct rays and segments, verify modular alignment and separation, and supply the line estimates to the finite selection theorem | The support, ranking, window data and baseline budgets are inputs |
| E, grid inputs | [GridLegal](NTL157/GridLegal.lean), [GridRisk](NTL157/GridRisk.lean), [GridExact](NTL157/GridExact.lean), [GridLoads](NTL157/GridLoads.lean), [GridMoments](NTL157/GridMoments.lean) and [GridStart](NTL157/GridStart.lean) give the signed-area identities, exact site weights, heavy-line count and fourth moment | The line capacity transfer needs baseline slack |
| E, finite dynamics | [SweepState](NTL157/SweepState.lean), [SweepValid](NTL157/SweepValid.lean), [SweepAccounts](NTL157/SweepAccounts.lean), [SweepGross](NTL157/SweepGross.lean) and [SweepBoard](NTL157/SweepBoard.lean) give the updates, legality, line balances, conservation and terminal selection | The records used for selection are constructed below |
| E, one-step comparison | [Penalty](NTL157/Penalty.lean), [Charge](NTL157/Charge.lean), [ChargedLeaf](NTL157/ChargedLeaf.lean) and [AlarmParts](NTL157/AlarmParts.lean) bound the discounts for all three kinds of lists and aggregate payments by root | The next three rows supply the prefix sums and terminal witnesses |
| E, line records | [Omitted](NTL157/Omitted.lean), [LineAlarm](NTL157/LineAlarm.lean), [AllLines](NTL157/AllLines.lean), [LineRate](NTL157/LineRate.lean) and [TwoAlarms](NTL157/TwoAlarms.lean) prove coverage and sum over every incident line | Requires a line-load threshold and a depth |
| E, retirement | [HeavyCredit](NTL157/HeavyCredit.lean), [HeavyGrowth](NTL157/HeavyGrowth.lean), [Exclusion](NTL157/Exclusion.lean) and [RetirePart](NTL157/RetirePart.lean) give the threshold, fresh witnesses and full payment | Requires positive retirement levels and incidence counts |
| E, pair | [PairRules](NTL157/PairRules.lean), [PairTrigger](NTL157/PairTrigger.lean), [PairUpper](NTL157/PairUpper.lean) and [PairPart](NTL157/PairPart.lean) prove both prefix sums and the rate per root | Requires degree, peak and risk bounds |
| E, finite theorem | [BlockPlan](NTL157/BlockPlan.lean), [ThreeParts](NTL157/ThreeParts.lean), [FiniteSweep](NTL157/FiniteSweep.lean) and [StaticSweep](NTL157/StaticSweep.lean) cover all positive credits and specialize the three rates to the grid | The fixed-loss construction below supplies the tests |
| E, uniform costs | [FixedDepth](NTL157/FixedDepth.lean), [ScaleRetire](NTL157/ScaleRetire.lean), [ScaleLarge](NTL157/ScaleLarge.lean) and [ScaleTarget](NTL157/ScaleTarget.lean) give one common depth, a uniform retirement level and the full sweep cost for any fixed positive loss | Requires low-line slack and a logarithmic risk gap |
| A and D6, original data | [ScaleProfile](NTL157/ScaleProfile.lean), [ScaleMargins](NTL157/ScaleMargins.lean) and [ScaleRaw](NTL157/ScaleRaw.lean) derive the growth and filter bounds from role parameters and one raw tail test | Requires the design and geometric estimates |
| A and D6, averaging | [ScaleWeight](NTL157/ScaleWeight.lean), [ScaleTrim](NTL157/ScaleTrim.lean) and [ScaleAggregate](NTL157/ScaleAggregate.lean) give the mass loss, monotonicity under restriction and the implication to the target | [RangeTarget](NTL157/RangeTarget.lean) discharges this via the labeled board theorem given the new hypotheses |
| F, table arithmetic | [Table](NTL157/Table.lean), [Price](NTL157/Price.lean) and [Envelope](NTL157/Envelope.lean) prove the price comparison for all pivots from the 21 widths, including the residual upper envelope and the angular margin conversion | Needs the actual per-bin bounds and rounded price inequalities. No replay of the geometric subdivision is performed here |

The main implication and the separate mathematical lemmas are distinct. The root imports the whole library. An import alone does not mean the lemma is already used to prove the concrete inputs.

In the filter checkpoint, the capped test can reject more sites than the earlier per-line pruning test. Its own weighted loss estimate pays for every rejection. The [English argument](REDUCTIONS.md) explains this change in D6. The input table and the numerical claim are unchanged.

The [earlier reduction and 25 finite test suites](paper/README.md) are preserved as an earlier draft. Its statements about formalization describe that stage. Run `python -E -B -S paper/run_checks.py` from this directory to repeat its tests.

## Where to resume

The current input is [Node.Certificates](NTL157/NodeTarget.lean). [CELLS.md](CELLS.md) gives the proof, an inexpensive tightening of the near-axis tests and the remaining obligations.

1. Supply a complete geometric witness for each recorded method, including source coverage, valid faces, any omitted regions and the integer comparisons. The individual face, grouped-pixel and strip rules have soundness proofs.
2. Connect these witnesses to the root subdivisions and verify the actual scores. The saved tree tags alone do not determine the numerical arrays. A new search is unnecessary if the existing choices can be reconstructed and certified.

## Reproduction

This package has its own `lakefile.toml`, toolchain and manifest. From the repository root run

~~~text
cd docs/research-notes/shared-157802/lean
~~~

Run all commands below in that directory. The package includes an unchanged copy of the earlier `NoThreeLine` target definitions, so build it separately from the root libraries.

### Quick checks with Python 3.10 or later

~~~text
python -E -B -S verify_audit.py
python -E -B -S check_knot.py
python -E -B -S check_mirror.py ../ntl_157802_full_replay_20261225.zip
~~~

The [integrity check](verify_audit.py) compares source hashes, root imports, reported declarations, allowed axioms and input hashes with the recorded files. Expect 520 modules, 1,943 reports and 1,616 distinct declarations. The second command compares the literal table with the corrected data. The last compares all 120 tree files with the original ZIP and checks coverage and role masks. These checks use the Python standard library. They do not run Lean or evaluate the full angular inequalities. For that computation follow the [external replay instructions](../README.md#reproduce-the-checks).

### Lean build and audit

Lean 4.32.2 and Mathlib revision `905b95818eb32af7874a58b427f50c1711a5e96c` are pinned. A standard Lake project is provided. With the toolchain and network available the ordinary route from this directory is

```text
lake update
lake exe cache get
lake build NTL157
```

For the audit recorded here we used the **offline** route below with the existing built Mathlib cache and its Lake dependencies, matching the pinned revision. The Lake network route was not tested. For a portable offline run set `MATHLIB_PACKAGES` to the directory containing the built package checkouts, including `mathlib`. The default is `.lake/packages`. The compiler comes from `elan which lean` or the absolute `LEAN_BIN` environment variable. Python 3.10 or later suffices.

```text
python -E -B -S check.py --jobs 5
python -E -B -S check_data.py
python -E -B -S check_four.py
python -E -B -S check_grid.py
python -E -B -S check_sweep.py
python -E -B -S check_blocks.py
python -E -B -S check_scales.py
python -E -B -S check_shifts.py
python -E -B -S check_short.py
python -E -B -S check_exceptions.py
python -E -B -S check_lifts.py
python -E -B -S check_ranges.py
python -E -B -S check_tuning.py
python -E -B -S check_pixels.py
python -E -B -S check_refine.py
python -E -B -S check_angle.py
python -E -B -S check_plan.py
python -E -B -S check_knot.py
python -E -B -S check_mirror.py
python -E -B -S check_fold.py
python -E -B -S check_node.py
python -E -B -S check_window.py
```

The first command audits the whole project in dependency order, using a fresh output directory and the specified external libraries. It checks the compiler and Mathlib revision, rejects warnings and unexpected axiom names, and records the source hashes. It writes `build/AUDIT.json` and leaves the [recorded audit](AUDIT.json) unchanged. After a full run, compare the two records with `python -E -B -S verify_audit.py --compare`. The comparison allows platform differences in the compiler banner. The command `python -E -B -S check.py Filter Moments` checks only the named modules against an existing `build/`. After changing sources, perform a fresh full run before relying on a comparison.

The second command compares the literal widths and exact mass against the unchanged corrected `candidate.npz`. The script accepts its path or the [archived replay ZIP](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip) as an optional argument. It checks the hash before decoding the two numeric arrays. It does not verify the geometric certificate.

The third command runs [small integer checks](check_four.py) starting at the original one-label residual and fixing the intercept by the signed tick. It enumerates the anisotropic forms, three ticks and all projected slopes, with one representative plane vector per slope. For the two examples it checks 384,162 draws, 199,426 pairs in repeated classes and 492,692 unordered triples of distinct nonzero residues, including 8,834 comparisons with nonzero multiples of the period. These examples test the formulas and include half-open endpoints. They do not model an asymptotic board.

The fourth command runs [the grid checks](check_grid.py). It compares rank-ordered signed areas with the direction sums on boards of side 1 through 8, covering 8,568 ordered pairs of distinct sites and 1,005 risk comparisons. It also checks legality for every one of the 530 subsets of the boards of side 1 through 3.

The fifth command runs [the sweep checks](check_sweep.py). It traverses 955 states and 479 terminal paths on three small weighted examples. It checks the balances and conservation in exact rational arithmetic, including simultaneous updates on and off the common line. These tests do not certify large-board loss rates.

The sixth command runs [the two new witness examples](check_blocks.py). It checks a pair alarm at 13/100 with 18 prefix and exclusion cases, and retirement at exact equality after 10,000 misses using a closed product. The examples are described in [BLOCKS.md](BLOCKS.md).

The seventh command runs [rational checks of the scales and trimming](check_scales.py), including a fixed depth, exact equality in the weighted loss test and all 512 restrictions of a finite example.

The eighth command runs [the shift checks](check_shifts.py), including 37,800 exact tick counts, a failure example, and both signs of the translated domains.

The ninth command runs [the short and shared-form checks](check_short.py) for section 5 of [SHORT.md](SHORT.md).

The tenth command runs [the independent pair, exception and mesh checks](check_exceptions.py) for section 6 of [EXCEPTIONS.md](EXCEPTIONS.md).

The eleventh command runs the [CRT and lifted kernel checks](check_lifts.py) described in section 5 of [LIFTS.md](LIFTS.md).

The twelfth command runs the [signed tiling, primitive cutoff and role checks](check_ranges.py) described in Section 7 of [RANGES.md](RANGES.md).

The remaining commands check [role and scale arithmetic](check_tuning.py), the [density and 24 chord directions](check_pixels.py), [angular refinement](check_refine.py), [synthetic clock and chart examples](check_angle.py), [the actual plan](check_plan.py), [the literal arrays and packed line tests](check_knot.py), [the saved subdivisions](check_mirror.py), [direct and compressed costs](check_fold.py), [synthetic face and corner examples](check_node.py) and [sampled strip caps](check_window.py). See [CELLS.md](CELLS.md), [FOLD.md](FOLD.md), [MIRROR.md](MIRROR.md), [KNOTS.md](KNOTS.md), [TUNING.md](TUNING.md), [REFINEMENT.md](REFINEMENT.md) and [ANGLES.md](ANGLES.md) for their scope.

## Verification record

The recorded build used Windows x86-64. For this repository edition, all 520 Lean sources matched their recorded hashes. An incremental `python -E -B -S check.py NodeTarget NTL157` using the prior compiled dependencies reproduced the four reports in `NodeTarget` and the 327 reports at the root. All 21 Python checks above and the 25 suites in `paper/` passed. A separate two-module test exercised the clean-build output path. The following staged build is the source of the full audit.

The recorded audit used eighteen stages. A clean build compiled 91 submodules and the initial root. The first eight extensions added four, 24, 30, 22, 24, 31, 43 and 18 submodules. Stage ten added 34 submodules. Stage eleven corrected the high-risk hypothesis to preserve the geometric discount, adding one module and rebuilding 16 affected submodules. Stage twelve added the two table interface modules, checking hashes and axiom logs of all 322 reused submodules. Stage thirteen compiled 40 new modules and checked the hashes and axiom logs for all 324 reused submodules against the archived stage-twelve report. Stage fourteen rebuilt the 39 angular modules and checked the source hashes and axiom logs of the 364 reused submodules against the archived stage-thirteen report. Stage fifteen rebuilt all 35 new modules and checked the hashes and axiom logs of all 403 reused submodules against the archived stage-fourteen report. Stage sixteen rebuilt the 19 new modules, checking the hashes and axiom logs of all 438 reused submodules against the archived stage-fifteen report. Stage seventeen rebuilt all 19 added modules after checking hashes and axiom logs for the 457 reused submodules against the archived stage-sixteen report. Stage eighteen compiled 43 new modules in three batches of 33, nine and one. It compared the source hashes and axiom reports of the 476 reused submodules with the stage-seventeen archive, then rechecked the preceding batches before building the final root. Each stage rebuilt the root in a fresh directory with the previously checked dependencies and pinned external libraries. The full audit command above rebuilds the final set in one clean run. The audit includes 1,943 axiom reports across 520 modules including the root, covering 1,616 distinct declarations. Two reports come from the reused Target module and 327 are repeated at the root. The reports use only `propext`, `Classical.choice` and `Quot.sound` or a subset. The audit parser also records Lean’s message for a theorem using no axioms as an empty list. No custom axioms, admitted proofs or native decision procedures are used. The counts refer to declarations with explicit axiom reports. All source declarations were elaborated during the build.
