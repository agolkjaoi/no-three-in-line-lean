# Certifying chord bounds from cells

**Local Lean checkpoint, 27 December 2026.** The new implication in [NodeTarget](NTL157/NodeTarget.lean) is

~~~lean
NTL157.Node.target_of_cells (h : NTL157.Node.Certificates) : Target157802
~~~

Its conclusion gives at least $`1.57802n`$ points with no three collinear for every sufficiently large $`n`$. **The hypothesis has not been constructed for the full table.** The proof supplies the uniform angular enclosures in [FOLD.md](FOLD.md) from cell data. The remaining application needs valid local witnesses and passing numerical comparisons on a complete subdivision.

## 1. Local geometry

For a triangle $`D`$ let $`w`$ be nonnegative barycentric coordinates summing to one, $`z=D(w)`$ a supported pivot of role $`v`$ and $`t`$ a slope in an open bin $`(l,r)`$. Set $`u=(t-l)/(r-l)`$. Write

```math
\mathcal{V}_E(w,u)=\sum_{i=0}^2 w_i((1-u)E_{i0}+u E_{i1}).
```

A [sheet](NTL157/NodeBase.lean) has six real endpoint entries. It bounds a region if the span of the radial parameters of points in the region is at most $`\mathcal{V}_E(w,u)`$ for every eligible $`w,t`$. A span is the supremum of pairwise parameter differences with zero adjoined. This convention works for empty sets and open boundaries.

There are two ways to handle a source piece.

* [Individual pieces](NTL157/NodeSingle.lean) retain clock and geometric cuts. A pair of bounding faces suffices. Special cases allow an empty region, a parallel separating face, a nonpositive signed bound or a one-pixel fallback.
* [Whole pixels](NTL157/NodeWhole.lean) can replace a family of source pieces, including several pieces in one pixel. Group by pixel first. On a line the pieces have disjoint convex sections, so the **sum** of their spans is at most the pixel span. For the shared pass one may first enlarge the two source triangles to their open interiors. [NodeCell](NTL157/NodeCell.lean) and [NodeCells](NTL157/NodeCells.lean) justify this grouping.

[NodePlan](NTL157/NodePlan.lean) requires an explicit choice of individual pieces and coverage of all remaining positive-density pieces by whole cells. The latter can be different for each role. It adds the weighted individual and whole-pixel sheets and compares each entry with the proposed integer endpoint in millionths. [NodeMixed](NTL157/NodeMixed.lean) proves that this comparison implies the required role or common chord inequality throughout the bin.

## 2. A signed face calculation

Take an affine inequality $`f(q)\le g(z)`$ valid on the source region. The cap can depend on the pivot, which is essential for a moving clock. [NodeRoot](NTL157/NodeRoot.lean), [NodeClock](NTL157/NodeClock.lean) and [NodeWall](NTL157/NodeWall.lean) prove the relevant static faces and same-phase clock comparisons. A supported pivot in a closed descendant of a root uses that root's clock because it lies in an open source triangle. A source from a strictly later phase contributes nothing.

Substituting $`q=z+s d_c(t)`$ gives

```math
(\nabla f\cdot d_c(t))s\le
\sum_i w_i\bigl(g(D_i)-f(D_i)\bigr).
```

The gradient factor is affine in $`t`$. Choose $`\sigma=1`$ for an upper bound on $`s`$, or $`-1`$ for an upper bound on $`-s`$. For a positive scale $`k`$ let $`a,b`$ be $`k\sigma`$ times the gradient factor at the two cuts. Require $`a,b\ge0`$ and $`a+b>0`$. Take a radial scale $`\tau>0`$ and an upper numerator $`p_i\ge k\tau(g(D_i)-f(D_i))`$ at each vertex. Then

```math
D_u\,\tau\sigma s\le\sum_i w_i p_i,\qquad D_u=(1-u)a+ub.
```

Since $`D_u>0`$ in the open bin, it suffices to produce endpoint integers $`x,y`$ at each vertex with $`p\le D_u((1-u)x+uy)`$. The sign of $`p`$ may differ among vertices.

**Positive numerator.** Require $`a,b>0`$. Use $`x=\lceil p/a\rceil`$ and $`y=\lceil p/b\rceil`$. The diagonal terms satisfy $`ax,by\ge p`$. The mixed term satisfies $`ay+bx\ge 2p`$ by $`(a-b)^2\ge0`$. Expanding the product proves the claim. See [NodeSecant](NTL157/NodeSecant.lean).

**Nonpositive numerator.** The secant can fail. For $`p=-6,a=1,b=3`$ its midpoint is $`-4`$ while the required upper bound is at least $`-3`$. Instead take $`z_0=\max(-C,\lceil 2p/(a+b)\rceil)`$ with $`C\ge0`$. Use

```math
x=\left\lceil \frac{2z_0 b}{a+b}\right\rceil,\qquad
y=\left\lceil \frac{2z_0 a}{a+b}\right\rceil .
```

