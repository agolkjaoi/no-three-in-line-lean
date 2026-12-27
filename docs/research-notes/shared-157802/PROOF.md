# From a two-clock schedule to the proposed bound

[Overview and reproduction](README.md) · [English paper](shared-157802.pdf) · [Filtering proof](FILTER_LEMMA.md) · [Geometric estimates](ENCLOSURES.md) · [Replay record](source/review/replay.log)

This note spells out the implication being claimed and the finite checks supporting its hypotheses. It is an AI-generated, unrefereed argument. The probability lemma remains a mathematical dependency.

## 1. Conditional reduction

Write $`F(n)`$ for the maximum size of a no-three-in-line subset of the square grid of side $`n`$. Consider a bounded nonnegative density $`g`$ on the unit square, a finite polygonal partition, and a piecewise affine order with no constant clock on a positive-area piece. Each role $`i`$ has a modulus group $`C_i`$ with exponent $`a_{C_i}`$ and a width exponent $`w_i`$. Different roles may share a modulus and have different widths.

The [consolidated filtering argument](FILTER_LEMMA.md) derives the mass, line and risk bounds for the present exponents and states precisely which sweep result it invokes. The [dependency table](AUDIT.md) lists the earlier restrictions that cannot be used here. The [parameter checks](independent/README.md) test the current input. They do not justify the asymptotic estimates.

The proposed reduction in [Sections 1–6 of the shared-modulus note](source/theory/shared.md) assumes $`0 < w_i\le a_{C_i}`$ and $`\max_i(a_{C_i}+w_i)<1`$. Its two geometric tests require uniform slack.

1. Every line in a primitive integer direction $`d`$ has load $`\int g(z+sd)\,ds<2`$, with $`g`$ extended by zero.
2. The angular cost below, with the exponent charge included, is uniformly less than one over the positive-density pieces.

Under these hypotheses the reduction gives $`\liminf F(n)/n\ge\int g`$. Its argument filters sites using random quadratic forms and narrow bands, discards exceptional lines and pivots, and applies the [compensated sweep](../layered-15716/layered.pdf) with site exponents $`1-a_{C_i}-w_i`$. In particular the largest modulus exponent here is 0.436260144642. Applying an earlier restriction of $`a_c<1/3`$ would leave a gap. The relevant extension uses the four-point estimate in Section 3 and the reciprocal-width cutoff in Section 5. The [grouped estimates](source/theory/cluster.md), [layer estimates](source/theory/layers.md) and [sweep source](source/theory/layered.tex) give the other dependencies. These claims are outside the scope of the numerical verifier.

## 2. Input and order

Use the corrected extended/candidate.npz in the [archive](ntl_157802_full_replay_20261225.zip). Divide the five integer arrays $`G,T,U,S,W`$ by $`10^{12}`$. The array of probe points has no role in the construction. In cell coordinates $`(X,Y)=(160x,160y)`$, set $`g`$ equal to the entry of $`G`$ on each unit cell. Interpolate each vertex field on the two triangles separated by the southwest–northeast diagonal of each cell. Write $`\tau=T(X,Y)`$.

* For $`\tau<0.978`$ process points in increasing order of $`U`$. Assign roles 0–17 by counting the thresholds at or below $`|X-Y|`$ in the list $`12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76`$.
* Process all other points after that, in increasing order of $`S`$. Split this part into roles 18–20 at $`\tau=1.052,1.12`$.

The first 16 roles form four successive groups of four. Roles 16–20 are singletons. Set $`w_i=W_i`$ in the scaled convention above, and take $`a_c`$ equal to the first width of group $`c`$. The maximum exponent sum is 0.872520289284. The table is transpose symmetric. The active clocks are nonconstant on their triangles. Ties can be broken lexicographically. At a fixed pivot, tie sets on a nonconstant piece affect the angular integral only on a set of directions of measure zero. The cover includes the limiting values on each side of the partition.

The [table check](source/review/audit_table.py) sums the integer density entries and divides by $`160^2\cdot10^{12}`$. This gives the exact mass $`4039731200025609/2560000000000000`$. For a primitive direction $`(b,h)`$ take $`b\ge |h|`$ by symmetry and orientation. The axes give row and column averages. For $`h\ne0`$, use the transverse coordinate $`bY-hX`$. A cell of density $`g_{ij}`$ at transverse distance $`r`$ from the left endpoint of its projected interval contributes

```math
\frac{g_{ij}}{160b|h|}
\max(0,\min(r,b,|h|,b+|h|-r)).
```

This follows by intersecting two intervals of lengths $`b`$ and $`|h|`$. All breakpoints are integers. Summing at integer offsets for $`b\le5`$ gives a nonaxis maximum of $`319938318399637/160000000000000`$. For $`b\ge6`$, the parameter length is at most $`1/b`$, so $`\max g/6<1.466103`$ suffices. The axis maximum $`1.99961453108835`$ is the largest of the three bounds.

## 3. Angular cost

For a pivot $`z`$ of role $`v`$, let $`J_i(z,u)`$ integrate $`g`$ along $`z+su`$ over earlier points of role $`i`$. In cell coordinates divide lengths by 160. With $`m=\min(w_i,w_j)`$ the discount is

```math
\lambda_{v;ij}=
\begin{cases}
\max(m/2,\min(w_v,m)) & C_i=C_j=C_v,
\\ m/2 & C_i=C_j\ne C_v,
\\ \max(m/3,\min(w_v,m)/2) & C_i\ne C_j .
\end{cases}
```

