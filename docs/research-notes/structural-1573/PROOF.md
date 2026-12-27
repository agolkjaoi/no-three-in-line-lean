# An eight-layer certificate for the no-three-in-line problem

[Overview and replay](README.md) · [Illustrated summary](structural-1573.pdf) · [日本語](README_JA.md)

**Unrefereed AI-generated research note, 24 December 2026.** Let $`F(n)`$ be the maximum size of a subset of the $`n\times n`$ integer grid containing no collinear triple. We use the implication (B) in Sections 2–10 of the [correlated thinning manuscript](../layered-15716/layered.pdf). All references to the prior manuscript concern that mathematical argument. We supply a new numerical certificate for its hypotheses.

**Proposed bound.** Subject to that reduction and the enclosures below,

```math
\liminf_{n\to\infty}\frac{F(n)}{n}\ge A
=\frac{402690119080084075584587}{256000000000000000000000}
=1.573008277656578420\ldots .
```

Thus $`F(n)\ge\lceil1.573008n\rceil`$ for every sufficiently large integer $`n`$. This uses a strict rounding of $`A`$. We give no effective starting size. Section 6 isolates a benefit of changing the order within the first three layers, even after allowing the thinning exponents to change.

## 1. Input to the reduction

In the unit square use a nonnegative density $`f`$, constant on half-open cells, and a total order of sites. For a pivot $`p`$ with positive density and label $`v`$, let $`f_i`$ be $`f`$ restricted to predecessors of label $`i`$. For $`0 < t<1`$ use the four directions $`(1,t),(1,-t),(t,1),(-t,1)`$. Write

```math
J_i(w)=\int_{\mathbb R} f_i(p+rw)\,dr,\qquad
\langle U,V\rangle=\frac{3}{\pi^2}\sum_w\int_0^1 U(w)V(w)\,dt .
```

With $`\eta=10^{-8}`$ and $`3\eta<\delta_i<1/3`$, the pivot test is

```math
H_v=2\delta_v+\sum_{i,j}\left(1+\eta-
\frac{\min(\delta_i,\delta_j)}{|\{v,i,j\}|}\right)\langle J_i,J_j\rangle <1.
```

Here the denominator counts **distinct** labels. Every line load $`\int f(p+rw)\,dr`$ for a primitive integer vector $`w`$ must also be below 2. Both inequalities require uniform slack. The fixed polygonal partition and piecewise affine comparisons below give uniformly bounded polygonal complexity for the predecessor sets. Ties use lexicographic order. For each pivot, segments of ties affect at most finitely many directions in the angular integral.

## 2. Density, labels and order

Use cell coordinates $`(X,Y)=160p`$, $`s=X+Y`$, $`d=X-Y`$. Read [density.csv](transfer/density.csv) as exact decimal rationals $`g_{ij}`$, with zero-based indices and the first index along $`X`$. For $`b=55,65,\ldots,125`$ let

```math
W_b=[50,154)^2\setminus[b,154)^2,\qquad
f=g+\sum_b\frac{160^2\,\mathbf1_{W_b}}{50000(104^2-(154-b)^2)} .
```

Each increment has integral $`1/50000`$. The total increase is $`0.00016`$. Each affected cell has positive original density and lies strictly after the early layers. The integral is $`A`$ by rational summation.

The old clock $`\tau`$ is the last $`161^2`$ entries in Alswek123's [v160.dat](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/blob/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160/v160.dat), divided by $`10^6`$. For the new clock $`\sigma`$, symmetrize [clock.csv](transfer/clock.csv) by averaging with its transpose and restore $`\tau`$ at vertices where $`\tau\le1.01`$. Interpolate each clock affinely on the two triangles separated by the southwest to northeast diagonal of each cell.

Process $`E=\{\tau<0.915\}`$ first, in the following three layers in order. Within each use increasing values of the indicated function. Put $`[u]_0^1=\min(1,\max(0,u))`$ and $`P(s)=\sum_{j=0}^3 c_j[s-76-j]_0^1`$ with $`c=(20,6,3,1)`$.

| Label | Part of $`E`$ | Clock |
|---|---|---|
| 1 | $`s<76`$ | $`5\lvert d\rvert-s`$ |
| 2 | $`76\le s<80`$ | $`2\lvert d\rvert+P(s)`$ |
| 3 | $`80\le s`$ | $`16s-\max(0,\lvert d\rvert-30)`$ |

After $`E`$, process all remaining sites by increasing $`\sigma`$. Assign labels 4 through 8 by the successive left endpoints $`0.915,0.956,1.008,1.063,1.12`$ of the **old** clock, with no upper cutoff on label 8. These labels specify the thinning rule and need not occur in chronological order. Set $`\delta_1=0.297,\ \delta_2=0.181`$ and use entries 3 through 8 of [exponents.csv](transfer/exponents.csv) verbatim. Its six equal final entries correspond to the one label 8. All tests below use the eight-label matrix directly.

