# From a pixel table to a finite sweep

**Local Lean checkpoint, 27 December 2026.** The result is conditional. This stage ends at [target_of_pixels](NTL157/TuneTransfer.lean). Given the geometric inputs below it proves **for every sufficiently large integer** $`n`$ the existence of a subset of the $`n`$ by $`n`$ grid with no three distinct collinear points and
```math
157802 n\le100000\,|S|.
```
The proof uses the table-specific exponents. It makes no assertion about an effective threshold for $`n`$ or the asymptotic rate of the more general manuscript.

## 1. What is left to supply

The meaningful assumptions of `PixelInputs` are on the original, unfiltered geometry. Set
```math
\mu=\frac{4039731200025609}{2560000000000000},\qquad
\gamma=\frac{1}{2\cdot10^9},\qquad \tau=\frac{1}{500000000000}.
```

1. A **fixed density** $`g`$ on the $`160^2`$ half-open cells of $`[0,1)^2`$, with $`0\le g_i\le9`$ and $`\sum_i g_i\ge25600\mu`$. For each primitive direction $`d`$ of height $`\|d\|_\infty\le4`$ taken up to sign, and each real line $`z+t d`$, supply nonnegative upper bounds $`v_i`$ for the span of the parameter $`t`$ in cell $`i`$ with $`\sum_i v_i g_i\le 2-10^{-4}`$. The parameter is measured in multiples of the integer direction. This is [Chords](NTL157/TuneChords.lean).
2. **Uniformly bounded complexity.** Fix integers $`u,w`$ independently of $`n`$. For every sufficiently large $`n`$, use centres $`z_p=(p+(1/2,1/2))/n`$. Supply a support, a phase, a clock value and a role at each site, with $`u`$ pieces describing the support. A piece is an intersection of affine half-planes in the integer coordinates. On each piece the cell and role are fixed, and both phase and clock value are affine. The pieces are disjoint on the grid. Any excluded positive-density site must lie on one of $`w`$ proper affine lines. The lines, pieces and clock coefficients may depend on $`n`$. Empty pieces are allowed. See [Picture and Pieces](NTL157/TunePicture.lean) and [Covered](NTL157/TuneMissing.lean).
3. **One discounted inequality at each supported pivot.** Write $`b_y=g_{i(y)}/n`$ and let $`P(x,d)`$ be the set of supported sites on the line through $`x`$ in direction $`d`$ that precede $`x`$ lexicographically by phase, clock value and the two integer coordinates. Let $`r_y`$ be the role. Take $`D_n`$ to be the primitive directions of height $`1`$ through $`n`$, with $`d_2>0`$ or $`d_2=0,d_1>0`$. Require
```math
\frac12\sum_{d\in D_n}
  \sum_{\substack{y,z\in P(x,d)\\ y\ne z}}
  b_y b_z\,{\bf1}\{\|d\|_\infty\le n^{1-\lambda_{r_x;r_y r_z}}\}
\ \le\ (\alpha_{r_x}-7\gamma/8)\log n .
```
Here $`\alpha_v=1-a_v-w_v`$ and $`\lambda`$ is the [integer discount](NTL157/Table.lean) divided by $`6\cdot10^{12}`$. The inequality uses all the actual grid predecessors. It includes ties broken by coordinates and handles both sides of the pivot.

**Later formalization.** [ANGLES.md](ANGLES.md) derives the third condition in Lean from a continuous angular enclosure. It also derives the grid pieces and wall cover in the second condition from one fixed plan. This implements a variant of [REFINEMENT.md](REFINEMENT.md), replacing the mesh comparison in Part B of the earlier [paper](paper/PROOF.md). The external line calculation in Section 6 checks the density and line inequalities for the corrected table. [KNOTS.md](KNOTS.md) gives the Lean proof for the literal density and clocks, including all continuum line tests. The angular subdivision remains external.

## 2. Sampling and boundary loss