Take $`A_{ij}=1+10^{-8}-\lambda_{v;ij}`$. The test includes a positive cushion of $`10^{-8}`$ in each coefficient. For $`\mathcal U(t)=\{(1,t),(1,-t),(t,1),(t,-1)\}`$ the score is

```math
H_v(z)=a_{C_v}+w_v+\frac{3}{\pi^2}
\int_0^1\sum_{u\in\mathcal U(t)}J(z,u)^\top A J(z,u)\,dt .
```

Each chart uses the dominant coordinate as parameter. Its squared speed cancels the angular Jacobian. The quadratic form sums ordered pairs.

The [chord code](source/fullcheck/support.cpp) splits the earlier region at the clock threshold and role boundaries. Half-plane constraints bound the two ends of a signed chord. Within each slope bin the solver chooses bounding faces and constructs envelopes that interpolate in pivot barycentric coordinates and slope. Whole cells also use the [signed hinge sums](source/fullcheck/hinge.h). A floating-point comparison may propose faces, but validity checks and the resulting directed bounds use integers. In the direct method, products of the envelopes are integrated over slope and the six quadratic Bernstein coefficients on the pivot triangle bound the result. The [enclosure argument](ENCLOSURES.md) explains the bounds for whole cells and polygon faces, including how the implementation rounds them. The original notes are archived under `original/notes/`.

### Shared computation for late roles

Let $`\Lambda=(\lambda_{v;ij})`$. For each late $`v`$ the [table routine](source/fullcheck/shared.py) checks the following identities and inequalities in integer units. For $`i\le j`$,

```math
\Lambda_{ij}=b_j+\mathbf1_{C_i=C_j}d_j,\qquad
b_j=\max(w_j/3,\min(w_j,w_v)/2),\qquad
d_j=\Lambda_{jj}-b_j.
```

The $`b_j`$ are nonnegative and nonincreasing, and the $`d_j`$ have those properties within each group. Successive differences therefore express $`\Lambda`$ as a nonnegative sum of outer products of prefix indicators, globally and within groups. In particular $`\Lambda`$ is positive semidefinite. The matrix $`A`$ is nonpositive on the subspace of coordinate sum zero, so it has at most one positive eigenvalue.

For nonzero $`h\ge0`$ we have $`h^\top Ah>0`$ because the entries of $`A`$ are positive. On the subspace $`h^\top Ay=0`$ the form is nonpositive, since otherwise the span of $`h,y`$ would be positive definite. Subtracting the $`A`$-projection onto $`h`$ proves

```math
J^\top AJ\le(c^\top J)^2,\qquad c=Ah/\sqrt{h^\top Ah}.
```

The [integer implementation](source/fullcheck/price.cpp) rounds coefficients upward. It extracts the minimum active coefficient times the total chord and bounds the nonnegative residual using the coarser parent. The total chord can be shared among late roles because all use $`S`$ to determine their predecessors. Convexity of the square gives an affine upper bound over the triangle. A child can inherit this bound by barycentric interpolation, even when the parent's maximum exceeds one. For multiple possible pivot roles the code takes the vertexwise maximum of valid bounds before restriction.

### Directions near an axis

The smallest width is $`5\cdot10^{-8}`$, so every discount is at least $`5\cdot10^{-8}/3`$. Hence $`J^\top AJ\le(\sum_i J_i)^2`$. For a horizontal slope interval $`[l/f,r/f]`$, enclose the pivot in $`[X_0,X_1]\times[Y_0,Y_1]`$. At column $`i`$, let $`B`$ be the four products of endpoints of $`[l,r]`$ and $`[i-X_1,i+1-X_0]`$. Every possible height is between $`Y_0+\min B/f`$ and $`Y_1+\max B/f`$. The other chart exchanges coordinates.

In each column take the largest density among intersecting cells that could precede the pivot. The sum of these maxima divided by 160 bounds the total chord. The [axis routine](source/fullcheck/axis.cpp) may substitute the square of this uniform bound for the entire contribution of a small slope interval. It makes the same decision at all three vertices and uses no further discount on that interval. This preserves the affine majorant. See the [rounding argument](AXIS_PROOF.md) and [Python integer comparison](source/fullcheck/verify_axis.py).

## 4. Repair and replay

The original clock fails on a closed square of half-width $`10^{-8}`$ about $`(137.999999,2.865)`$ in cell coordinates. Intersecting the admissible signed radius intervals at both slope endpoints gives a common subinterval for the whole bin. The [lower-sum calculation](ORIGINAL_WITNESS.md) on 2,097,152 bins per chart gives $`H_0>1.0001634404`$ throughout that square even with the cushion removed. Uniform scaling to mass 1.578 still gives $`H_0>1.00013808`$ there.

Change only $`S(138,3)`$ and $`S(3,138)`$ from 1.145276361020 to 1.145226361020. Density and line loads are unchanged. The revised search reconsidered every root whose clock range could overlap a modified triangle. It supplied new subdivisions for those 865 roots and 105 other roots that the original run had left unfinished. Only tree structure and evaluation choices were reused for the other 22,979 roots.

The final [replay](source/review/replay.log) recomputed **all** 15,074,340 terminal bounds with the revised table and signed integer overflow checks. The [separate tree parser](source/review/validate_forest.py) checks the 23,949 roots and their four-way subdivisions. The largest accepted upper bound, in exact rational arithmetic, was

```math
\frac{24674011002121200708606682746080449059029}
{24674011002723345677433980610250000000000}<1 .
```

Thus the finite certificate supplies the two strict inequalities used in Section 1, subject to the validity of the enclosures and their implementation. Applying the stated reduction then gives the claimed liminf. Since the mass exceeds 1.57802 strictly, the eventual integer lower bound follows by rounding up.
