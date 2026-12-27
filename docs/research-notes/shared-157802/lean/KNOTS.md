# A fixed table and clock for the 1.57802 reduction

**Local Lean checkpoint, 27 December 2026. Partial formalization.** The two parameters of the remaining test are now closed terms in Lean. In the namespace `NTL157.Knot`, [KnotActual](NTL157/KnotActual.lean) proves

~~~lean
theorem target_of_prices (h : fixed.priced actual) : Target157802
~~~

Here `actual` is the literal density and `fixed` is its plan. The conclusion asks for $`157802n\le100000|S|`$ on every sufficiently large $`n`$ by $`n`$ grid, with no three distinct points of $`S`$ collinear. **The remaining hypothesis is a family of angular inequalities at all supported real pivots.** Section 4 spells out the quantifiers. This is a substantial geometric verification problem.

| Ingredient | Status |
|---|---|
| Range and exact mass of the 25,600 density entries | Proved in [KnotTarget](NTL157/KnotTarget.lean) using [KnotData](NTL157/KnotData.lean) |
| Line test at every real offset, including the coordinate axes | Proved by interpolation, packing and kernel evaluation |
| Interpolated clock, role partition and coverage of omissions by finitely many proper lines | Constructed and proved in [KnotPieces](NTL157/KnotPieces.lean) and [KnotWalls](NTL157/KnotWalls.lean) |
| A common upper bound on the sum of predecessor chords | Proved for both phases in [KnotBins](NTL157/KnotBins.lean) |
| Passage from the angular hypothesis to the grid conclusion | Proved. See [ANGLES.md](ANGLES.md) and [TUNING.md](TUNING.md) |
| Identification with the corrected NPZ file | Checked externally, independently of the proofs about the literals |
| Angular bounds on every pivot region and slope bin | Open in Lean. The large computational verification remains external |

## 1. Reducing all line offsets to integer tests

Put $`N=160`$, $`D=10^{12}`$ and $`g_{ij}=G_{ij}/D`$. Each column of [G](NTL157/KnotData.lean) is a natural number with base $`9D+1`$, with $`j=0`$ least significant. Thus $`0\le g_{ij}\le9`$ follows from the remainder operation. The literal sum and mass are
```math
 \sum_{ij}G_{ij}=40397312000256090,\qquad
 \frac{\sum G_{ij}}{N^2D}=\frac{4039731200025609}{2560000000000000}.
```
The proof uses the small strict margin over $`1.57802`$. It gives no endpoint result at the exact table mass.

Take lines in parameter form $`p+s d`$. We bound the sum of pixel spans in $`s`$ weighted by $`g`$, before any erasure. On each axis-parallel line the half-open convention chooses at most one strip of pixels. Each pixel contributes at most $`1/N`$ times its density. So it suffices to bound the integer row and column sums by $`L=ND(2-10^{-4})=319984000000000`$. See [KnotAxes](NTL157/KnotAxes.lean).

Orient a non-axis direction so that $`d=(\pm b,k)`$, $`1\le b,k\le4`$, $`\gcd(b,k)=1`$. In cell coordinates $`X=Nx,Y=Ny`$, use $`X'=N-X`$ for the plus sign and $`X'=X`$ for the minus sign. The projection $`z=bY+kX'`$ is invariant. For cell $`(i,j)`$ its minimum over the closure is $`f=bj+ki'`$ with $`i'=159-i`$ or $`i'=i`$, respectively. In that cell $`h=b(Y-j)`$ lies in $`[0,b]\cap[z-f-k,z-f]`$. It grows at speed $`Nbk`$ along the line. Thus the span in $`s`$ is bounded by
```math
 \frac{\omega(z-f)}{Nbk},\qquad
 \omega(r)=\max(0,\min(b,r)-\max(0,r-k)).
```
Every breakpoint is integral. Even when the line goes through a vertex the closed overlap is an upper bound. [KnotProject](NTL157/KnotProject.lean), [KnotInterp](NTL157/KnotInterp.lean) and [KnotLoad](NTL157/KnotLoad.lean) show that the weighted sum interpolates linearly between consecutive integers and vanishes outside $`[0,N(b+k)]`$. The last endpoint is zero. It suffices to prove
```math
 a_q=\sum_{ij}G_{ij}\omega(q-f_{ij})\ \le\ Lbk,\qquad 0\le q < N(b+k).
```
These are 16,000 integer tests in 22 directions. The 16,022 in [check_pixels.py](check_pixels.py) include the final zero for every direction. [KnotWhole](NTL157/KnotWhole.lean) assembles the two axes and these directions. The previous grid proof uses the pointwise bound of nine for higher directions.

