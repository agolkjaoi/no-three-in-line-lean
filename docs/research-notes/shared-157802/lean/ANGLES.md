# A fixed polygonal schedule suffices for the 1.57802 target

**Local Lean checkpoint, 27 December 2026.** [AngleStatic](NTL157/AngleStatic.lean) proves
`NTL157.Angle.target_of_static : StaticInputs → Target157802`. The conclusion is
```math
\exists N\ \forall n\ge N\ \exists S\subseteq\{0,\dots,n-1\}^2:
\quad S\text{ has no three distinct collinear points},\quad
157802n\le100000|S|.
```
**This is an implication.** Its input refers only to the unit square. In particular no probability estimate, asymptotic estimate, sequence of schedules or discrete risk bound is an input. [KNOTS.md](KNOTS.md) specializes this theorem to the four literal arrays, proving the density, line tests and plan coverage. The full angular subdivision still requires verification. Section 5 distinguishes the Lean construction from the external counts.

## 1. The exact hypotheses

* Take [a density](NTL157/TuneMass.lean) $`g`$ on the $`160^2`$ half-open pixels of the unit square. Require $`0\le g_i\le9`$ and $`\sum_i g_i\ge 25600\mu`$ for $`\mu=4039731200025609/2560000000000000`$. Before deleting any boundaries, require [the span inequalities](NTL157/TuneChords.lean) in the 24 primitive directions of height at most four, up to sign. For $`z+s d`$, take the span of the parameter $`s`$ in each pixel. The sum of the spans weighted by $`g`$ must be at most $`2-10^{-4}`$. Upper bounds on the spans suffice.
* A [plan](NTL157/AnglePlan.lean) has finitely many pieces. Intersect the open square with lists of affine half-planes, independently strict or weak. These pieces are pairwise disjoint there. On a piece $`i`$ fix the pixel $`k_i`$, role $`r_i`$ and two real affine functions giving phase and clock value. The global role and keys agree with those data on each piece. Write $`g_i`$ below for $`g_{k_i}`$. Every positive-density point in the open square missing from the pieces must lie on one of finitely many proper affine lines. The support used in the proof is the union of the pieces inside the open square. Empty pieces are harmless.
* At **each supported real pivot** $`z`$, order points by phase, clock value, first coordinate and second coordinate, in that order. The [predecessor zone](NTL157/AnglePlanCut.lean) $`C_i(z)`$ consists of points satisfying the piece faces and strictly preceding $`z`$ by this comparison, clipped to the **closed** square. The keys on the piece are extended by their affine formulas. One may include the four strict outer faces in the piece data. Thus there is no need to price positive density on a deleted outer edge.
* Use four charts with $`e_c(t)=(\pm1,t),(\pm t,1)`$, $`0 < t<1`$. Reversing a vector and replacing $`s`$ by $`-s`$ preserves the span in signed radius. [AngleLength](NTL157/AngleLength.lean) takes
```math
\ell_i(z,c,t)=\sup\big(\{0\}\cup\{b-a:z+a e_c(t),z+b e_c(t)\in C_i(z)\}\big).
```
The dominant coordinate bounds this set above by one. The definition gives zero for a singleton or empty section and requires no endpoint convention. To show $`\ell_i\le V`$ it suffices that $`V\ge0`$ and $`b-a\le V`$ for every pair above.
* Define $`J_j(t)=\sum_{i:r_i=j}g_i\ell_i(z,c,t)`$ in each chart. With pivot role $`v`$, use [the fixed coefficients](NTL157/Envelope.lean)
```math
\alpha_v=1-\frac{\mathrm{modulus}(v)+\mathrm{width}(v)}{10^{12}},\quad
\beta_{vij}=1-\frac{\mathrm{discount}(v,i,j)}{6\cdot10^{12}},\quad
A_{vij}=\beta_{vij}+10^{-8}.
```
The integer discount, groups and all 21 widths are in [Table](NTL157/Table.lean). For each chart cover $`[0,1]`$ by a finite binary partition. On each **open** bin, bound $`H_c(t)=\sum_{i,j} A_{vij}J_i(t)J_j(t)`$ by a quadratic. Sum its exact polynomial integrals, allowing upward rounding. Across the four charts require total cost at most $`2Q_0\alpha_v`$, where $`Q_0=(314159265358979/10^{14})^2/6`$. This is [Budget](NTL157/AnglePolygon.lean) using [Bins](NTL157/AngleBins.lean). Exceptional interior slopes must be made cut points or covered by valid bounds. [MirrorCost](NTL157/MirrorCost.lean) handles any finite set of exceptions by splitting the bins. There is no uniform upper bound required on the number of bins per pivot.