[verify.py](transfer/verify.py) checks symmetry and the clock agreement on positive cells touching the early region. It also checks that the unrounded and rounded late clocks stay above the early threshold elsewhere, and that no clock triangle of positive density is flat. This permits a single late comparison against $`\sigma`$ for every cell including $`E`$. The first two local clocks are also nonconstant on each affine piece.

### Line capacity

By symmetry consider a primitive vector $`(b,a)`$ with $`b>0`$, $`|a|\le b`$. For $`b\ge5`$ the load is at most $`\max f/5<1.829`$. For $`b\le4`$ use the intercept $`bY-aX`$. With $`h=|a|>0`$, a cell $`(i,j)`$ starts at intercept $`\ell=bj-ai-\max(0,a)`$. Its contribution at $`\ell+k`$, $`0 < k < b+h`$, is

```math
\frac{f_{ij}}{160bh}\min(k,b,h,b+h-k).
```

This follows by intersecting two intervals in the line parameter. Their overlap varies linearly between integer breakpoints. Checking those intercepts therefore suffices for parallel lines. For the axes use the maximum row sum divided by 160. The exact comparison in verify.py gives a maximum below $`1.999981`$.

## 3. Early pivot checks

Write $`u_i`$ for the early predecessor chords and $`u=\sum_i u_i`$. The coefficients of the original quadratic polynomial are positive, so we may round the early density upward in units of $`10^{-5}`$. The following are bounds on angular integrals, including $`3/\pi^2`$ but excluding $`2\delta_v`$.

* [First layer](transfer/first.cpp). The cover gives $`\langle u,u\rangle\le0.577400`$. Multiply by $`0.703+\eta`$.
* [Second layer](transfer/second_weighted.cpp). With $`m=297,b=181,c=1000`$, the polynomial without $`\eta`$ equals

```math
Q=\frac{(2m(c-b)+b^2)u^2-(bu-mu_1)^2}{2mc}.
```

Given upper bounds $`U,A_1,A_2`$ on $`u,u_1,u_2`$, respectively, put $`L(z)=\max(0,bz-mA_1,(m-b)z-mA_2)`$. Then $`|bu-mu_1|\ge L(u)`$. The numerator with $`L`$ in place of the absolute value is increasing for $`z\ge0`$ because $`0\le L(z)\le mz`$, its slopes are at most $`m`$, and $`2m(c-b)+b^2>m^2`$. Substituting $`U`$ gives an integral at most $`0.637900`$. Since $`Q\ge0.819u^2`$, multiply by $`1+\eta/0.819`$.

* [Third layer](transfer/third.cpp). Let $`M`$ be the three-by-three discount matrix at $`v=3`$. For $`w=(0.82,-0.18,-0.18)`$, the leading principal minors of $`M-0.0756\,\mathbf1\mathbf1^\top-0.07ww^\top`$ are positive by exact arithmetic. Given $`A_{23}\ge u_2+u_3`$, we can bound the polynomial without $`\eta`$ by

```math
0.9244U^2-0.07\max(0,0.82U-A_{23})^2 .
```

The expression is increasing in $`U`$. The cover gives integral at most $`0.765700`$, and the polynomial is at least $`0.85u^2`$, so multiply the bound by $`1+\eta/0.85`$.

Adding $`2\delta_v`$ gives upper bounds strictly below $`0.999913,0.999901,0.999930`$ respectively.

### Covering the early chords

The programs split each unresolved pivot square into four. They use squares of side $`1/D`$ in cell coordinates and $`80D`$ bins per chart. Symmetry permits $`X\ge Y`$. Every positive cell intersecting $`s<80`$ lies inside $`E`$. The old clock has its extrema at the corners of each aligned sub-square.

On a half-ray of direction $`w`$ with parameter $`\rho>0`$, put $`s_w=w_X+w_Y`$ and $`d_w=w_X-w_Y`$. For the first clock, the necessary inequalities are $`5d_w-s_w\le0`$, $`(-5d_w-s_w)\rho\le10d`$ and $`s_w\rho\le76-s`$. For the second, include the first layer and consider every strip $`76+j\le s+\rho s_w\le77+j`$. If $`P_j`$ denotes the affine extension on that strip, require

```math
(c_js_w+2d_w)\rho\le P(s)-P_j(s),\qquad
(c_js_w-2d_w)\rho\le4d+P(s)-P_j(s).
```

The concave difference $`P-P_j`$ has its maximum at the nearest point of the pivot interval to $`76+j`$. Relax coefficients and right sides outward over each box and angular bin, then merge the intervals.