## 2. Evaluating thousands of inequalities inside the kernel

Let $`B=2^{64}`$, $`H=2^{63}`$ and $`[m]_B=(B^m-1)/(B-1)`$. At integer $`q`$, the overlap counts pairs $`0\le u < b,0\le v < k`$ with $`u+v+1=q-f`$. Count the unit subintervals $`[u,u+1]`$ in the overlap and take $`v=q-f-u-1`$. Since $`f+b+k\le N(b+k)`$, all contributions occur within the tested slots. Hence
```math
 \sum_{q < n} a_q B^q
 =\left(\sum_{ij}G_{ij}B^{f_{ij}}\right) B[b]_B[k]_B,\qquad n=N(b+k).
```
This is [KnotWeights](NTL157/KnotWeights.lean) and [KnotDiagonal](NTL157/KnotDiagonal.lean). [KnotStrips](NTL157/KnotStrips.lean) uses exponents $`i`$, $`j`$ and $`0`$ for the strips and mass.

For a slot limit $`M < H`$, add $`(H-1-M)[n]_B`$ and take the bitwise AND with $`H[n]_B`$. Every coefficient is at most $`N^2\cdot4\cdot9D < H`$. Even after addition every digit is below $`2H=B`$. No inter-slot carry is possible. The high bit of digit $`q`$ is set precisely when $`a_q>M`$. A zero result implies every inequality. [KnotGuard](NTL157/KnotGuard.lean) proves this implication, including the link from bits to [base digits](NTL157/KnotDigits.lean).

[KnotCompute](NTL157/KnotCompute.lean) uses natural-number recursion for the evaluator. [KnotVerify](NTL157/KnotVerify.lean) relates it to the mathematical sums. The kernel checks the resulting finite proposition in [KnotData](NTL157/KnotData.lean) by `decide +kernel`. This replaces a separate proof script for each offset and makes the continuous line hypothesis unconditional for the literal table.

## 3. Constructing the plan without enumerating the subdivision

The three [vertex arrays](NTL157/KnotFields.lean) $`T,U,S`$ use 161 columns each. A digit in base $`2^{49}`$ encodes a signed tick plus $`2^{48}`$. The fields stay in ticks throughout. At $`(u,v)=(X-i,Y-j)`$ inside a pixel, [KnotClock](NTL157/KnotClock.lean) interpolates a vertex field $`F`$ by
```math
\begin{aligned}
 (1-v)F_{00}+(v-u)F_{01}+uF_{11} &\quad (u < v),
 \\ (1-u)F_{00}+(u-v)F_{10}+vF_{11} &\quad (v < u).
\end{aligned}
```
These are convex combinations on the respective triangles. Use the strict pixel interiors and omit the diagonal. The three [cuts](NTL157/KnotBands.lean) of $`T`$ are $`D`$ times $`0.978,1.052,1.120`$. A nonconstant equality is omitted. If an entire triangle lies at a threshold, it belongs to the higher band. This rule avoids charging a two-dimensional set to a line.

In the first band the phase is zero and the value is $`U`$. Count the entries of
```math
 (12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76)
```
that are at most $`|X-Y|`$ to get role $`0`$ through $`17`$. On an open triangle $`X-Y`$ is strictly between consecutive integers. For an integer threshold, comparing against the smaller absolute endpoint gives the same answer. [KnotRole](NTL157/KnotRole.lean) proves this for either sign. The other bands use phase one and value $`S`$, with roles $`18,19,20`$ in increasing band order. Break ties by $`x`$, then $`y`$.

Use every index in the product of pixels, two triangles and four bands. A zero-density pixel gets a contradictory face. [KnotFaces](NTL157/KnotFaces.lean) and [KnotPieces](NTL157/KnotPieces.lean) prove disjointness and the correct pixel assignment. The [plan](NTL157/KnotPlan.lean) uses the unique index on its support. Its values off the support are immaterial. A missed point of a positive pixel must lie on its lower horizontal or vertical edge, its diagonal or one of its two triangles' three proper threshold lines. A constant field needs no threshold line, so an unused slot may contain $`x=0`$.

Thus the proof allows $`160^2\cdot2\cdot4=204800`$ piece indices and $`160^2(3+2\cdot3)=230400`$ wall indices. Repeated lines and empty slices only affect fixed constants in the asymptotic estimates. The much smaller external counts of 49,472 nonempty pieces and 2,209 distinct lines in [ANGLES.md](ANGLES.md) are unnecessary for this argument.

