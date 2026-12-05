# A warped square-root wavefront

**Current corollary.** For every sufficiently large integer $n$, the manuscript's Theorem 1.1 gives at least $\lceil 1.54041n\rceil$ points with no three collinear in the $n\times n$ grid. The scale is 0.997 and the retained mass is exactly 1.540417841. Every root box passed. The largest certified finite-schedule risk is at most 0.999999987451. [Complete arithmetic record](record.json)

This is a computer-assisted corollary of Theorem 1.1 of the unrefereed 481-phase manuscript. All four parity types use one spatial density and one clock. The new freedom is to change the relative arrival times of points on the same square-root level set. The starting square-root wavefront is due to radon_spectrist. [Theorem 1.1](../481-phase/sections/01_overview.tex) · [Earlier wavefront construction and attribution](../wavefront/README.md)

## Input and finite schedule

Let $H$ be the symmetric $20\times20$ density table (denominator $10^4$), and let $\Phi$ be given by the symmetric $(k+1)\times(k+1)$ nodal table (denominator $10^6$). On each of the $k\times k$ macro squares, interpolate $\Phi$ affinely on the two triangles sharing the southwest-to-northeast diagonal. For the $k=10$ input, the clock and unscaled mass are

$$ T(x,y)=\sqrt{x}+\sqrt y+\Phi(x,y),\qquad \int H=1.545053. $$

The record gives a rational scale $s\le1$ and the spatial cover. Retain the cells accepted by the cover, and set the density to zero in any unresolved final boxes. The integral after scaling and this possible removal is the mass in the record. [Integer tables](input.json) · [Verification record](record.json)

For the finite schedule, subdivide the square into $M\times M$ open cells with $M=10^{48}$ and order them by the clock at their lower-left corner, processing ties together. The mesh aligns with all density and cover cells. Use rate $sH/6$ on the cells of each phase for duration 6, with zero rates on cell boundaries. All rates, durations and spatial endpoints are rational; only the ordering uses algebraic numbers.

Before scaling or deletion, the maximum capacity over primitive directions of heights 1 through 6 is $398579/200000$. For height $h\ge7$ it is at most $B/h$, where $B=10693/2000$ bounds $H$. These follow from exact extremal-intercept sweeps and the unit major-coordinate length bound, respectively. Designate heights through 12 and use $K=1.995$, $\lambda=0.8$ and $\rho=0.05$. The four equal fields give angular risk $D/2$ times the sum of the four slope integrals of squared earlier chord mass, with $D=30397/50000$. [Capacity and risk definitions](../481-phase/sections/01_overview.tex)

## Angular enclosure

1. **Root deadlines.** Cover the square by closed rational root boxes. On each intersected macro square, bound the two square roots by their values at the upper corner, rounded upward. Bound $\Phi$ at rectangle corners and intersections with the macro diagonal. Round the resulting time up to a shared time level $t$. The same earlier field at this time bounds all roots assigned to it.

2. **An outer polygonal field.** Each density cell aligns with the macro triangles. On every aligned small triangle the clock is concave. Affine interpolation of downward-rounded vertex times gives a pointwise lower bound. The sublevel polygon of this interpolant at $t$ therefore contains all true earlier donors. Intersections on horizontal, vertical and diagonal edges are rounded toward the excluded vertex, enlarging the polygon inside its original triangle. A square with all four vertex bounds above $t$ is empty by concavity on its two triangles. A square with all four below $t$ may be included in full. The remaining squares are subdivided to the recorded depth before clipping.

3. **One angular interval.** Write the secondary coordinate as $v=d+m(u-1/2)$ in major coordinate $u$. For a slope bin of width $1/N$, let $m_0$ be its midpoint. If the true intercept is in a bin of width $1/b$ centered at $d_0$, then the secondary coordinate at any $u$ differs from $d_0+m_0(u-1/2)$ by at most $W(u)=1/(2b)+|u-1/2|/(2N)$. The code adds one integer unit of padding at the working intercept scale. Reflection of the secondary coordinate and interchange of the two coordinates supply the four charts.

