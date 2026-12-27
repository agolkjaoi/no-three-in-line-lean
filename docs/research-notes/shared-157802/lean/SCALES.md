# One weighted test for the 1.57802 reduction

**Local partial formalization, 27 December 2026.** The implication [target_of_aggregate](NTL157/ScaleAggregate.lean) is proved in Lean. Its premise is open for the intended boards. The result eliminates every sweep parameter from the input and allows the analytic estimate on the filter to fail at some pivots. There is no new lower bound here.

## 1. The input before the draw

Put $`\mu=4039731200025609/2560000000000000`$, $`\tau=1/500000000000`$, $`\gamma=1/(2\cdot10^9)`$ and $`\epsilon=\gamma/8`$. Write $`\lambda=\log n`$. In this note $`\tau`$ denotes the total sweep loss allowance, and $`U^{128}=n`$ with $`U>0`$.

Use an ordered support $`S`$ on the grid, with original nonnegative masses $`b_x`$. The data are those of [Design](NTL157/GridDesign.lean) and [Parameters](NTL157/ScaleProfile.lean). They include the common cyclic lift, the prime plane field of order $`M\ge8n^2`$, the external finite nonempty sample space, the role windows and the form factorizations. In particular the following bounds are required.

* Take $`C=9`$, $`q=21`$, $`W=2048`$, $`Y=2049`$ and $`Z=1`$. Every $`b_x\le C/n`$. A label map $`r`$ assigns a table role to each layout role. The tests use its exponent $`\alpha`$ from [Envelope](NTL157/Envelope.lean).
* For role $`i`$ with prime $`p_i`$ and integer tick radius $`k_i`$, put $`P_i=M/k_i`$. Require the layout and [width bounds](NTL157/HighFamily.lean), including $`P_i\le WU^{112}`$, $`p_i^2/P_i\le YU^8`$, $`(P_i/p_i)^2\le ZU^{112}`$, and also $`P_i\le2048 n^{1-\alpha_{r(i)}}`$. [FOUR_POINTS.md](FOUR_POINTS.md) gives the intended parameter choice on paper.
* With $`H=\lfloor U^{12}\rfloor`$, the original full load on every primitive line of height at most $`H`$ is at most $`2-3\gamma/4`$. This test counts every original grid weight, even when we later restrict $`S`$.

For $`x\in S`$, let $`A_x`$ be the sum of $`b_y b_z`$ over unordered distinct earlier pairs on low lines through $`x`$. Write $`\alpha_x`$ for the exponent of the role at $`x`$. Let $`M_x(u,e)`$ be the sum over high lines of the **unmarked** earlier-pair masses averaged over the slope, with pivot window value $`u`$ and external data $`e`$ fixed. These are [debit](NTL157/ScaleRaw.lean) and [originalMean](NTL157/Clip.lean). At each pivot use the uniform measure on its window times the external space. Define

```math
q_x=\Pr_{u,e}\left[A_x+M_x(u,e)>(\alpha_x-5\gamma/8)\lambda\right].
```

The inequality is strict. This is a probability for a conditional mean. It is evaluated before marking, sampling a particular slope or running the sweep.

**Weighted criterion.** With the preceding data on every sufficiently large board it suffices to prove
```math
\sum_{x\in S}b_x\ge(\mu-\tau/2)n,\qquad
\sum_{x\in S}b_x q_x\le \frac{\tau^2}{12}n. \qquad\text{(1)}
```
In particular a mass of $`\mu n+o(n)`$ and a total charge $`o(n)`$ would suffice. The coefficient in the second test is only $`1/(3\cdot10^{24})`$. This criterion trades a small fixed tolerance for the freedom to average. It gives no useful numerical board cutoff. An alternative [pointwise criterion](NTL157/ScaleFinish.lean) uses mass at least $`(\mu-\tau)n`$ and every $`q_x\le\tau/6`$.