## 4. One envelope for the sum over roles

Fix an interior pivot $`z`$ in a piece and one chart with direction $`e_c(t)`$. A span is measured in signed radius $`s`$ along $`z+s e_c(t)`$, in unit-square coordinates. A calculation in cell units must divide the resulting lengths by $`160`$. In a triangle let $`C_j`$ be the set of predecessors in band $`j`$, with all tie breakers retained. The [role sum](NTL157/KnotZone.lean) counts each such section once, weighted by the pixel density.

Write $`\tau=978000000000`$. The [corner test](NTL157/KnotCornerTest.lean) checks all 25,600 pixels in the kernel. Either the four values of $`T`$ agree with those of $`S`$ at corresponding corners, or both fields are at least $`\tau`$ at all four corners. By the interpolation formulas either the fields agree throughout the triangle or both are everywhere at least $`\tau`$. Consequently
```math
 T(w)<\tau \quad\Longleftrightarrow\quad S(w)<\tau.
```
[KnotAlign](NTL157/KnotAlign.lean) and [KnotAligned](NTL157/KnotAligned.lean) prove this equivalence, including the equality case at the cut.

For a pivot in a role below 18, all predecessors have phase zero, hence lie in the triangle's region $`T(w)<\tau,\ U(w)\le U(z)`$. For a pivot in any other role one has $`S(z)\ge\tau`$. All phase-zero predecessors have $`S(w)<\tau`$, and phase-one predecessors have $`S(w)\le S(z)`$. Thus one inequality $`S(w)\le S(z)`$ covers all four bands for a late pivot. See [KnotBandOrder](NTL157/KnotBandOrder.lean), [KnotPredecessors](NTL157/KnotPredecessors.lean) and [KnotLate](NTL157/KnotLate.lean).

Containment alone would allow charging the outer span four times. Instead, the four sets $`C_j`$ are convex and disjoint. Their radial intervals are disjoint even if their closures touch. For each positive length witness choose two actual points in its interval. Order the resulting segments by right endpoint. Disjointness and convexity force the next segment to start no earlier than the preceding endpoint. Their total length is bounded by the distance between the extreme endpoints, hence by the outer span. Taking finite sums of suprema gives the same inequality for the spans, with empty or singleton sets contributing zero. The proof in [KnotDisjointAux](NTL157/KnotDisjointAux.lean) and [KnotDisjoint](NTL157/KnotDisjoint.lean) works with actual witnesses, so no closedness of the sections is needed.

[KnotTotal](NTL157/KnotTotal.lean) reindexes the sum by triangle, multiplies by nonnegative densities and adds. If $`J_i`$ is the true weighted chord of role $`i`$ and $`W`$ is the sum of one weighted outer span per triangle, we obtain
```math
 \sum_{i=0}^{20} J_i(z,c,t)\le W(z,c,t).
```
The outer region retains weak clock ties. In particular transposing coordinates can reverse the order of tied points on a line of negative slope. A symmetry argument must justify its action on the chosen bounds or handle exceptional directions separately. The comparison above never assumes symmetry of the exact tie order.

### The remaining angular test

For every supported real $`z`$ of role $`v`$, supply, in each of four charts, a finite partition of $`[0,1]`$ with a quadratic upper bound on
```math
 H_c(t)=\sum_{i,j} A_{vij} J_i(z,c,t)J_j(z,c,t)
```
throughout each **open** bin. Use the coefficients and charts in [ANGLES.md, Section 1](ANGLES.md). The sum of upper costs over the four charts must be at most $`2Q_0\alpha_v`$. Each cost dominates the integral of its bounding quadratic. Bin partitions may depend on the pivot. Exceptional interior slopes must be included in the bound or made endpoints.

[KnotBins](NTL157/KnotBins.lean) supplies two ways to use $`W`$. An affine upper bound $`a+bt`$ on $`W`$ gives a square bound on $`H_c`$ since all coefficients are at most one. For the sharper [shared price rule](NTL157/AngleDual.lean), supply a valid price vector, zero chords off the active set, individual chord bounds $`V_i`$, an upper bound $`U_*`$ on $`W`$, and an affine upper bound $`a+bt`$ on the resulting scalar quote. This also gives a square bound. In either case the cost on $`(l,r)`$ is bounded by
```math
 (r-l)(L^2+LR+R^2)/3,\qquad L=a+bl,\ R=a+br.
```
Here $`L`$ denotes a local endpoint value. The rules prove implications from the bounds supplied. They do not produce them from the clock tables.

