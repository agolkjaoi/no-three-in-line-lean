# From integer chord bounds to the no-three-in-line inequality

**Local Lean checkpoint, 27 December 2026.** [FoldTarget](NTL157/FoldTarget.lean) proves the following implication in the namespace `NTL157.Fold`.

~~~lean
theorem target_of_endpoints (h : Inputs) : Target157802
~~~

A certificate now has to justify the **geometric chord bounds** on specified slope intervals and make the resulting finite score tests pass. The proof from those bounds through price compression, rounding, integration, parent restriction, leaf coverage and the asymptotic transfer is in Lean. The method handles the three families found in [the saved trees](MIRROR.md).

[CELLS.md](CELLS.md) supplies the subsequent soundness proof from local cell and strip data, including the signed interpolation and grouped-pixel branches.

**Status.** No proof of `Inputs` for the corrected design is included. The theorem does not infer a chord bound from samples at the two slope endpoints. It requires an upper envelope valid throughout the open interval. The numerical replay, its parsing, the geometry producing these envelopes and the correctness of the machine implementation are outside this checkpoint.

## 1. What a certificate supplies

Use the literal density, phase clocks and roles in [KNOTS.md](KNOTS.md). A [pivot](NTL157/FoldGeometry.lean) has barycentric coordinates $`w`$ in a closed triangle $`D`$, where $`w_a\ge0`$ and $`\sum_a w_a=1`$. Its location $`z=D(w)`$ must be interior to the square, supported and of the indicated role $`v`$. Write $`J_i`$ for its nonnegative predecessor chord in role $`i`$ in one of the four charts at slope $`t`$. The energy is

```math
H=\sum_{i,j=0}^{20}\frac{A_{ij}}{F}J_iJ_j,
\qquad A_{ij}=\mathrm{Table.price}(v,i,j),\qquad F=6\cdot 10^{12}.
```

Set $`T=10^6`$, $`R=2^{24}`$. An endpoint array $`E`$ contains six natural numbers, one for each vertex $`a`$ and endpoint $`e`$. Define

```math
V(E,w,u)=\sum_a w_a((1-u)E_{a0}+uE_{a1}),\qquad
u=\frac{t-l}{r-l}.
```

The three kinds of geometric evidence have the following meaning for **every** eligible pivot and every $`l < t < r`$.

| Lean predicate | Required upper bound |
|---|---|
| [Roles](NTL157/FoldGeometry.lean) | $`TJ_i\le V(B_i,w,u)`$ for all 21 roles |
| [Total](NTL157/FoldGeometry.lean) | $`T\,\mathrm{shared}(z,c,t)\le V(U,w,u)`$ |
| [Strip](NTL157/FoldAnalytic.lean) | $`T\,\mathrm{shared}(z,c,t)\le b`$ for a single integer $`b`$ |

The quantity [shared](NTL157/KnotBins.lean) bounds $`\sum_i J_i`$ with one span per source triangle using the correct phase. In the shared method the individual bounds can be on a coarser ancestor and a larger slope interval. The total is bounded on the child and fine interval. A strip can instead cover an entire fine interval. No inequalities at isolated slope cuts are needed by [the bin theorem](NTL157/AngleBins.lean).

## 2. The compressed branch

For each coarse interval let $`m_i=\sum_{a,e} B_{iae}`$. Retain the active set $`I=\{i:m_i>0\}`$. If $`I`$ is empty all the chords vanish and the packet is zero. Otherwise choose the least nonnegative $`s`$ with $`\lfloor\sum_i m_i/2^s\rfloor\le 100000`$, and set $`h_i=\lfloor m_i/2^s\rfloor`$.

**A nonzero reference survives.** At $`s=0`$ this follows from the nonempty input. If $`s>0`$ and all $`h_i=0`$, then $`\sum_i m_i<21\cdot 2^s`$. At the previous shift the quotient would be below $`42`$, contradicting minimality. A particular active entry can disappear under the shift, so the prices must still cover the original $`I`$. [FoldPrice](NTL157/FoldPrice.lean) proves this and constructs