For the third layer the clock is the minimum of $`16s+30|j|+jd`$ for $`j=0,\pm1`$. To include both earlier layers, raise the threshold for $`j=0`$ to at least $`16\cdot80`$. The distance before any inequality can hold is bounded below by dividing lower bounds on the initial gaps by upper bounds on the positive rates of decrease and taking the minimum. Intersect with $`\tau\le0.915`$. The old clock is a minimum or maximum of the two affine planes of each cell, so this gives half-plane tests or a union bound.

At a fixed major coordinate the possible minor coordinates lie between two lines obtained from extreme slopes and pivot coordinates. The column integral includes positive jumps as soon as the upper line reaches them and subtracts negative jumps only once the lower line passes them. The third-layer cut uses the plane tests in each row. The final rows of the [three](evidence/first.log) [early](evidence/second.log) [logs](evidence/third.log) have zero unresolved boxes.

## 4. A direct cover for all later pivots

[The solver](check/fast.cpp.in) extends the [sector enclosure of Alswek123](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/blob/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160/sector.cpp). The replay reconstructs its exact source. We use the geometric method, with no assumption on the previously recorded sector maxima.

Round the density upward for the total chord and downward for the discount, both in units of $`10^{-5}`$. Round each clock vertex to the nearest multiple of $`10^{-9}`$. A comparison of two interpolated values can err by at most one unit. Advance the pivot time by that unit for the upper bound and retard it for the lower bound. The old clock used for labels is exact.

On a pivot triangle and a slope bin, enclose $`tJ`$ by interpolation in the three pivot vertices and two slope endpoints. For a complete rectangle the formula in the $`(1,t)`$ chart is a signed sum of positive parts $`[t(x-X)+Y-y]_+`$ at its vertices, positive at southeast and northwest, negative at the other two. Include the density and unit conversion. Aggregate coincident corners before bounding. For a positive coefficient use endpoint interpolation by separate convexity. For a negative coefficient choose one common supporting plane of the positive part on the whole product domain. Reverse the signs to enclose the negative chord from above.

For a clipped triangle each edge gives $`(a+bt)r\le u(p)`$, where $`u`$ is affine on the pivot triangle. On a bin with fixed denominator sign, bound $`tu(p)/(a+bt)`$ at each pivot vertex by a secant or midpoint tangent according to curvature. Its second derivative is $`-2abu(p)/(a+bt)^3`$. The intersection length is the positive part of the sum of an upper endpoint and a negated lower endpoint. For an upper bound any valid pair suffices. For the negative length take the maximum over the negated endpoint candidates on each side and allow the common bound zero. If a denominator can vanish, the lower calculation can drop the piece and the upper calculation can use a cell-width bound. Reflections and transposition supply all four charts.

On the bin $`t=(j+x)/N`$, $`0\le x\le1`$, $`j\ge1`$, dividing by $`t`$ changes the interpolation variable to

```math
y=\frac{(j+1)x}{j+x},\qquad 0\le y-x\le\frac{x(1-x)}j .
```

For nonnegative endpoint upper values $`a,b`$ of the total chord, the bin average of its square is at most

```math
(a^2+ab+b^2)/3+(b-a)_+b/(3j).
```

Indeed the linear interpolant in $`x`$ gives the first term, and the possible increase of its square is bounded by $`2b(b-a)_+(y-x)`$. The first bin uses column maxima. For the pivot interpolation, convexity of the square preserves the upper bound. Keep the three integrated vertex bounds separate until subtracting the discount.

### A reusable affine lower bound

Drop discount terms involving label 8 in the two chord indices. The pivot itself may have any late label. With $`d_i`$ the exponents rounded down to multiples of $`10^{-8}`$, let $`B_{ij}=\min(d_i,d_j)/|\{v,i,j\}|`$ for $`1\le i,j\le7`$. It is entrywise nonnegative and positive semidefinite. Choose a uniform random permutation of the labels. For $`s\ge0`$ take the vector with entry $`i`$ indicating both $`d_i\ge s`$ and that $`i`$ is at or after $`v`$ in the permutation. Its expected outer product, integrated over $`s`$, equals $`B`$.

If $`a,b`$ are signed lower endpoint values of a component, the same substitution gives the lower bound $`(a+b)/2-(a-b)_+/(6j)`$ on its bin average. Preserve signed values under affine interpolation. A component may be replaced by zero on the **whole** parent triangle. The first bin contributes zero to our lower bound. Write $`L(p)`$ for the resulting affine lower bound vector and take one fixed nonnegative vector $`h`$ for the bin, using the rounded vertex average clipped at zero. Then

```math
\overline{J^\top B J}\ge 2h^\top B\overline{J}-h^\top Bh
\ge 2h^\top B L(p)-h^\top Bh .
```