[Midpoint sampling](NTL157/TunePixel.lean) assigns coordinate $`j`$ to
$`\lfloor160(2j+1)/(2n)\rfloor`$. Put $`k=\max(\lfloor n/160\rfloor-2,0)`$. The $`k`$ consecutive coordinates starting at $`\lfloor ni/160\rfloor+1`$ all lie in interval $`i`$ when sampled. Taking products gives at least $`k^2`$ centres in each cell, with no divisibility assumption on $`n`$. Each proper affine line meets at most $`n`$ sites by projecting to a determining coordinate. By the [union bound](NTL157/TuneWalls.lean), at most $`wn`$ positive sites can be missing. Thus
```math
n\sum_{p\text{ supported}} b_p
\ \ge\ k^2\sum_i g_i-9wn
\ \ge\ \mu n^2-(1920+9w)n.
```
Indeed $`n\le160k+480`$ gives $`n^2-(160k)^2\le960n`$, and $`\mu\le2`$. The [price](NTL157/TuneMass.lean) and [sample mass theorem](NTL157/TuneMissing.lean) give the required $`(\mu-\tau/2)n`$ as soon as $`n\ge10^{12}(1920+9w)`$.

For lines of height at most four, consider *all* grid sites, including omitted sites. In cell $`i`$ the integer parameters divided by $`n`$ lie in a real interval of span at most $`v_i`$. There are at most $`nv_i+1`$ indices, including singletons. By [span_card](NTL157/TuneSpan.lean) and [the load transfer](NTL157/TuneChords.lean),
```math
\sum_{p\text{ on the line}} b_p
\ \le\ 2-10^{-4}+\frac{230400}{n}
\ \le\ 2-3\gamma/4 \qquad(n\ge10^{10}).
```
At height at least five, take the smallest signed index on the line. The distance of any other index from it is at most $`\lfloor(n-1)/5\rfloor`$ by the dominant coordinate. The load is at most $`9(\lfloor(n-1)/5\rfloor+1)/n`$, below the required cap for $`n\ge50`$ by [all_lines](NTL157/TuneLines.lean). This explains the reduction to **24 directions**, including both axes.

[The clock construction](NTL157/TuneClock.lean) ranks a point by the number of strictly smaller tuples on the whole board. The two coordinates distinguish points even on a flat clock piece. Strict inclusion of predecessor sets gives exactly the strict tuple order. In a piece the four affine keys are its phase, its clock, and the two coordinate projections. Thus every grid comparison agrees with the same affine lexicographic test for every pivot. [Pieces.to_exact](NTL157/TunePicture.lean) supplies the partition with these keys and constant per-piece mass. Ranking all sites does not change the relative order of supported ones.

[The risk identity](NTL157/TuneRisk.lean) turns the displayed double sum into the earlier low debit plus the high risk with the geometric cutoff. The discount is symmetric in the two predecessors. Each unordered pair is represented once in the oriented high sum by injectivity of the integer encoding. At low heights $`h\le\lfloor U^{12}\rfloor`$ with $`U^{128}=n`$, the indicator is always one because $`\lambda\le1/2`$. This proves [geometry_of_pixels](NTL157/TuneTransfer.lean). There is also a direct entry [target_of_geometry](NTL157/TuneTarget.lean) for any bounded-piece grid design satisfying mass, low-direction loads through height four, and discounted risk. It allows other grids of pieces and other affine keys.

## 3. Choose every scale after fixing the number of pieces

The rest of the reduction starts at the more general geometry input. It supplies all arithmetic witnesses of [DiscountInputs](NTL157/DiscountTarget.lean) internally. The following choices replace the larger powers of the logarithm in [RANGES.md](RANGES.md), Section 6.

Write $`L=\log n`$, $`U=n^{1/128}`$, and let $`u`$ be the fixed number of pieces. Put
```math
\eta=\frac1{10^{17}(u+1)^2},\qquad
d_0>64/\eta\text{ an integer},\qquad Q=d_0!,\qquad
D=10^{46},\qquad T=10^{31}.
```
Here $`Q`$ is the sieve stride and $`T`$ is the fee parameter, unrelated to the angular normalization or the clock arrays in the paper. Fix these numbers before increasing $`n`$. [Sieve.eventually_large](NTL157/TuneSieve.lean) imposes only
```math
L\ge10^{100},\qquad 256QD\le\eta L .
```
Both hold eventually for any fixed $`u`$. In particular $`4Q\le L`$, $`2\eta u^2\le10^{-16}`$ and every positive integer up to $`d_0`$ divides $`Q`$. Existence suffices, so there is no need to evaluate the factorial.