For comparison with the paper, if $`A_x+B_x^{\rm high}\le(\alpha_x-7\gamma/8)\lambda`$ and $`M_x\le B_x^{\rm high}+\gamma\lambda/8`$, then their sum $`A_x+M_x`$ is at most $`(\alpha_x-6\gamma/8)\lambda`$. Thus the event in (1) is contained in the original mean exception under this geometric assumption. The intended application needs the estimates for the actual split $`H`$ used here. [SHIFTS.md](SHIFTS.md) now handles the simultaneous shifts and large-coefficient comparisons. The connection of the remaining estimates to the board is open.

## 2. Why the weighted test suffices

Remove from the support every pivot with $`q_x>\tau/6`$. The [weighted loss](NTL157/ScaleWeight.lean) is at most $`6\sum b_xq_x/\tau\le\tau n/2`$. Keep the same layout, ranks, global weights and windows, with no rescaling. Earlier sets only shrink. Every summand of each pair mass is nonnegative, including for each fixed $`u,e`$ and slope. Hence both $`A_x`$ and $`M_x(u,e)`$ can only decrease on restriction. The set of exceptional samples at each surviving pivot can only shrink. This [monotonicity](NTL157/ScaleTrim.lean) and the unchanged sample counts prove the pointwise criterion on the reduced support. No independence among the exceptions was used.

On that support, recompute $`A_x`$ and set
```math
B_x=(\alpha_x-5\gamma/8)\lambda-A_x,\qquad T_x=\gamma\lambda/8 .
```
The original design's bookkeeping fields for these three quantities are ignored. Since $`M_x\ge0`$ and $`q_x<1`$, we have $`B_x\ge0`$. The denominator of the frequency is positive by the window identity and nonempty external space. In [MeanInput](NTL157/LineTransfer.lean) choose the exceptional set $`\{M_x>B_x\}`$, the error function zero and the deterministic allowance zero. For $`\lambda\ge1`$ the allowance is strictly below $`T_x`$. The cost test is exactly the pointwise frequency bound multiplied by $`T_x`$. See [ScaleTail](NTL157/ScaleTail.lean), [ScaleFrequency](NTL157/ScaleFrequency.lean) and [ScaleRaw](NTL157/ScaleRaw.lean).

## 3. Costs and exponents

The horizontal direction alone gives the mass upper bound $`2n`$ by summing the $`n`$ row tests. The anchor $`(i,i)`$ is available even on an empty row. [ScaleRows](NTL157/ScaleRows.lean) proves this directly. For $`U\ge10^{60}`$ and $`\lambda\ge1`$ the [scalar costs](NTL157/ScaleCosts.lean) and [line costs](NTL157/ScaleMargins.lean) follow as follows.

* Both $`A_x`$ and $`B_x`$ are nonnegative, and their sum is at most $`\lambda`$. Since $`HU\le n`$, the diagonal term $`16C^2H/n`$ is at most $`1296/U`$. Thus the low error from [LINES.md](LINES.md) is at most $`(2\lambda+2593)/U\le2T_x`$.
* The cap is $`4qC/U=756/U`$. The variance tolerance follows from $`(756/U)^2(B_x+T_x)/2\le(756/U)^2\lambda\le\tau T_x^2/6`$.
* The two line alarms together cost at most
```math
\frac{132\cdot512 q^2 C^2 W + (16\cdot1179648/3)(Y+1)+4096 Z}{U}\le\tau/6.
```
These conservative constants concern only the stated costs.

At a positive pivot of layout role $`i`$ the predicted selected weight is $`m_x=b_xP_i/2`$. The [role bound](NTL157/ScaleRole.lean) gives $`m_x\le9216\,n^{-\alpha_x}`$. Therefore the preselection risk allowance $`R_x=A_x+B_x+3T_x`$ satisfies
```math
0\le R_x\le\lambda,\qquad R_x+2\epsilon\lambda
=\alpha_x\lambda\le\log(1/m_x)+\log 9216.
```
Only these inequalities, bounded density and role count, and the original low-line slack $`2\epsilon`$ enter [Growth](NTL157/ScaleGrid.lean). This separates the sweep proof from the particular table. The [general theorem](NTL157/ScaleTarget.lean) allows any fixed real correction in place of $`\log 9216`$.

## 4. One common depth for the three penalties

Given the finite theorem in [BLOCKS.md](BLOCKS.md), this step proves existence of all its numerical tests for a **fixed positive loss**. It does not assert the quantitative rate of the earlier paper.