The bar denotes a bin average. The first inequality expands the nonnegative quadratic form on $`J-h`$, and the second uses $`Bh\ge0`$. The right side is affine in $`p`$. After angular summation the same lower bound can be interpolated at the vertices of any child triangle. Since the true discount is nonnegative, first reduce $`3/\pi^2`$ to $`0.303963`$, then substitute the signed lower bound. Round downward even for negative values. Clipping at individual vertices would not in general preserve an affine lower bound. The upper term uses $`0.303964`$ and rounds up.

## 5. Coverage and rounding

Both clocks and the density are invariant under transposition. Enumerate every positive cell with $`i\ge j`$ and maximum vertex value of $`\tau`$ at least $`0.915`$. Start with the two diagonal triangles, skipping only triangles wholly below the late threshold. Test every pivot label between the minimum and maximum old-clock values. On each child, subtract the affine discount bound from the upper term before taking the maximum over vertices. Include $`2\delta_v`$ rounded upward. Split failures four ways. If the upper accumulator saturates, the triangle cannot pass. Signed integer overflow terminates the program.

The [record](evidence/verified.log) covers 10,954 cells with 7,523,838 accepted triangles and 1,001 early-only skips. The maximum accepted upper bound was $`999999999/10^9`$. The smallest required side was $`1/256`$ of a cell. The [audit](check/audit.py) recomputes the target set, checks tree counts and area and verifies the integer digest. Recomputing the geometric bounds requires the full solver.

These uniform inequalities give the claimed liminf via (B). To retain more certified slack, scale $`f`$ by $`r=1.573004/A`$. The new score is $`2\delta_v+r^2(H_v-2\delta_v)`$. Its slack exceeds $`0.406(1-r^2)>0.0000022`$ at every pivot.

## 6. What changing the order buys

Keep the density shape, labels and late clock fixed. Replace all three early orders by increasing $`s`$ within each layer. Even optimizing all eight exponents cannot pass the same criterion at mass $`1.572998`$ or above.

To see this, set $`\eta=0`$ and use the comparison vector $`a`$ below, whose zero last component is used only for this obstruction. The last column gives integer lower bounds for $`10^9(H_v-2a_v)`$ before scaling. The first two rows are one-sided limits from smaller $`s`$. Bounded convergence applies because almost every line meets the polygonal boundaries in finitely many points.

| $`v`$ | $`X`$ | $`Y`$ | $`a_v`$ | Lower bound |
|---:|---:|---:|---:|---:|
| 1 | 51.5 | 24.5 | .25763 | 484781576 |
| 2 | 65.75 | 14.25 | .16994 | 660159042 |
| 3 | 82 | 5 | .11754 | 764962172 |
| 4 | 95.860886 | 2.860886 | .05805 | 883943186 |
| 5 | 76.626061 | 23 | .03956 | 920927086 |
| 6 | 96 | 16.213060 | .01895 | 962138837 |
| 7 | 96 | 24.072291 | .00324 | 993557554 |
| 8 | 147 | 48 | 0 | 1000013087 |

[The lower solver](check/obstruction.cpp.in) rounds densities down to $`10^{-7}`$ and computes all eight components at a fixed pivot. It discards bin zero and uses zero on a whole bin for a component with either endpoint lower bound negative. For nonnegative endpoint vectors $`u,w`$ and the score polynomial $`Q`$ excluding the exponent cost, integrate the linear interpolation in $`x`$ to get $`(Q(u)+Q(u,w)+Q(w))/3`$ with the associated symmetric bilinear form. The substitution in Section 4 can lower this by at most

```math
\frac{\max(\sum_i u_i,\sum_i w_i)}{3j}\sum_i(u_i-w_i)_+ .
```

This follows by bounding the partial derivatives by twice the maximum total chord, since all coefficients lie between zero and one. The last row uses $`2^{21}`$ bins per chart and the others $`2^{17}`$.

[Exact arithmetic](check/summarize.py) shows $`2a_v+(1.572998/A)^2 L_v/10^9>1`$ for every last-column entry $`L_v`$. For any admissible vector $`\delta`$, set $`h=\max_i(\delta_i-a_i)>0`$ and take a maximizing label $`v`$. Each discount increases by at most $`h`$. Each original coefficient is at least $`b=1-\max_i a_i>2/3`$. Thus at its witness, using the scaled field and $`h<1/3`$,

```math
H_v(\delta)\ge 2(a_v+h)+(1-h/b)(H_v(a)-2a_v)
>1+h\left(2-\frac{1-2a_v}{b}\right)>1 .
```

Increasing mass only increases the quadratic contribution. The obstruction concerns this family of tests, leaving the original extremal problem and other schedules unrestricted.
