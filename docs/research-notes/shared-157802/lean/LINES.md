# From one draw to weighted points on the integer grid

**Local proof note for the corrected 1.57802 data.** The statements below are finite. The main entry point for the filter is `Design.exact_selected` in [GridExact.lean](NTL157/GridExact.lean). [GridStart.lean](NTL157/GridStart.lean) adds the two incidence estimates for the start of Part E. The theorem `target_of_exact_inputs` still assumes a family of designs, numerical and analytic bounds and a construction of the sweep. [SWEEP.md](SWEEP.md) and [BLOCKS.md](BLOCKS.md) construct the process and all three penalty families. [SCALES.md](SCALES.md) derives the large-board costs from the original data and gives a weighted alternative to the pointwise mean test.

## 1. The statement at one board size

Work on $`G=\{0,\ldots,n-1\}^2`$. A [design](NTL157/GridDesign.lean) fixes the support $`S\subseteq G`$, a rank injective on $`S`$, nonnegative original weights $`b_j\le C/n`$ on the board, roles $`r(j)`$ and budgets $`A_x,B_x,T_x`$. In the intended application $`b_j=0`$ outside $`S`$. A design also contains finite cyclic windows, the common sampling space and the projection data described below. Set

```math
U^{128}=n,\quad U\ge3,\qquad H=\lfloor U^{12}\rfloor,\qquad
P_r=M/k_r,\qquad h_* = 4qC/U .
```

Here $`q`$ counts **roles**, so the intended value is 21. Roles sharing one of the nine labels may have different windows. In this note $`\epsilon`$ is the loss tolerance used in Lean, distinct from the geometric slack in the paper.

Under `Design.Margins ε` and `Design.Estimates μ ε` with $`\epsilon>0`$, there is one array $`f\ge0`$ supported on $`S`$ with

```math
\sum_{x\in S} f_x>(\mu-3\epsilon)n .
```

* At a positive site $`x`$ of role $`r`$,
  $`f_x=b_xP_r/2\le CP_r/(2n)`$ and $`f_x\le 1/(2U)`$.
  The first bound retains the exponent of the individual role.
* Every tested line of height at most $`H`$ carries at most its original load plus $`1/U`$. At greater height the whole load is at most $`h_*`$.
* For each $`x`$ with $`f_x>0`$,

  ```math
  \sum_{\substack{z\prec y\prec x\\y,z\in S\\ \det(y-x,z-x)=0}} f_y f_z
  \le A_x+B_x+3T_x .
  ```

  The sum charges each unordered pair once. It is taken on the same field that obeys the complete line bounds.

The next sections state the hypotheses and derive these conclusions. For the two longer counting lemmas see [the cyclic variance proof](REDUCTIONS.md) and [the four-point proof](FOUR_POINTS.md).

## 2. Lines, ranks and the area predicate

Use a primitive $`D=(a,b)`$ with $`b>0`$ or $`b=0 < a`$, height $`h=\max(|a|,|b|)`$, and
$`\ell(x,D)=G\cap(x+\mathbb Z D)`$. Use both signs of the integer offset. The ranges $`1\le h\le H`$ and $`H < h\le n`$ are disjoint.

The difference of two distinct grid points has a primitive representative after division by the signed gcd. If $`y-x=jD`$ with $`j\ne0`$ and $`z-x=(u,v)`$ is parallel, then $`av=bu`$. Choose $`s,t`$ with $`sa+tb=1`$. Now $`z-x=(su+tv)D`$. This also treats the axes. Two primitive representatives on the same line are integer multiples of each other by the same identity, hence equal by the sign convention. Any nonzero offset obeys $`|j|h < n`$, and the difference of two offsets satisfies the same bound. The segment therefore fits the span $`N_h=\lfloor n/h\rfloor`$ even when the pivot lies between the endpoints. The index map on a line is injective. At height $`h`$ there are at most $`(2h+1)^2-(2h-1)^2=8h`$ directions. See [GridPair](NTL157/GridPair.lean), [GridSpan](NTL157/GridSpan.lean) and [GridShell](NTL157/GridShell.lean).

A primitive direction is nonzero modulo every prime by Bézout. Distinct directions of height at most $`n`$ have nonzero determinant of magnitude at most $`2n^2`$. We take $`M`$ prime, $`n < M`$, $`8n^2\le M`$, so the directions required for the conditional second moment remain nonparallel modulo $`M`$. [GridParallel](NTL157/GridParallel.lean) proves this before the random draw.