The [growth bound](NTL157/TuneGrowth.lean) uses $`\log n\le n^{5\cdot10^{-9}}/(5\cdot10^{-9})`$ twice to obtain $`16L\le n^{10^{-8}}`$. All widths and discounts are at least $`10^{-8}`$ and the discounts are at most $`1/2`$. For $`z=n^\lambda`$ use
```math
 J=\lfloor z/L\rfloor,\qquad A=\lceil zL\rceil,\qquad B=\lfloor zL^2\rfloor.
```
Then $`16L\le z`$, $`16zL\le n`$, $`J\ge8`$, $`JL\le z`$, $`zL\le A\le2zL`$, $`2A\le n`$, $`B+1\ge zL^2`$, and $`B\le JL^{66}`$ (even $`B/J\le 2L^3`$ suffices). The relative edge test follows at once,
```math
64(2QA)D\le256QDzL\le\eta zL^2\le\eta(B+1).
```
The dyadic count $`\lfloor\log_2(2A)\rfloor+2`$ is at most $`4L`$. See [rounding](NTL157/TuneRound.lean) and [the edge and ratio tests](NTL157/TunePay.lean). The factor $`B+1\ge z`$ is what allows the proof to use precisely the geometric exponent in Section 1.

## 4. A single finite experiment

Choose any prime $`M\ge n^{12}`$. The width $`w_r`$ and group modulus exponent $`a_r`$ are the fixed table entries in units of $`10^{-12}`$. Equal labels have equal modulus exponents. Distinct labels differ in exponent by at least $`10^{-8}`$, checked in [TunePrime](NTL157/TunePrime.lean). Applying Bertrand's theorem to $`\lceil n^{a_r}\rceil`$ with a common choice function gives a prime
```math
 n^{a_r}\le p_r\le4n^{a_r}.
```
These intervals are disjoint for different labels. All $`p_r`$ are odd and smaller than $`M`$. Choose the tick count and the unscaled radius
```math
 k_r=\left\lceil\frac{M}{n^{w_r}p_r}\right\rceil,\qquad V_r=p_r k_r.
```
Since $`n^{w_r}p_r\le4n`$, there are at least $`8n`$ ticks and
$`M\le n^{w_r}V_r\le2M`$. The actual radius is $`2001V_r`$. The inequalities $`w_r\le a_r`$, $`a_r-w_r\le1/16`$, $`a_r+w_r\le7/8`$ imply
```math
 M\le p_r^2 k_r,\quad
 \frac{p_r^2 k_r}{M}\le8U^8,\quad
 \left(\frac{M}{k_r p_r}\right)^2\le U^{112},\quad
 \frac{M}{k_r}\le4n^{1-\alpha_r}.
```
For the third inequality use $`2w_r\le a_r+w_r`$. The [tick](NTL157/TuneTicks.lean), [gain](NTL157/TuneGain.lean) and [setup](NTL157/TuneSetup.lean) proofs allow slack in these constants and also discharge the size and accuracy tests.

Let $`P`$ be the product over the **distinct** primes $`p_r`$. For each prime choose an independent uniform anisotropic form. The earlier finite count gives a nonempty type at each odd prime. Use the product of these types, with the CRT evaluation of the forms at every site, and a further independent uniform phase in $`\mathbb Z/M`$. Projection to any one prime recovers the same form at every site. All roles of one label share that coordinate. The CRT component is independent of the phase. These claims are the finite equivalences in [TuneSample](NTL157/TuneSample.lean) and [TuneDesign](NTL157/TuneDesign.lean).

Use the lift with denominator $`2001`$ and conductor $`2001MP`$ as in [LIFTS.md](LIFTS.md). The offset of a site of label $`c`$ is the lift of $`-c\theta`$ minus $`Mc^2`$ and the CRT evaluation multiplied by $`2001M`$. On reduction to the role modulus the first two terms are common to the whole role. The last term is the corresponding form at that point, by reduction of the integer lift. [TuneLayout](NTL157/TuneLayout.lean) and [TuneForms](NTL157/TuneForms.lean) prove this for the same draw used in the high-pair tests. The independent slope and intercept are supplied by the earlier filter. No separate assumption about their conditional law enters the geometric theorem.