For a triangular cover use `target_of_triangles` in [KnotActual](NTL157/KnotActual.lean). For an arbitrary tile collection one must prove coverage with the right pivot role, bin bounds throughout each triangle with costs dominated by its quadratic form, and the six symmetrized coefficient inequalities. [MirrorTree](NTL157/MirrorTree.lean) supplies the coverage argument for midpoint subdivisions with the required leaf bounds. See [AngleCover](NTL157/AngleCover.lean). Neither a sample of pivots nor a test of angular means proves this input.

### A half-square reduction for the exact order

**Now formalized.** See [MIRROR.md](MIRROR.md) for the Lean proof and subdivision tests. For these literal arrays it suffices to prove the angular test for supported pivots $`x>y`$. The reduction uses two properties proved in [MirrorData](NTL157/MirrorData.lean) and independently checked by [check_knot.py](check_knot.py). All four arrays are invariant under transposition and every clock on either open triangle has nonzero gradient. [Mirror.target_of_half](NTL157/MirrorFixed.lean) discharges the other half of the square.

First, finite exceptions within a slope bin cost nothing in [Bins](NTL157/AngleBins.lean). If a quadratic bounds the integrand except at finitely many interior points, split the bin at those points. Use the same quadratic on the resulting open intervals. The differences of its primitive telescope exactly. Use the original upward rounding once at the parent. Iteration over the finite tree transfers any such bound to a function equal off a finite set. This does not justify an arbitrary almost-everywhere comparison.

Let $`R(x,y)=(y,x)`$. It swaps the two triangles in transposed cells. The interpolation formulas show that all three fields are preserved, and so are positive density, threshold bands, roles and the phase and value of each point. It permutes the four direction charts up to reversal of the signed radius. The diagonal itself is omitted by the strict triangle faces.

Fix a supported pivot $`z`$. Consider a source piece with the same phase as $`z`$. The difference of its clock and the pivot value is affine with nonzero gradient. Its zero locus is a line. If the chord is not contained in that line, then it either avoids it or meets it transversely in one point. In the latter case, if this point is inside the piece, the open piece contains a relative neighborhood along the chord. Thus the point is a limit of points in the piece with strictly earlier clock value. Adding or removing it leaves the span unchanged. For other phases the coordinate order is irrelevant. All pieces here are open because $`T`$ is nonconstant on every source triangle.

For each piece and chart, at most one slope through $`z`$ can give a chord contained in the tie line. There are finitely many pieces. Away from this finite set, the true role spans at $`z`$ and $`Rz`$ agree after the chart permutation. Indeed the strict clock comparison is preserved, and the preceding argument removes the coordinate tie decision from every span. Reversing the signed radius preserves lengths by exchanging endpoints. The role energies therefore agree off finitely many slopes. Apply the bin splitting argument in each chart, then add the same four costs in permuted order. This proves the reduction without requiring a common exceptional set for all pivots.

For a tile argument the same proof transfers a pointwise budget to the reflected pivot. Transferring a specific implementation's rounded data and proving its enclosures are separate tasks.

## 5. Reproduction and scope

Use the pinned Lean and Mathlib versions in [README.md](README.md). From the extracted project root, with the built dependencies available, run

~~~text
python -E -B -S check.py --jobs 5
python -E -B -S check_data.py
python -E -B -S check_knot.py
python -E -B -S check_pixels.py
python -E -B -S check_plan.py
~~~

The first command is a clean Lean audit. The others use the Python standard library and can run independently of Lean. The input is the corrected [candidate.npz](paper/candidate.npz) with SHA-256 `eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049`.

[check_data.py](check_data.py) verifies the 21 widths and mass. [check_knot.py](check_knot.py) reads literal hexadecimal columns, decodes all 103,363 entries of $`G,T,U,S`$, checks the absence of unused high digits, and compares every value with the pinned arrays. In the corner test 5,173 cells qualify by equality and all 20,427 others have both fields high. The script also checks all four transposition identities and nonconstancy on all 51,200 triangles. It compares each packed projection against direct unit-interval counts from [check_pixels.py](check_pixels.py). It also lowers each limit to one below the observed maximum and checks that precisely the peak positions are flagged. [check_plan.py](check_plan.py) enumerates the nonempty pieces independently.

The kernel relies on the literals and their proofs. Matching those literals to the original file is an external provenance check. None of these commands certifies the full angular computation. The companion [paper](paper/PROOF.md) is preserved unchanged and describes an earlier stage of the reductions.