## 2. From a single plan to every grid

For a board index $`x`$ take $`z_x=(x+(1/2,1/2))/n`$. For an affine form $`aX+bY+c`$ in normalized coordinates the index coefficients are
```math
(a/n,b/n,c+(a+b)/(2n)).
```
Substituting the real index $`nz-(1/2,1/2)`$ gives back the original form for *every real point*. All strictness choices are preserved. Both coordinate comparisons survive because the scale is positive. [Plan.poly_eq](NTL157/AnglePlanCut.lean) therefore identifies the entire real predecessor polygon, including clock ties. [Plan.fits and Plan.cover](NTL157/AnglePlanFit.lean) prove the pixel and support claims. The wall $`aX+bY=c`$ becomes $`ax_1+bx_2=nc-(a+b)/2`$, which is proper whenever the original wall is.

To see [convexity](NTL157/AnglePolyCut.lean), first consider one key. A strict cut joined to a convex selection of its equality face is convex. An interior combination having any positive coefficient on the strict side is strict, and otherwise both points lie in the selected face. Induct on the remaining keys and intersect with the piece faces and the square. [Agreement at grid centres](NTL157/AnglePoly.lean) is an equivalence. The more general [pivot theorem](NTL157/AngleTarget.lean) only needs convex supersets of the actual predecessors in each piece with suitable span bounds.

[Plan.chords_eq](NTL157/AngleStatic.lean) identifies the normalized role chords with those for the lifted grid pieces. [Grouping by role](NTL157/AngleRoles.lean) expands $`H_c`$ into a sum over ordered pairs of pieces without assuming that roles are unique. The remaining issue is to charge primitive lines at a supported pivot using these chord enclosures.

## 3. Angular comparison proved in Lean

The earlier [paper argument](REFINEMENT.md) refines at real endpoints of interval indicators. The following version refines only at board slopes and given bin boundaries. We give the details because the angular certificate does not control the values at the cuts.

**One interval.** Let $`L=\log n`$, $`Q_1=164493406/10^8`$, $`K=10^9`$. In one chart define
```math
P_\beta(f)=\sum_{\substack{1\le h\le n,\ h\le n^\beta\\0 < j < h,\ (j,h)=1}}\frac{f(j/h)}{h^2}.
```
For $`0\le a\le b\le1`$, $`\beta\ge0`$,
```math
Q_1 P_\beta({\bf1}_{[a,b]})\le\beta L(b-a)+84.
```
By [Slack](NTL157/Slack.lean), $`Q_1\le\sum_{k=1}^K k^{-2}`$. Map $`(h,j,k)`$ to $`(kh,kj)`$. This [injection](NTL157/AnglePrimeDilate.lean) recovers $`k`$ by the gcd. At denominator $`m`$ there are at most $`m(b-a)+1`$ numerators in the interval. With $`D=K\lfloor n^\beta\rfloor`$, [summation](NTL157/AnglePrimeSum.lean) gives at most $`(b-a)(1+\log D)+2`$. Use $`\log K\le81`$ and $`b-a\le1`$ for [the displayed bound](NTL157/AnglePrime.lean). It includes the singleton case.

**Common samples.** Put all primitive slopes with $`h\le n`$ into one finite set $`D_n`$. For each chart, refine the polynomial partition at $`D_n`$. On an interval $`[l,r]`$ use weights $`4(r-l)/7,3(r-l)/7`$ at $`(3l+r)/4,(l+5r)/6`$. Both nodes are internal. The first three normalized moments are $`1,1/2,1/3`$. The resulting positive linear evaluation $`\mathcal A`$ obeys $`\mathcal A(H_c)\le C_c`$ for the certified chart cost $`C_c`$. The inductive [refinement proof](NTL157/AngleQuad.lean) keeps the additional guarantee $`\mathcal A({\bf1}_{[a,b]})\ge b-a`$ for $`a,b\in D_n`$, $`a\le b`$.