## 5. Why the same three cutoffs work for every role triple

Fix roles $`v,i,j`$ with pivot $`v`$. Put $`d=\min(w_i,w_j)`$, $`s=w_v`$, $`V=V_v`$, $`W=\max(V_i,V_j)`$ and $`z=n^{\lambda_{v;ij}}`$. Use $`c_r`$ for the label of role $`r`$. The two quantities $`n^sV,n^dW`$ are in $`[M/2,2M]`$. Consequently for either pair $`(e,X)`$ equal to $`(s,V)`$ or $`(d,W)`$,
```math
 k\lambda\le e\Longrightarrow z^kX\le2M,\qquad
 e\le k\lambda\Longrightarrow M\le2z^kX.
```
[The integer exponent comparisons](NTL157/RoleCases.lean) and [power conversion](NTL157/TunePower.lean) now give a small set of alternatives. This step is independent of the size of the prime selected in each permitted interval.

### Short coefficients

When the three labels agree, $`\lambda=\min(s,d)`$ and $`2J(W+V)\le8M/L < M`$. This is the strict deletion test. Otherwise the count cap has one of the following bounds, using the choice in [TuneShortCap](NTL157/TuneShortCap.lean).

| Condition | Power bound | Cap at most |
|---|---|---|
| $`c_i=c_j\ne c_v`$ | $`z^2W\le2M`$ | $`165\cdot2001 J^2W`$ |
| $`c_i\ne c_j`$, $`3\lambda=d`$ | $`z^3W\le2M`$ | $`165\cdot2001 J^3W`$ |
| Remaining distinct labels of predecessors | $`z^2(W+V)\le4M`$ | $`165\cdot2001 J^2(W+V)`$ |

Indeed a signed interval count $`4JX+1`$ is at most $`5JX`$ for a positive integer radius $`X`$. The other factor is bounded by $`33J`$ or $`33J^2`$. In each case the cap divided by $`M`$ is at most $`165\cdot2001\cdot4/L\le\tau^2/(432\cdot441)`$. The other strict tests follow from $`16\cdot2001J < M`$ and $`18\cdot2001(W+V) < M`$, using $`JL\le z\le A\le M`$ and $`WL,VL\le M`$. See [Fits.short](NTL157/TuneShort.lean).

### Shift tests

Take the integer radius $`r=AW`$. If $`M\le2r`$, the wide rule already works. Otherwise use the following alternatives.

* **Common phase.** If all labels agree, $`\lambda=d`$ would imply the wide rule. The remaining case is $`\lambda=s < d\le2s`$. Thus $`M\le2zV`$, $`zV\le2M`$ and $`M\le2z^2W`$. Since $`4Q\le L`$, we get $`QV\le AW`$. Take
  $`R=\lfloor2001M/A\rfloor+1`$. Then $`2001M\le QAR`$ and $`RT\le2001V`$, since $`T=10^{31}`$, $`V\ge10^{32}`$ and $`M/A\le2V/L`$. The factorial is no longer needed in the definition of $`R`$.
* **Simple shift.** If the labels are not all equal and $`2\lambda=d`$, at least one label difference is nonzero modulo $`M`$. Here $`M\le2z^2W`$, so $`MT\le A(2r)`$ by $`T\le L^2`$.
* **Mixed shift.** Otherwise $`c_i\ne c_j`$, $`d\le3\lambda`$ and $`s\le2\lambda`$. From $`M\le2z^3W`$ and $`M\le2z^2V`$ we obtain $`MT\le A^2(2r)`$ and
  $`MT(\lfloor\log_2(2A)\rfloor+2)\le A^2V`$, using $`8T\le L`$.