```math
L=\left\lfloor\sqrt{F h^\top A h}\right\rfloor,\quad
p_i=\left\lceil\frac{R(Ah)_i}{L}\right\rceil,\quad
\eta=\min(\{3R\}\cup\{p_i:i\in I\}).
```

Here $`L>0`$ by a positive diagonal contribution. Retain just $`\eta`$ and the six nonnegative residuals $`E_{ae}=\sum_{i\in I}(p_i-\eta)B_{iae}`$. By [the role price inequality](NTL157/AngleDual.lean), $`\sqrt H`$ is at most the corresponding nonnegative linear charge. Split that charge into its common part and its residual. The common part can use the tighter total bound. [FoldLinear](NTL157/FoldLinear.lean), [FoldPacket](NTL157/FoldPacket.lean) and [FoldReduce](NTL157/FoldReduce.lean) prove the resulting squared bound, including the empty case.

For ancestor $`P`$ and child $`D`$ give nonnegative integer rows $`G`$ of sum $`g>0`$ with $`P(G_{a\cdot}/g)=D_a`$. Give also a coarse slope interval $`[L_0,R_0]`$ and $`0\le k < m`$ such that $`l,r`$ are its fractions $`k/m,(k+1)/m`$. These [affine identities](NTL157/FoldGeometry.lean) turn the coarse coordinates into $`wG/g`$ and $`(k+u)/m`$. In those coordinates the squared bound is

```math
H\le\left(\frac{V(E,wG/g,(k+u)/m)+\eta V(U,w,u)}{RT}\right)^2.
```

[FoldRound](NTL157/FoldRound.lean) proves that all three upward roundings preserve this bound. First take $`Z_{ae}=\lceil \sum_i G_{ai}E_{ie}/g\rceil`$. For $`j=k+e`$ form

```math
P_{ae}=\left\lceil\frac{\left\lceil ((m-j)Z_{a0}+j Z_{a1})/m\right\rceil+\eta U_{ae}}{R}\right\rceil .
```

All interpolation weights are nonnegative. Thus $`H\le V(P,w,u)^2/T^2`$. Convexity of the square in the three vertex values and exact integration in $`u`$ now give a plane. For interval width $`b_0/d`$, its value at vertex $`a`$ is

```math
\frac{b_0(P_{a0}^2+P_{a0}P_{a1}+P_{a1}^2)}{3dT^2}.
```

A validated uniform strip bound $`b`$ contributes $`3b_0 b^2`$ in the same numerator units. [FoldAnalytic](NTL157/FoldAnalytic.lean), [FoldScore](NTL157/FoldScore.lean) and [FoldMesh](NTL157/FoldMesh.lean) allow either choice independently on each interval. They sum the integers over intervals and the four charts. The search rule that decides which alternative to use need not be optimal. The usual denominator is $`d=8n_0m`$ for coarse mesh parameter $`n_0`$, with $`b_0`$ in $`\{1,2,4,8\}`$.

## 3. The direct branch

For a direct bin of width $`b_0/d`$ form the symmetric matrix with entries

```math
Z_{ab}=\sum_{i,j} A_{ij}(2xy+xY+Xy+2XY),
\quad (x,X)=(B_{ia0},B_{ia1}),\quad (y,Y)=(B_{jb0},B_{jb1}).
```

[FoldDirect](NTL157/FoldDirect.lean) integrates the product of two affine functions and proves that the pivot cost is bounded by the quadratic form with matrix $`b_0Z/(6dT^2 F)`$. Off-diagonal vertex terms and diagonal role terms are retained. [FoldInteger](NTL157/FoldInteger.lean) proves symmetry and equality with the active-role matrix product when every omitted role has zero data.

Add these weighted numerators over all intervals and charts. A single upper bound $`N`$ on the six upper-triangular sums suffices. Indeed the weights $`w_aw_b`$ are nonnegative and sum to one. [FoldPlain](NTL157/FoldPlain.lean) and [FoldSum](NTL157/FoldSum.lean) give a constant plane of value $`N/(6dT^2 F)`$. Taking the maximum only after summation preserves the contribution of distinct vertex pairs.