For a fixed $`x`$, let $`S_x=\{y\in S:y\prec x\}`$. The implementation uses $`\ell(x,D)\cap S_x`$ as predecessors. In the double sum over pairs choose first $`y\in S_x`$. It fixes a unique direction and the second point belongs to that line exactly when the signed area vanishes. Division by two removes the two orders of a distinct pair. Alternatively injectivity of rank assigns it to the unique order $`z\prec y`$. This proves [`area_eq`](NTL157/GridRisk.lean) and [`ordered_eq`](NTL157/GridExact.lean) for arbitrary real weights. The unweighted predicate [`noThree_iff_lines`](NTL157/GridLegal.lean) equates the original signed-area definition of legality with occupancy at most two on each tested line through an occupied site. This last equivalence works for every choice of the splitting height.

## 3. Low lines with two errors

Let $`L`$ be the positive common cyclic period. There is one uniform draw of an intercept modulo $`L`$, external data $`e\in E`$ and a slope vector $`V\in\mathbb F_M^2`$, with $`E`$ finite and nonempty. Site $`j`$ tests its residual, the intercept plus an external offset and the additive lift of $`j\cdot V`$. Its role $`r`$ has prime $`p_r\ne M`$ and integer width $`k_r`$ with $`8n\le k_r`$, $`4k_r\le M`$. For a common positive integer $`B_0`$ the period $`B_0 M p_r`$ divides $`L`$, and the radius is $`B_0 p_r k_r`$. The residue test uses the signed half-open interval $`[-B_0 p_r k_r,B_0 p_r k_r)`$. The lift projects to the prescribed [joint lift](NTL157/JointLift.lean) on each such period. These are data of [`Layout`](NTL157/LowLayout.lean). The raw weight is $`b_jP_r/2`$ on a hit and zero otherwise.

Recenter the intercept at the pivot $`x`$ and fix its passing residual $`u`$ and $`e`$. On a line through $`x`$ the residual at offset $`i`$ is the fixed shift $`u+\mathrm{offset}_{x+iD}(e)-\mathrm{offset}_x(e)`$ plus the lift of $`i(D\cdot V)`$. For each low direction take the raw load minus the original load on two sets

1. the predecessors on the line, with error $`e_D`$,
2. the entire line with $`x`$ omitted, with error $`e'_D`$.

Both exclude offset zero. The [one-role variance](NTL157/LowRole.lean) bounds the mean square of either role contribution by
```math
8C^2P_r L_n N_h/n^2,\qquad L_n=\lfloor\log_2 n\rfloor+2 .
```
Indeed normalize the original weights by $`C/n`$ and use the cyclic covariance inequality with compensation $`P_r/2`$. [LowShift](NTL157/LowShift.lean) and [LowLayout](NTL157/LowLayout.lean) realize these inputs using the signed indices.

Use $`P_r\le W U^{112}`$, $`C>0`$, $`W\ge0`$. Cauchy's inequality for the sum of roles costs at most $`q^2`$ times this common bound. Add the two mean squares and sum over heights using $`8hN_h\le 8n`$. The **single low alarm** is

```math
4U^2\sum_{D:\,h\le H} (e_D^2+(e'_D)^2)>1 .
```

By Markov its probability, conditional on $`u,e`$, is bounded by
```math
\frac{512q^2C^2W L_n}{U^2}
\le \frac{132\cdot512 q^2 C^2 W}{U}.
```
For the logarithm use $`U\le2^{\lfloor U\rfloor}`$ and $`n=U^{128}`$. The two errors and the roles need no independence. See [TwoErrors](NTL157/TwoErrors.lean), [LowSum](NTL157/LowSum.lean), [LowAlarm](NTL157/LowAlarm.lean) and [LowPlan](NTL157/LowPlan.lean).

### What the same alarm pays for

Let $`G_D`$ be the original predecessor load, $`P_D`$ its distinct-pair mass and $`D_D`$ the sum of squares of the individual original weights. Then $`G_D^2=2P_D+D_D`$. The predecessor pair mass $`P'_D`$ after any deletions is at most $`(G_D+e_D)^2/2`$. For $`\eta=1/U`$ this gives
```math
2(P'_D-P_D)\le 2\eta P_D+(1+\eta)D_D+(1+1/\eta)e_D^2.
```
With at most $`2N_h`$ nonzero offsets, the sum of the $`D_D`$ is at most $`16C^2H/n`$. Hence, if the original low risk is at most $`A_x`$, the total increase at a pivot passing the low test is at most half of