The remaining divisibility and size tests use $`1\le c_r\le9 < M`$, $`0 < Q < M`$, $`Q\le W`$, and $`A\le M`$. The total fee satisfies $`441\cdot15/T\le\tau^2/432`$. See the [common](NTL157/TuneShiftCommon.lean), [power](NTL157/TuneShiftPower.lean) and [full](NTL157/TuneShift.lean) tests. [TuneBatch](NTL157/TuneBatch.lean) and [TuneValid](NTL157/TuneValid.lean) supply the hypotheses for every pivot. [The experiment theorem](NTL157/TuneTarget.lean) chooses one representative per occupied role and combines the construction with [the earlier reduction](RANGES.md). The dummy angular fields in the design are never used as upper bounds on nonnegative risks. The actual angular estimate is supplied by [Sample.discounted](NTL157/TuneGeometry.lean) and the earlier reduction constructs its own bounds.

## 6. External checks on the corrected data

Run from the directory containing [check.py](check.py), with the pinned input in the included paper directory or at the location described in [README.md](README.md).

```text
python -E -B -S check_data.py
python -E -B -S check_pixels.py
python -E -B -S check_tuning.py
```

The [pixel check](check_pixels.py) reads only the integer density array from the hash-pinned input. It verifies the exact mass and $`0\le g_i\le219915393769/25000000000<9`$. For an axis-parallel line the half-open convention chooses at most one strip, including on internal boundaries. The maximum of the 160 row and 160 column loads is $`39992290621767/20000000000000`$.

For other directions take $`d=(b,h)`$ with $`1\le b\le4`$, $`1\le |h|\le4`$, $`\gcd(b,|h|)=1`$. Reversal of $`d`$ preserves spans. In cell coordinates $`(X,Y)=160(x,y)`$ the invariant is $`bY-hX`$. Set $`k=|h|`$ and let $`t`$ be its offset from the minimum over the closed cell. The line intersects the cell in parameter span
```math
 \frac{|[0,b]\cap[t-k,t]|}{160bk}.
```
To see this, relative to the minimizing corner let the two coordinates in the cell increase towards the opposite corner, reversing the horizontal coordinate when $`h>0`$. The projection increment is then $`b`$ times the vertical displacement plus $`k`$ times the horizontal displacement. The first summand moves at speed $`160bk`$ in absolute value along the line. Closing cell edges can only increase the span. Thus an upper envelope of the weighted spans is piecewise affine in the projection with integer knots. At integer offset $`t`$ the overlap length counts pairs $`(a,c)`$ with $`0\le a < b`$, $`0\le c < k`$ and $`a+c+1=t`$. The script deposits these integer counts directly for each cell. The maximum over **16,022 knots in 22 directions** is $`319938318399637/160000000000000`$. Both axis and non-axis maxima are below $`1.9999`$. There is no assumption of symmetry of the input.

[The scale check](check_tuning.py) verifies the 21 exponents and all 9,261 ordered triples with rational arithmetic. The exponent split predicts 205 wide, 56 common, 6,900 simple and 2,100 mixed cases. The finite proof permits taking the wide case whenever the actual rounded radius is large enough. This check verifies numerical inequalities under the stated scale conditions. Lean proves eventual existence of the scales without constructing giant numerical examples.

## 7. What the corrected design must still prove

For the arrays in Part F of the [paper](paper/PROOF.md), [KnotActual](NTL157/KnotActual.lean) uses phase 0 and value $`U`$ on $`T<0.978`$, phase 1 and value $`S`$ elsewhere. Here $`T,U,S`$ refer to the interpolated arrays in the paper. Within a triangle one cuts by the threshold and role lines. Nonconstant equality lines can be removed. If the affine function equals a threshold on an entire triangle the prescribed higher branch must be used. The erasure bound only allows proper lines. [The plan check](check_plan.py) now verifies the counts of pieces and boundary lines externally. The [fixed plan](NTL157/AnglePlan.lean) is constructed in Lean using redundant indices. Its [angular enclosures](NTL157/AngleStatic.lean) remain to be verified. The implication to the discrete estimate of Section 1 is proved in Lean.

For the Lean audit and the earlier sweep proofs see [README.md](README.md). The finite checks here do not repeat the angular subdivision or certify it in Lean. The endpoint is the fixed integer target $`1.57802n`$. No conclusion at the exact table mass follows from this fixed-tolerance argument.