## 4. From planes to the target

Let $`\pi_0=314159265358979/10^{14}`$. Write $`Q_0=\pi_0^2/6`$ and $`\alpha_v=1-(\mathrm{modulus}_v+\mathrm{width}_v)/10^{12}`$. Normalize each integrated cost $`x`$ by

```math
S_v(x)=1-\alpha_v+\frac{x}{2Q_0}.
```

For the three late roles $`\mathrm{modulus}_v=\mathrm{width}_v`$. Thus a shared numerator $`H_a`$ has score $`2\,\mathrm{width}_v/10^{12}+H_a/(dT^2\pi_0^2)`$. The direct branch has score $`1-\alpha_v+3(N/d)/(6T^2 F\pi_0^2)`$. These identities use the exact decimal in the score. The distinct comparison needed in the asymptotic transfer was proved earlier.

[Report](NTL157/FoldRoute.lean) records one normalized plane per role. One can increase the three entries, for instance to a coordinatewise maximum over several roles, and then evaluate the plane at a child's vertices. The inverse map $`y\mapsto (y-1+\alpha_v)2Q_0`$ is increasing and affine. Consequently the increase is safe and the inverse commutes with midpoint subdivision. [FoldPlane](NTL157/FoldPlane.lean) and [FoldNormalize](NTL157/FoldNormalize.lean) prove this for all four child orientations. This matters when a parent vertex exceeds one. Only the three entries at the **tested leaf** have to be at most one.

[FoldTarget](NTL157/FoldTarget.lean) asks for such a report at every retained role of every terminal triangle, in a complete four-way subdivision for each required positive half-square root. It converts these tests into `Mirror.Forest` and then invokes the proof in [MIRROR.md](MIRROR.md). No proof about a particular choice of split depth or search heuristic is required.

## 5. Checks and open obligations

With the pinned environment in [README.md](README.md), from the project root, run

~~~text
python -E -B -S check.py --jobs 5
python -E -B -S check_mirror.py
python -E -B -S check_fold.py
~~~

The first command is the clean reproduction. For this checkpoint we rebuilt all 19 added modules and the aggregate root in a fresh directory, after comparing source hashes and axiom logs of all 457 unchanged modules with the preceding archive. The second command checks the shape and method choices of the 15,074,340 recorded leaves.

[The last command](check_fold.py) uses the pinned widths and synthetic endpoint arrays. It checks 648 direct entries against exact Simpson integration on 108 input arrays counted across early roles. It checks 18 shared packets, 198 planes, 792 coarse cases and 3,600 fine intervals. This includes 255 alternative uniform caps and three packets with a positive entry whose shifted reference vanishes. These caps are derived from synthetic endpoints. They do not test the grid-strip production algorithm. All comparisons are rational. No compiled C++ is invoked.

The following obligations describe the endpoint interface. The [cell reduction](NTL157/NodeTarget.lean) supplies the first from geometric witnesses and passes the second to local finite tests. The witnesses for the entire design still have to be provided.

1. Derive **Roles**, **Total** and **Strip** from actual source geometry. In particular, a bound at an isolated slope or pivot vertex alone gives no uniform interpolation guarantee. The enveloping array has to account for changes of the limiting face, clipping and any zero denominator.
2. Supply the actual partitions, ancestor and child relations, integer arrays, optional replacements and passing comparisons for all required roles. A recorded method code carries none of the chord arrays. The proof permits other subdivisions with the same guarantees.
3. Build these witnesses in Lean or supply a checked decoder and verify the data it consumes. The arithmetic above uses unbounded integers. It makes no claim about fixed-width overflow, external parsers or compiler behavior. A separate external calculation can propose the data without being trusted once the mathematical witnesses have been checked.

For comparison, the [archived implementation](https://github.com/agolkjaoi/no-three-in-line-lean/tree/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck) uses the direct calculation in `support.cpp` and `driver.py`, the compressed calculation in `price.cpp` and `shared.py`, strip replacement in `axis.cpp` and normalized parent restriction in `schedule.py`. No full angular replay was performed for this checkpoint.