For an interval predicate $`I`$ on $`(0,1)`$, take $`a,b`$ to be the least and greatest elements of $`I\cap D_n`$, if nonempty. [The closed hull](NTL157/AngleAtoms.lean) is inside $`I`$ and agrees with it on $`D_n`$. Otherwise the primitive sum is zero. In either case [Samples.compare](NTL157/AnglePulse.lean) gives
```math
Q_1 P_\beta({\bf1}_I)\le\beta L\mathcal A({\bf1}_I)+84.
```
This uses no measure on the set of exceptional slopes. The same evaluation works for every exponent and every pair of pieces in the chart.

**Adjacent radial samples.** Fix a piece $`i`$. For integers $`-n\le r < n`$ count an edge when the two points at signed radii $`r/n,(r+1)/n`$ lie in $`C_i(z)`$. Let $`F_i(t)`$ be the number of edges divided by $`n`$. At fixed $`r`$ this event is an interval in $`t`$ by convexity and affine dependence. At fixed $`t`$ all intermediate radial indices between two hits are hits. [The radial count](NTL157/AngleRun.lean) gives $`0\le F_i\le2`$ and [the span comparison](NTL157/AngleSheet.lean) gives $`F_i\le\ell_i`$. The convention here allows the right endpoint $`n`$ of the last edge. Each product $`F_i F_j`$ is $`1/n^2`$ times the sum of at most $`4n^2`$ interval indicators, since intersections remain intervals. Thus [Samples.pairs](NTL157/AngleProducts.lean) gives
```math
Q_1P_\beta(F_i F_j)\le\beta L\mathcal A(\ell_i\ell_j)+336.
```

**Grid counts and errors.** In a chart with primitive direction of height $`h`$ and slope $`t`$, the signed radial index of an earlier site is $`h`$ times its signed step and lies strictly between $`-n`$ and $`n`$. This [identification](NTL157/AngleReal.lean) is exact at the centre. For $`m_i`$ such sites on the line in piece $`i`$, the extreme indices enclose at least $`h(m_i-1)`$ edges when $`m_i>0`$. Hence [the count](NTL157/AngleReach.lean) is $`m_i/n\le F_i(t)/h+1/n`$. The product error at each slope is at most $`4/(nh)+1/n^2`$. At most $`h`$ slopes occur per height per chart, so the [total rounding cost](NTL157/AngleChartsRound.lean) is at most five for each ordered piece pair. Since $`Q_1\ge1`$ and $`g_i g_j\le81`$, a chart costs at most $`81(336+5)u^2`$ in additive errors for $`u`$ pieces.

Group the ordered predecessor pairs [by their pieces](NTL157/AngleGroups.lean) and bound by including even equal points. The four open charts cover all directions outside height one. For that shell [the proof](NTL157/AngleBill.lean) uses the coarse bounds eight for the count of directions and three for each $`m_i/n`$. With $`\gamma=1/(2\cdot10^9)`$ the coefficients satisfy
```math
(1+10^{-8})\beta_{vij}\le A_{vij},\qquad
\frac{2Q_0\alpha_v}{1+10^{-8}}\le 2Q_1(\alpha_v-\gamma).
```
This [conversion](NTL157/AnglePrice.lean) is made after choosing the common evaluation. Dividing by two for unordered pairs, [risk_estimate](NTL157/AngleFinish.lean) gives
```math
R_z\le(\alpha_v-\gamma)L+\tfrac12(8\cdot81\cdot9+4\cdot81\cdot341)u^2
\le(\alpha_v-\gamma)L+60000u^2.
```
Consequently $`L\ge480000u^2/\gamma`$ pays for the additive error with $`\gamma L/8`$. [AngleTarget](NTL157/AngleTarget.lean) proves the eventual bound and applies [the previous grid theorem](NTL157/TuneTransfer.lean). See [TUNING.md](TUNING.md) for the geometric sampling, prime choices, filter and sweep. The logarithmic threshold here concerns just the angular comparison.

## 4. What a verifier may supply