```math
\operatorname{lowCost}(x)=2A_x/U+(1+1/U)16 C^2 H/n+(1+U)/(4U^2).
```

The numerical hypothesis is $`\operatorname{lowCost}(x)\le2T_x`$. This proof uses the baseline risk directly and avoids a separate harmonic estimate on $`\sum G_D^2`$. See [LowDiag](NTL157/LowDiag.lean) and [LowRisk](NTL157/LowRisk.lean).

The other error is at most $`1/(2U)`$ in absolute value on each low line. The pivot weight itself is at most $`CP_r/(2n)\le 1/(2U)`$ because $`CW\le U^{15}`$. This proves the whole-line bound at any surviving pivot. For a line based at an empty site, either its final load vanishes or one can reanchor it at a positive site. Subtraction of offsets preserves the line exactly.

## 4. High lines on the same draw

The additional width assumptions for each role are
```math
p_r>2,\quad p_r/P_r\le1,\qquad
p_r^2/P_r\le YU^8,\qquad (P_r/p_r)^2\le ZU^{112},
\qquad W\le U^{15},\quad Y,Z\ge0 .
```
The symbol $`Y`$ here plays the role of $`W`$ in [the four-point note](FOUR_POINTS.md). With $`m_r=\lceil n/(UP_r)\rceil`$, the high alarm at $`x`$ asks whether **some** high line through $`x`$ contains more than $`4m_{r(x)}`$ positive raw weights of its role. This test and the low alarm read the original draw. They are combined by disjunction before the final risk test.

For a fixed $`r`$, [`FormData`](NTL157/PivotRole.lean) requires a bijection $`E\simeq F_r\times\mathcal Q_r`$ with $`\mathcal Q_r`$ the set of anisotropic binary quadratic forms modulo $`p_r`$. At each site of this role, its offset modulo $`B_0 M p_r`$ must be a common drift minus the lift of the form evaluation at the reduced grid position. The drift may depend on the entire external sample. The bijections are required one role at a time. No product over independent roles is used.

At a fixed passing residual $`u`$, project it to its signed tick. Recentring at the pivot cancels the common drift of its role. Each positive raw weight of that role then maps, by its signed offset, to a hit in the single-role experiment. The latter can count extra hits, which is safe in the upper bound. The [grid construction](NTL157/GridFamily.lean) supplies the exact span, offset injection and the two modular displacements on every incident segment. Hence the high alarm is covered pointwise by the union used in the four-point count. Summing over the factorization of $`E`$ gives, at fixed $`u`$, the upper probability

```math
\frac{(16\cdot1179648/3)(Y+1)+4096Z}{U}.
```

See [HighFamily](NTL157/HighFamily.lean), [Covered](NTL157/Covered.lean) and [OuterForm](NTL157/OuterForm.lean). For deterministic load, every role with any positive surviving mass on a given line had at most $`4m_r`$ positive raw weights there. Since $`UP_r\le n`$ we have $`m_r\le 2n/(UP_r)`$. Thus $`4m_r CP_r/(2n)\le4C/U`$. Summing over the roles gives $`h_*`$. See [RoleCap](NTL157/RoleCap.lean).

[Incident](NTL157/Incident.lean) charges first the low alarm and then the part of the high alarm still unpaid. Averaging over passing residuals leaves the upper bound

```math
\operatorname{lineCost}=
\frac{132\cdot512 q^2 C^2 W+
(16\cdot1179648/3)(Y+1)+4096Z}{U}.
```

The hypothesis $`\operatorname{lineCost}\le\epsilon/6`$ gives the alarm field of `Plan.Bounds`. The deterministic low-risk and high-load fields follow from the same tests. [Lines](NTL157/Lines.lean) and [LineTransfer](NTL157/LineTransfer.lean) assemble all three facts without any independence between the two alarms.

## 5. The remaining mean input and selection

