# Bounding directions near the axes in the late sweep

[Overview](README.md) · [Angular cost](PROOF.md#3-angular-cost) · [Enclosure proofs](ENCLOSURES.md) · [Japanese source](source/review/axis_proof_ja.md)

The input is the corrected $`160\times160`$ table in `extended/candidate.npz` in the [replay archive](ntl_157802_full_replay_20261225.zip). The [implementation](source/fullcheck/) combines Claude's near-axis estimate for the 1.5756 candidate with GPT's affine bound on a parent triangle for the 1.57802 candidate. The verifier evaluates the corrected input afresh. It uses no pass decisions from the earlier candidate.

## Why the total chord suffices

Let $`v`$ be a late pivot role. Write $`J_i`$ for the nonnegative integral of the density along the earlier part of the chord in role $`i`$. The [angular integrand](PROOF.md#3-angular-cost) in one direction, also denoted by $`Q_v`$ here for consistency with the archived Japanese note `original/notes/ntl_curve_157802_ja.md`, is

```math
Q_v=\sum_{i,j}(1+10^{-8}-\lambda_{v;ij})J_iJ_j.
```

The smallest width exponent is $`5\cdot10^{-8}`$. Every discount is at least $`\min(w_i,w_j)/3`$, which exceeds the $`10^{-8}`$ cushion. Thus $`Q_v\le(\sum_i J_i)^2`$. This bound can replace the entire contribution of a slope bin. The verifier applies no further discount to a bin evaluated this way.

## A common bound for a band of slopes

Work in cell coordinates. To change the dominant axis, interchange both coordinates and the two array indices. Suppose the triangle $`P`$ containing the pivot lies in $`[X_0,X_1]\times[Y_0,Y_1]`$ and the signed slope is $`t\in[l/f,r/f]`$. For any pivot $`(X,Y)`$ in $`P`$, the height of the line through it in column $`i\le x\le i+1`$ satisfies

```math
Y_0+\min B/f\le Y+t(x-X)\le Y_1+\max B/f,
\qquad
B=\{uv:u\in\{l,r\},\,v\in\{i-X_1,i+1-X_0\}\}.
```

These four endpoint products bound the product of two intervals, including the case of negative slopes. The implementation scales coordinates by $`D=1638400000`$ and includes cells that merely touch the closed interval.

For a late pivot, all early predecessors satisfy $`S=T<0.978`$. The [table checker](source/review/audit_table.py) confirms that $`S=T`$ on cells meeting the early stage and that $`S\ge0.978`$ on every other cell. Late predecessors have smaller $`S`$ than the pivot, apart from ties. A tie lies on a level set of a piecewise affine clock that is nonconstant on each triangle. For each fixed pivot, exceptional directions along these level sets do not affect the angular integral. Set

```math
q=\left\lceil 10^{12}\,\max\left(0.978,\max_{p\in\mathrm{vertices}(P)} S(p)\right)\right\rceil.
```

The clock $`S`$ is affine on the original triangle containing $`P`$, so its maximum on $`P`$ occurs at a vertex. On each cell its minimum occurs at a corner. Requiring the minimum of $`10^{12}S`$ at the four cell corners to be strictly less than $`q`$ therefore retains every cell needed for the integral.

Let $`g_i`$ be the largest density among cells in column $`i`$ that pass this clock test and meet the height interval above. If there are none, put $`g_i=0`$. In normalised coordinates a column has width $`1/160`$ along the dominant axis. Consequently the whole triangle and slope band satisfy

```math
\sum_i J_i \le \frac{\sum_{i=0}^{159} g_i}{160} \le s/10^6,
\qquad
s=\left\lceil\frac{10^6\sum_{i=0}^{159}g_i}{160}\right\rceil.
```

The function `strip` in [axis.cpp](source/fullcheck/axis.cpp) computes $`s`$. Since the table stores densities scaled by $`10^{12}`$, it divides the integer sum by $`160\cdot10^6`$ and rounds up.

## Replacing bins and passing the bound to subtriangles

Write $`N=n\,\mathrm{ratio}`$ for the number of subdivisions in the shared calculation. Here $`n`$ is the base subdivision count. In the first slope band $`f=8N`$. The routine considers up to the 64 bins nearest the axis among the $`N/4`$ bins in each of four orientations. Moving away from the axis, the bands are $`[0,1],[1,2],[2,4],\ldots,[32,64]`$ divided by $`f`$, truncated to the bins available. For a negative slope, reflect the interval and reverse the bin order. The column maxima are shared across a band, but each bin has its own replacement decision.

Let $`C_0,C_1,C_2`$ be the three vertex numerators from the shared affine upper bound for one bin. Integrating the square of an affine function with endpoint values $`p,q`$ gives the numerator $`p^2+pq+q^2`$ after taking out a common factor. In the same units the constant bound gives $`3s^2`$ at each vertex. The integration weight for the band next to the axis is one. Thus if $`H_i`$ are the accumulated numerators, the simultaneous update

```math
H_i\longleftarrow H_i-C_i+3s^2,\qquad i=0,1,2,
```

still gives an affine upper bound on the entire triangle. The code accepts the update only if it reduces the largest of the three accumulated values. It considers each bin at most once and uses a single method across the three vertices of that bin. Taking separate minima at different vertices would lack this justification.

The affine bound on a parent therefore remains valid on its children by barycentric interpolation. Some children can pass even when the parent fails the test.

## Scope and checks

- The additions are `cap_inputs` and `tighten` in [shared.py](source/fullcheck/shared.py), together with [axis.cpp](source/fullcheck/axis.cpp). They apply only to the affine bounds for late roles 18–20. The early clock is $`U`$, so the implementation does not use pruning based on distance order.
- [verify_axis.py](source/fullcheck/verify_axis.py) enumerates the bands separately. It uses Python integers to reconstruct the original bin contributions and all three vertex values after substitution. The comparison agreed on 60 triangles and 1,680 bands. The [full replay](source/review/replay.log) also recomputed the saved subdivision trees over the entire domain.
- The input range fixes $`D`$ and the table scale as above, with $`f\le65536`$. Both the parent-to-child refinement factor and the slope refinement factor are at most 16. Absolute column coordinates are at most $`160D`$. In the band calculation $`2\cdot160D\cdot65536<2^{63}`$, and the sum of the scaled column maxima is bounded by $`160\cdot12\cdot10^{12}<2^{63}`$. The quadratic contributions of individual bins are accumulated in signed 128-bit integers. The `old_bin` routine reconstructs the residual in the same rounding order as `assemble` in [price.cpp](source/fullcheck/price.cpp).
- The [timing comparison](source/review/paired_axis.log) used the same samples for both methods and alternated their execution order. It did not multiply in the speedup from the patch for 1.5756. The asymptotic conclusion still requires the [shared-modulus probability argument](source/theory/shared.md), even if every numerical test passes.