[AngleCover](NTL157/AngleCover.lean) provides an alternative endpoint, `target_of_tiles`. Cover every supported pivot by a triangle with the correct role $`v`$ and barycentric coordinates $`b_i\ge0`$, $`\sum_{i=1}^3 b_i=1`$. The triangles may overlap. A tile must enclose every supported pivot of that role in its closed triangle, including subdivision edges. If a local bound is valid only for pivots of a particular source piece, establish that containment or restrict the tiling accordingly. For each such pivot and weight vector prove the four bin trees with total cost at most
```math
\sum_{i,j} b_i b_j Q_{ij}.
```
The same weights must be used across the bins. With $`B=2Q_0\alpha_v`$, six inequalities $`Q_{ij}+Q_{ji}\le2B`$ for $`i\le j`$ suffice. Indeed swapping indices and averaging the two sums gives the bound $`B(\sum b_i)^2`$. This [Bernstein calculation](NTL157/AngleTriangle.lean) also expands finite sums of products of affine interpolants in the pivot. A bound on the six coefficients presupposes a valid enclosure over the triangle. Testing a function only at its vertices does not establish that enclosure.

Three possible bin rules share the same target.

1. **Direct.** With nonnegative role chords bounded by affine functions of slope, multiply the upper bounds entrywise against $`A_{vij}\ge0`$. The [exact cost](NTL157/AngleDirect.lean) for two affine functions with endpoint values $`(u_0,u_1)`$ and $`(v_0,v_1)`$ is
```math
\frac{r-l}{6}(2u_0v_0+u_0v_1+u_1v_0+2u_1v_1).
```
2. **Shared.** [Prices.bin](NTL157/AngleDual.lean) assumes the integer tests of [the price theorem](NTL157/Envelope.lean). Let $`E`$ contain the active roles. Write $`B_{ij}=F A_{vij}`$ for the integer matrix, $`F=6\cdot10^{12}`$. For nonnegative integer vectors $`h,p`$ and positive integers $`L,R`$, require $`h=0`$ off $`E`$, $`L^2\le Fh^\top B h`$ and $`R(Bh)_i\le Lp_i`$ for **every** $`i\in E`$, even if $`h_i=0`$. With $`0\le p_*\le p_i`$ on $`E`$, a total bound $`U`$ and individual bounds $`V_i`$ give the nonnegative upper price
```math
\frac{p_*U+\sum_{i\in E}(p_i-p_*)V_i}{R}.
```
If it is bounded by an affine function with endpoint values $`x,y`$, the charged cost is $`(r-l)(x^2+xy+y^2)/3`$. For endpoint values that are barycentric averages, [square_blend](NTL157/AngleBlend.lean) bounds this by the weighted average of the three vertex costs. The quadratic remainder is nonnegative since $`2(X^2+XY+Y^2)=X^2+Y^2+(X+Y)^2`$. A linear cost $`\sum_i b_i q_i`$ is represented by $`Q_{ij}=q_i`$. Common-clock containment and the total and individual bounds are essential hypotheses.
3. **Near an axis.** Since $`A_{vij}\le1`$, [a total bound](NTL157/AngleBand.lean) $`V`$ on the sum of the chords suffices for a cost $`(r-l)V^2`$ over the band. There is also an affine version. The axes and diagonals themselves were already charged in the discrete proof.

These are Lean theorems for constructing the bin and cost proofs. The final implication takes those proofs as inputs. It does not run a parser, assume the correctness of an external program or generate the enclosures automatically.

## 5. An explicit plan for the corrected arrays

[KnotActual](NTL157/KnotActual.lean) implements the following plan. The external scripts also enumerate its nonempty pieces. Use cell coordinates $`X=160x,Y=160y`$. The [input check](check_data.py) pins the archive by SHA-256. All comparisons below use integer ticks at scale $`10^{12}`$. Keep only positive cells. In each take the two **open** triangles with diagonal from $`(i,j)`$ to $`(i+1,j+1)`$. Affinely interpolate each of $`T,U,S`$ at the three vertices. The vertex determinant has absolute value one, so all affine coefficients in cell coordinates are integral in ticks. Split by the levels $`0.978,1.052,1.120`$ of $`T`$, keeping strict inequalities. The [plan check](check_plan.py) verifies that none of the three fields is constant on any triangle, including the zero-density cells.

In the first band take phase zero with clock $`U`$. The role counts thresholds at most $`|X-Y|`$ in the list
```math
12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76.
```
The values of $`X-Y`$ in either open triangle form an interval between consecutive integers, so **no extra cut is required**. In the other three bands take phase one with clock $`S`$ and roles $`18,19,20`$ respectively. Use the two coordinates for ties. Values outside the pieces can be arbitrary.