First fix a depth $`k>4096`$ for all three records. Set
```math
D=96(4/\epsilon),\quad t=\frac{1}{Dk^2},\quad b=\frac{t}{3k}.
```
Here $`b`$ is the retirement threshold, distinct from the baseline $`b_x`$. In particular $`Dtk^2=1`$. Choose $`d,e`$ as ceilings of $`8(6C)^2/z^2`$ at $`z=1/4,t`$ respectively. For a large enough fixed $`k`$ both
```math
\exp(1)\frac{16(6C)^4(1+\epsilon/8)^{-(k-4)}}{t^4},\qquad
\exp(1)(1-\epsilon/2)^k
```
are at most $`\tau/4`$. The first is a fixed multiple of $`k^8`$ times a geometric decay. The second is geometric. See [FixedDepth](NTL157/FixedDepth.lean) and [ScaleFixed](NTL157/ScaleFixed.lean). The constants $`t,b,d,e`$ can now stay fixed as $`n`$ increases.

The first expression pays for the large lines. For the second expression to pay for retirement, let $`H_0`$ denote the log correction and set
```math
F=(1-b)(H_0+d\log(4/\epsilon)-\log b)+12(4/\epsilon)k(1+e).
```
The retirement level is $`(1-b)(\log(1/m_x)+H_0)-F`$. For $`\lambda\ge\max(1,4F/\epsilon)`$ it is at least $`R_x+\epsilon\lambda`$, because $`R_x+2\epsilon\lambda\le3\lambda`$ and $`b\le\epsilon/4`$. The ratio of risk to level is then at most $`1-\epsilon/2`$ since $`R_x\le\lambda`$ and $`0<\epsilon\le1`$. This [single cutoff](NTL157/ScaleRetire.lean) works for all positive pivots at once.

Write $`U=y^{16}`$, so $`n=y^{2048}`$. For large enough boards $`\lambda\le y`$. Use $`s=u=y^{-2}`$ as the shared load threshold and $`g=\lceil8(6C)^2 y^4\rceil`$ for its incidence bound. Eventually $`\max(2/U,4qC/U)\le s\le t`$ and $`1/(2U) < b`$. The [pair price](NTL157/ScalePair.lean) is
```math
P_* =2s(y+2(d+3k))+\frac{(g+3k)^2}{2U}\le B_*/y
```
for a constant $`B_*`$ independent of $`y`$. The two remaining payments are
```math
n^2\exp(1)(s/t)^k=O(y^{4096-2k}),\qquad
n^2\exp(Dk^2)(P_*/t)^k=O(y^{4096-k}).
```
The second exponential may be enormous, but is fixed before $`n`$ varies. Both powers decay. This explains the number 4096. Each payment is eventually at most $`\tau/4`$. [ScaleLarge](NTL157/ScaleLarge.lean) and [ScaleRates](NTL157/ScaleRates.lean) combine all four estimates into the full set of [static tests](NTL157/StaticSweep.lean).

Consequently the proved path is

```math
\text{AggregateInputs}\Rightarrow\text{RawInputs}\Rightarrow
\text{GrowthInputs}\Rightarrow\text{StaticInputs}\Rightarrow
\text{Target157802}.
```

The target asks for a legal set with $`157802 n\le100000 |S|`$ on every sufficiently large board. All implications are conditional on a family of input designs. In particular the logical chain alone cannot supply that family. The arithmetic construction of the layout, sampling and geometric estimates, and the high-line mean analysis remain to be connected to the corrected data.

## 5. Reproduction

Follow [README.md](README.md) for the Lean build and run `python -E -B -S check_scales.py` for [independent rational examples](check_scales.py). The script uses $`k=10^{15}`$ for the two fixed-depth inequalities. Bernoulli's inequality gives $`(1+z)^{\lceil1/z\rceil}\ge2`$, so the enormous powers need never be formed. It checks three pair-price examples, the scalar constants and weighted trimming at the exact budget boundary, including one example with an exceptional pivot of probability one. It also tests every restriction of a nine-site example with two low and two high directions. These examples check formulas only. They establish neither a board cutoff nor (1) for the intended design.