The key inequality is $`4D_u D_{1-u}\le(a+b)^2`$. Multiplication by $`z_0\le0`$ reverses its direction. Hence

```math
D_u((1-u)x+uy)\ge
\frac{2z_0D_u D_{1-u}}{a+b}\ge \frac{z_0(a+b)}2\ge p.
```

This argument tolerates one vanishing denominator endpoint. [NodeRound](NTL157/NodeRound.lean) proves the integer inequalities using signed quotients and remainders truncated toward zero. [NodeTangent](NTL157/NodeTangent.lean), [NodePanel](NTL157/NodePanel.lean) and [NodeSlope](NTL157/NodeSlope.lean) prove the real inequalities and barycentric combination. [NodeSide](NTL157/NodeSide.lean) connects them to an actual wall. The choice of a valid face may be heuristic.

**Combining the two sides.** Apply the estimates to opposite parameters of a pair, add the signed rows and restrict to a fine subinterval with endpoints $`j/m,(j+1)/m`$ of the coarse interval. At either endpoint $`k/m`$ the upper integer for a signed pair $`X,Y`$ is

```math
\left\lfloor\frac{\max(0,(m-k)X+kY+m-1)}{m}\right\rfloor .
```

Clipping happens after restriction. The new interpolant is nonnegative and dominates the signed majorant. [NodeClip](NTL157/NodeClip.lean) includes the power-of-two shift formula. [NodeCut](NTL157/NodeCut.lean) and [NodePair](NTL157/NodePair.lean) prove the span bound. A nonpositive coarse sum at all six endpoints justifies skipping the interval. [NodeStop](NTL157/NodeStop.lean) supplies the fallback $`1/160`$ since one coordinate of a chart ray moves at unit speed.

## 3. Whole-cell cancellation

Use chart coordinates $`X,Y`$ with $`X`$ the main coordinate and $`Y`$ the transverse coordinate multiplied by the slope sign $`\epsilon`$. In these coordinates a ray has slope $`t>0`$. For an original pixel corner $`j`$ write

```math
h_j(z,t)=Y(z)-Y(j)+t(X(j)-X(z)),\qquad h^+=\max(0,h).
```

The increase of a line's height inside a vertical strip $`[a,b]`$ equals the increase of the clipped function $`(y-a)^+-(y-b)^+`$. Applied at both horizontal ends of a pixel, this shows

```math
t\,\mathrm{span}(\text{pixel})
\le \epsilon (h_{10}^+ + h_{01}^+ - h_{00}^+ - h_{11}^+).
```

The corner labels use the original coordinates. [NodeRect](NTL157/NodeRect.lean) and [NodeChart](NTL157/NodeChart.lean) include the reflection and reversal of the radial parameter. Multiply by the pixel densities and collect equal corners **before** bounding. [NodeCorners](NTL157/NodeCorners.lean) and [NodeMass](NTL157/NodeMass.lean) justify the resulting signed loads $`c_j`$ and the removal of zero loads.

For a mesh of resolution $`n_0>0`$ with $`n_0t=k+u`$, $`k\ge1`$, and scale $`d>0`$, tabulate the six values of $`n_0d\,h_j`$. [NodeSample](NTL157/NodeSample.lean) proves exact interpolation for these separately affine quantities. For $`c_j\ge0`$, interpolate the six positive parts as an upper bound on the positive part of the interpolant. For $`c_j<0`$, upper bound the signed contribution by either zero or the signed affine sheet. This choice is common to the triangle and bin for that corner. The signed combination is now a single sheet.

At a vertex suppose the two resulting numerator bounds are at most $`kV_0`$ and $`(k+1)V_1`$, respectively, for nonnegative integers $`V_0,V_1`$. The difference between their interpolation and $`(k+u)((1-u)V_0+uV_1)`$ is at most $`u(1-u)(V_1-V_0)`$. Thus adding

```math
e=\left\lceil\frac{\max(0,V_1-V_0)}{4k}\right\rceil
```

to both entries suffices before dividing by $`d`$. [NodeError](NTL157/NodeError.lean), [NodeHinge](NTL157/NodeHinge.lean) and [NodeBulk](NTL157/NodeBulk.lean) prove the whole argument, with a separate $`e`$ for each vertex. The first bin touching zero can use individual pixel faces. No division by $`k=0`$ is used.

## 4. A tighter strip bound at an axis

For the late roles, take a bound $`H`$ on the pivot clock at the three vertices of $`D`$. If the shared predecessor region in a pixel is hit, then the smallest of the four $`S`$ values of that pixel is **strictly** less than $`H`$. Indeed the shared region uses the open triangle and its two diagonal vertex values differ for the literal table. Both coefficients are positive, so the affine clock is strictly above the four-corner minimum. See [NodeMin](NTL157/NodeMin.lean).