For a nonconstant affine $`T`$ its image on the open triangle is the open interval between its vertex extrema. A level strictly between them makes a proper cut. A level equal to an extremum causes no internal cut. Within each resulting open slice take the original cell and its density. The triangles are disjoint and slicing introduces no overlaps. A missing positive interior point lies on an interior vertical or horizontal grid line, a line $`X-Y=k`$ with $`|k|\le159`$, or one of the actual threshold cuts. These are all proper. In particular the support claim follows from the strict inequalities, not just from equality of areas. To use normalized coordinates multiply the two linear coefficients by 160. Lean retains integer clock units, so the clock and its cut values carry the same positive scale factor. Dividing both by $`10^{12}`$ gives the paper convention.

| Check on the pinned arrays | Result |
|---|---:|
| Source triangles, including zero cells | 51,200 |
| Positive source triangles | 47,898 |
| Cuts at the three thresholds, counted per triangle | 470, 550, 554 |
| Positive triangles giving one / two slices | 46,324 / 1,574 |
| Nonempty pieces | 49,472 |
| Distinct lines in the chosen cover after identifying proportional equations | 2,209 |

The 637 initial lines comprise 318 interior grid lines and 319 diagonals. The script adds each threshold line after gcd and sign normalization. It checks the clipped polygon areas by exact arithmetic **within each source triangle** as an additional consistency test. These counts are for the mathematical plan, independent of any subdivision used to bound its angular risk.

Lean uses 204,800 indexed pieces, allowing empty slices, and 230,400 indexed proper lines, allowing duplicates and inactive cuts. The proof of coverage uses neither minimality nor the external counts. For general tables it assigns an identically constant threshold triangle to the higher band when equality holds.

The same script compares direct barycentric interpolation at board centres with the lifted affine formulas on four sample boards. For $`n=161`$ and $`257`$ it keeps 23,818 and 61,038 centres respectively. For $`n=32`$ and $`160`$ every centre lands on a triangle diagonal, so this choice of strict faces deletes the entire sample. At these sizes $`160/n`$ is an odd integer, making $`X-Y`$ integral and both fractional parts equal to $`1/2`$. This illustrates why a finite plan on a 160 by 160 table is **not** a construction for a 160 by 160 board. The proof controls the number of omissions by $`wn`$, which is negligible compared with $`n^2`$ for fixed $`w`$ as $`n`$ tends to infinity.

Each active clock has nonzero gradient on its triangle. At a fixed pivot its tie set in any piece is contained in one line. Unless the sampled chord lies on that line, ties can affect at most one position in the section. For a strict sublevel cut in an open piece, a transverse equality point in the piece is approached from the strict side along that chord. Keeping or deleting the point does not change the span. The finitely many coincident directions can be made bin boundaries, or the clock comparison can be relaxed to a weak inequality to get an upper bound. The grid proof always includes its actual lexicographic ties.

Run these commands in the project directory for the static inputs and small examples.

```text
python -E -B -S check_data.py
python -E -B -S check_pixels.py
python -E -B -S check_plan.py
python -E -B -S check_knot.py
python -E -B -S check_refine.py
python -E -B -S check_angle.py
```

The [pixel check](check_pixels.py) verifies the mass, range and 24 continuum load bounds as detailed in [TUNING.md](TUNING.md). The [small-board check](check_angle.py) uses synthetic exact rational examples with repeated roles, flat clock ties, multiple phases and deleted boundaries. It compares grouped chart counts with direct determinant enumeration and checks a small harmonic analogue. The [refinement examples](check_refine.py) cover endpoint and quadrature identities.

**Remaining trust boundary.** The [literal-input theorem](NTL157/KnotActual.lean) leaves the angular enclosure for every supported pivot. [KnotBins](NTL157/KnotBins.lean) supplies a common-total comparison for both phases. On the tile route this includes the pivot cover, the validity of the chord bounds throughout every bin and triangle, the relation to the rounded costs and the six tests per triangle. [MIRROR.md](MIRROR.md) supplies a half-square theorem, proves the coverage rules for midpoint subdivisions, and checks the saved tree structure externally. The scripts here neither replay the large angular calculation nor prove that the original external verifier implements this interface. The checkpoint establishes the implication to the fixed integer target, without claiming an unconditional Lean proof.