Fix $`x\in S`$. At each passing residual $`u`$ and external sample $`e`$ let $`M_x(u,e)`$ be the sum of the raw predecessor-pair means over high directions, averaging just the slope. Write $`\langle\cdot\rangle_x`$ for the uniform average over such $`u,e`$. The open [`MeanInput`](NTL157/LineTransfer.lean) asks for $`d < T_x`$, an event $`D`$ and a nonnegative function $`F`$ such that

```math
M_x\le B_x+d+F\quad\text{off }D,\qquad
\langle F\rangle_x+(T_x-d)\Pr_x(D)\le (T_x-d)\epsilon/6 .
```

This is the normalized form of the finite sum condition. It implies $`\Pr_x(M_x>B_x+T_x)\le\epsilon/6`$. The other inputs of `Estimates` are
```math
(\mu-\epsilon)n\le\sum_{j\in S} b_j\le 2n,\qquad
T_x>0,\quad B_x\ge0,\qquad
(h_*^2/2)(B_x+T_x)\le(\epsilon/6)T_x^2 .
```

As in [D6](REDUCTIONS.md), cap each raw high pair sum at $`h_*^2/2`$. This dominates the final pair sum by the load bound, even when other line tests delete additional sites. Pairwise independence of the slope coordinates suffices for the weighted second moment. Retain the unalarmed sites whose sum of capped values is at most $`B_x+2T_x`$. The three weighted losses together cost at most $`\epsilon b_x/2`$ per site. Summing gives at most $`\epsilon n`$ loss in expectation, so some draw exceeds the claimed $`(\mu-3\epsilon)n`$ threshold. Each positive site retains its exact compensated weight because both deletions use a zero-or-keep rule. This gives the stronger `Exact` conclusion from [GridExact](NTL157/GridExact.lean), without any random variables in the sweep premise.

## 6. Entering the sweep

Fix the selected $`f`$ and a pivot $`x`$, and let $`w_D`$ be the full load on $`\ell(x,D)`$. If all original low loads are at most $`T-\xi`$ and $`1/U\le\xi`$, $`h_*\le T`$, then all tested loads are at most $`T`$. This is [`capacity`](NTL157/GridLoads.lean). For $`s\ge\max(2/U,h_*)`$ put $`S_s=\{D:w_D>s\}`$. There are no high directions in $`S_s`$. A low line has at most $`2\lfloor n/h\rfloor+1\le3n/h`$ sites. Thus

```math
w_D\le3C/h+1/U,\qquad
D\in S_s\Longrightarrow w_D\le 6C/h.
```

Put $`K=6C`$. The largest height $`J`$ among the heavy directions satisfies $`Js\le K`$. Summing at most $`8J`$ directions at each of $`J`$ heights gives $`|S_s|s^2\le 8K^2`$, also valid for the empty set. Further,
```math
\sum_{D\in S_s}w_D^4
\le 8K^4\sum_{h=1}^J h^{-3}
\le 16K^4
```
by bounding $`h^{-3}`$ by $`h^{-2}`$ and reusing the [height tail](NTL157/HeightSum.lean). [GridMoments](NTL157/GridMoments.lean) proves the two sums, and [`sweep_start`](NTL157/GridStart.lean) gives these conclusions for **every** pivot and admissible threshold on the **same** selected board. The bounds over directions also cover the smaller family of actual lines determined by at least two surviving sites.

## 7. What this leaves open

* Construct the large-board data of `Design`, including its common moduli, projected offsets and form factorizations. Check the width bounds, low-line slack and baseline mass from the corrected design.
* Prove the [weighted tail estimate](SCALES.md) for the unmarked high risk, or its pointwise alternative. [SHIFTS.md](SHIFTS.md) reduces this further to the remainder after the D5 domain comparisons. The two line alarms alone do not bound that remainder. The resulting `MeanInput` and all sweep tests are derived internally.
* Connect the polygonal and angular input to the certificate. The external subdivision is unchanged. Its complete replay is outside this Lean checkpoint.

At $`\epsilon=1/500000000000`$, the conditional theorem [`target_of_exact_inputs`](NTL157/GridExact.lean) uses the [fixed arithmetic](NTL157/Handoff.lean)
```math
\mu-5\epsilon-\frac{157802}{100000}
=\frac9{2560000000000000},
\qquad \mu=\frac{4039731200025609}{2560000000000000}.
```
Neither the existence of the required data for every sufficiently large $`n`$ nor the unconditional no-three-in-line bound is asserted by the formalization.