For each slab of width $`1/160`$ along the main coordinate, the transverse ray coordinate at slab position $`x`$ is

```math
y(z)+\epsilon t(x-X(z)).
```

Here $`y`$ is the unsigned transverse coordinate. This expression is affine in each of the pivot, slope and slab position separately. The three pivot vertices, two bin endpoints and two slab endpoints give 12 values. A pixel is retained when some value lies below its top edge and some value lies above its bottom edge. [NodeWindow](NTL157/NodeWindow.lean) and [NodeBounds](NTL157/NodeBounds.lean) prove that this test retains every hit. The original bounding box can also enclose the twelve values.

If $`M_i`$ bounds the nonnegative densities retained in slab $`i`$, its contribution is at most $`M_i/160`$. This uses disjoint open source triangles and unit speed in the main coordinate. [NodeStrip](NTL157/NodeStrip.lean), [NodeStripSum](NTL157/NodeStripSum.lean) and [NodeAxis](NTL157/NodeAxis.lean) justify any integer cap $`b`$ with $`\sum_i M_i/160\le b/10^6`$. One test can be used on a larger slope block containing multiple bins.

**A two-index improvement.** Let integers $`L,U`$ bound all twelve transverse positions in units of $`1/d`$ of a pixel, $`d>0`$. A hit in transverse pixel $`j`$ requires $`L < d(j+1)`$ and $`dj < U`$. Equivalently,

```math
\left\lfloor L/d\right\rfloor \le j \le \left\lfloor (U-1)/d\right\rfloor .
```

[NodeTrim](NTL157/NodeTrim.lean) proves these endpoints, their inclusion in the old scan from $`\lfloor (L-1)/d\rfloor`$ through $`\lfloor U/d\rfloor`$, and the implication to the strip certificate. All floors here round **down**, also for negative coordinates. Clamp to the grid as usual. With the external variable names the new endpoints are `floor_div(left,D*f)` and `floor_div(right-1,D*f)`. One can use exactly the same outer rectangle as before. A second optional change takes the extrema of the 12 values directly, retaining the dependence between the pivot coordinates. No archived source was changed.

## 5. Checks on the archived design

[check_window.py](check_window.py) reads the pinned arrays and the saved trees. In shard $`s`$ it skips $`(47s)\bmod117`$ complete roots in preorder and takes the first subsequent shared-method leaf with a possible late role. It uses the parent triangle for an inherited calculation. All calculations use integer coordinates. Each of the 120 selected roots contributes two axes, two signs and seven dyadic blocks with upper numerator $`1,2,4,8,16,32,64`$. There are 20 parent evaluations.

| Quantity | Result |
|---|---:|
| Slab tests | 537,600 |
| Slab maxima reduced | 11,046 |
| Blocks with a smaller rounded cap | 1,887 / 3,360 |
| Blocks improved by strict edges alone | 1,540 |
| Blocks improved further by the 12-value test relative to strict edges | 469 |
| Blocks improved at both steps | 122 |
| Sum of old caps in millionths | 3,215,772,065 |
| Drop from strict edges | 15,671,610 |
| Further drop from using the 12 values | 250,370 |
| Sum of final caps in millionths | 3,199,850,085 |

The strict-edge step accounts for 98.43% of the total drop in this **unweighted sample of caps**. Blocks differ in width. Some caps may never be selected. This statistic gives no estimate of the change in the accepted angular scores, runtime or asymptotic lower bound.

## 6. Reproduction and scope

Follow the pinned setup in [README.md](README.md). The commands below rebuild Lean, check the tree structure, test the arithmetic and repeat the strip comparison.

~~~text
python -E -B -S check.py --jobs 5
python -E -B -S check_mirror.py
python -E -B -S check_node.py
python -E -B -S check_window.py
~~~

[check_node.py](check_node.py) includes the failing negative secant and a failing uncorrected hinge interpolation. It checks 825 synthetic signed rows including 150 endpoint poles, 4,125 product inequalities, 6,575 clipped cuts, 666 interior span samples and 2,880 signed-hinge samples. The script and the strip comparison are independent Python arithmetic checks. Neither executes the external C++ kernels.

[NodeDirect](NTL157/NodeDirect.lean) and [NodeShared](NTL157/NodeShared.lean) produce the integer score objects of [FOLD.md](FOLD.md). [NodeTarget](NTL157/NodeTarget.lean) permits increasing normalized bounds and restricting a parent plane before the final comparisons. It then invokes the existing endpoint theorem.

The open task is to build the complete witness. In particular, the geometric validity of each chosen wall, any discarded region, the source partition, the input bounds and all finite scores must be supplied. The library proves standard wall, phase, clock and empty-region rules. Arbitrary claims of wall validity or emptiness still require proofs. The saved tree tags do not supply this information. The new theorem uses mathematical integers and reals and does not certify a parser, a particular optimization strategy, machine arithmetic or the full numerical replay. The design and the claimed constant are unchanged.