4. **Signed density jumps.** At a fixed $u$, the polygonal field is a sum of signed jumps $a_e\mathbf1_{v\ge y_e(u)}$ along oriented nonvertical edges. Collinear overlapping edges may be combined by summing their jumps. For an upper bound evaluate a positive jump at the top of the allowed strip and a negative jump at its bottom. Split edges at $u=1/2$. The adjusted intercept threshold $y_e(u)-m_0(u-1/2)-\operatorname{sgn}(a_e)W(u)$ is now affine along each edge. Integrating its indicator in $u$ gives a ramp between the two endpoint intercepts, then a constant. The verifier rounds the ramp value at the first in-range bin and its slope upward, including for negative jumps. Edges parallel to an exceptional line affect a null set of angles.

5. **Complete cover.** For each root box and slope interval, take the maximum chord upper bound over every intercept bin its lines can meet. The endpoints for this range are obtained at corners of the root box and endpoints of the slope bin. Round the chord upward to units of $10^{-5}$ and square it. Sum over the four charts and multiply by $D/(2N\,10^{10})$ for the risk. Every box that exceeds the acceptance threshold is subdivided at the next stage, or removed if it remains unresolved at the final stage. The replay reconstructs the full base grid and every child of each unresolved parent in sorted order. It checks both the ordered root IDs and the complete vectors of squared chord sums against the recorded hashes.

## Transfer from a continuous clock

Let $L$ bound the absolute coordinate slopes of $\Phi$. The clock varies on each finite mesh cell by at most $\eta=2/\sqrt M+2L/M$. A donor admitted by a root deadline satisfies $T(z)\le T(p)+2\eta$. Each major-coordinate line splits into at most $4k+1$ segments of affine correction for this macro grid. On each segment the clock has second derivative at most $-1/4$ from its primary square root. This also applies by continuity at endpoints and with a constant secondary coordinate.

On a monotone branch of such a function the preimage of a band of width $e$ has length at most $\sqrt{8e}$, by integrating the curvature bound from the end nearer the maximum. There are at most two branches. Thus the extra major-coordinate length is at most $2(4k+1)\sqrt{16\eta}$. With the checked value of $L$ this is bounded by $14(4k+1)10^{-12}$. Each unscaled chord integral is at most $B$, so its squared increase is at most twice $B^2$ times this length. Multiplying by the four chart weights gives the unscaled allowance $E=4DB^2\,14(4k+1)10^{-12}$. After scaling, an unscaled continuous upper bound $U$ gives finite risk at most $s^2(U+E)$. Removing density elsewhere can only decrease chord integrals.

If $R<1$ is the recorded maximum finite risk over retained boxes, put $e=1-R$. One may take $r_*=1-3e/4$, $d=1-e/2$, $\gamma=1-e/4$ and $\xi=\zeta=e/16$. These meet the strict hypotheses of Theorem 1.1. Its conclusion supplies a legal output of size at least $\lceil cn\rceil$ for every sufficiently large $n$ and every fixed $c$ below the retained mass.

## Reproduction

The record lists each pass's test scale and its cover statistics. A pass may flag boxes at a larger scale than the final one. This yields a finer partition while preserving all upper bounds for the final density. For a short numerical check, `--controls` tests signed ramps against exact rational integrals, tests a uniform field with an analytically known corner risk, and rechecks selected boxes at each pass's full resolution.

From the repository root, the first command uses the Python standard library to verify the finite arithmetic with the recorded angular maxima. The second regenerates the full angular cover from the tables and requires NumPy and Numba. The geometric verifier uses integer arithmetic; the floating-point starting guess for an integer square root is corrected by exact comparisons. Source and input are sufficient for the full run.

```sh
python docs/paper/warped-wavefront/verify.py --bounds-only
python docs/paper/warped-wavefront/verify.py --controls --threads 3
python docs/paper/warped-wavefront/verify.py --replay --threads 6
```

## Recorded angular cover

| Root grid side | Boxes checked | Boxes requiring refinement or omission |
|---:|---:|---:|
| 2,048 | 4,194,304 | 853,140 |
| 8,192 | 13,650,240 | 647,412 |
| 32,768 | 10,358,592 | 72 |
| 65,536 | 288 | 0 |
