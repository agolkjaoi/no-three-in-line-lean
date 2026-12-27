# Counting adjacent samples instead of comparing slope meshes

**Local proof note, 27 December 2026.** This gives a shorter paper proof of the passage from an angular enclosure to [Picture.Angular](NTL157/TunePicture.lean). [ANGLES.md](ANGLES.md) gives the formalized variant. It refines at the finite set of primitive board slopes and takes the hull of the occupied ones. It uses [the two-node identities and reciprocal-square lower bound](NTL157/Slack.lean). The error constants and radial indices in this earlier paper proof differ slightly from those in Lean. It does not verify the enclosure itself.

The key is to sample **adjacent pairs of radial points**. The intervals between those points lie inside the chord, so the sampled length costs no error when compared with the certificate. In the other variable, slope, the same pair is an interval indicator. Refining the angular partition at its endpoints makes the quadrature exact on the sampled functions and on the certificate polynomials simultaneously.

## Statement

Fix a board of side $`n\ge1`$ and a supported pivot centre $`z`$. Write $`L=\log n`$, $`\gamma=1/(2\cdot10^9)`$, $`K=10^9`$ and $`Q=164493406/10^8`$. Use the four charts $`e(t)=(1,t),(1,-t),(t,1),(t,-1)`$ for $`0 < t<1`$. Suppose that the predecessors are covered by $`u`$ convex sets $`C_i`$ in the unit square, possibly depending on $`z`$. Each has a role $`r_i`$ and density $`0\le a_i\le9`$. Every predecessor centre must belong to a set of its own role and density, including all ties kept by the discrete order. Its board mass is that density divided by $`n`$.

For a polygonal sweep take each piece intersected with the strict lexicographic sublevel at $`z`$. This sublevel is convex. For two tuples strictly preceding the deadline, a strict convex combination is smaller at the earliest of their first differing coordinates with the deadline. This works also on a flat clock piece. Extend the affine keys to real coordinates and clip to the board, mapping index coordinates $`x`$ to $`(x+(1/2,1/2))/n`$. Agreement of keys at discrete sites alone does not identify the continuous chords.

Write $`\ell_i(t)`$ for the span in signed radius $`s`$ of $`z+s e(t)\in C_i`$, zero for empty or singleton sections. Set $`\beta_{ij}=1-\lambda_{r_z;r_i r_j}\in[0,1]`$. In each chart assume that, apart from finitely many slopes, the function
```math
 H(t)=\sum_{i,j}\beta_{ij}a_i a_j\ell_i(t)\ell_j(t)
```
is at most a piecewise quadratic on a finite partition. Assume the sum of the polynomial integrals over all four charts is at most $`2Q(\alpha_{r_z}-\gamma)`$. An enclosure by roles suffices if each role chord dominates the sum of the weighted piece lengths in that role at every nonexceptional slope. For the corrected coefficients one can instead apply [table_slack](NTL157/Envelope.lean) at all the quadrature nodes together, taking the node weights into the nonnegative product terms.

Then the discrete discounted risk in Section 1 of [TUNING.md](TUNING.md) satisfies
```math
 R_z\le(\alpha_{r_z}-\gamma)L+60000u^2 .
```
Thus $`L\ge480000u^2/\gamma`$ implies the required $`(\alpha_{r_z}-7\gamma/8)L`$ bound. This threshold covers this comparison alone.

## 1. Primitive slopes on one interval

For a nonnegative function $`f`$ and $`0\le\beta\le1`$ write
```math
 P_\beta(f)=\sum_{1\le h\le n^\beta}\frac1{h^2}
 \sum_{\substack{0 < j < h\\(h,j)=1}}f(j/h).
```
For any interval $`I\subset[0,1]`$, allowing arbitrary endpoints, singletons and the empty set,
```math
 QP_\beta({\bf1}_I)\le \beta L |I|+3+\log K.\qquad\text{(1)}
```
Indeed $`Q\le\sum_{k=1}^K k^{-2}`$. Multiplying $`(j,h)`$ by $`k`$ gives distinct pairs $`(kj,kh)`$ since the gcd recovers $`k`$. Thus the left side is at most the unrestricted sum up to $`K\lfloor n^\beta\rfloor`$. At denominator $`m`$ there are at most $`m|I|+1`$ admissible numerators. Sum the two terms using $`\sum_{m\le X}1/m\le1+\log X`$, $`\sum_{m\ge1}m^{-2}\le2`$ and $`|I|\le1`$. For a singleton this still pays for a rational slope of small denominator.

## 2. A common refinement exact in slope

For each $`-n\le r < n-1`$ define
```math
 I_{ir}=\{t\in(0,1):z+(r/n)e(t),\ z+((r+1)/n)e(t)\ \text{both lie in } C_i\},
 \qquad F_i(t)=\frac1n\sum_r{\bf1}_{I_{ir}}(t).
```
Each $`I_{ir}`$ is an interval by convexity and affinity in $`t`$. For a fixed slope the contributing radial segments have disjoint interiors and are contained in the chord. In particular $`0\le F_i(t)\le\ell_i(t)\le2`$.

In each chart refine the certificate partition at all exceptional points and at all endpoints of these intervals. The endpoints of every pairwise intersection are then included as well. Only $`4nu`$ extra endpoints at most are needed for the radial samples. Use this **same refinement for all ordered pairs** in that chart, regardless of height cutoff.

On each consecutive subinterval $`[a,b]`$ of positive length put weights $`4(b-a)/7,3(b-a)/7`$ at $`(3a+b)/4,(a+5b)/6`$. Denote the resulting positive sum by $`\mathcal A`$. The weights total one per chart. The nodes are strictly internal, so the sum on every intersection indicator equals its length even when isolated values differ. The normalized moments are $`1,1/2,1/3`$, so the rule is exact on each certificate polynomial. No node is exceptional.

Expanding $`F_i F_j`$ gives at most $`4n^2`$ intersection indicators with coefficient $`1/n^2`$. Apply (1) to each and sum. By positivity,
```math
 QP_\beta(F_i F_j)
 \le\beta L\,\mathcal A(F_iF_j)+4(3+\log K)
 \le\beta L\,\mathcal A(\ell_i\ell_j)+4(3+\log K).\qquad\text{(2)}
```
The constant is independent of the number and lengths of the refined bins. Primitive rational slopes at endpoints were already charged in (1).

## 3. From radial pairs to board points

On a primitive line of height $`h`$ and slope $`t=j/h`$ in this chart, a board displacement is an integer multiple of $`h\,e(t)`$ up to sign in index coordinates. Its signed dominant coordinate is in $`[-n+1,n-1]`$. If the line has $`m\ge1`$ predecessors assigned to piece $`i`$, the first and last radial indices differ by at least $`h(m-1)`$. Every intervening adjacent pair belongs to that piece by convexity. This proves
```math
 m/n\le F_i(t)/h+1/n .
```
The inequality holds also when $`m=0`$. In particular a single occupied point on a chord of zero length costs only the displayed $`1/n`$.

After multiplication for an ordered pair of pieces, the error above $`F_i F_j/h^2`$ is at most $`4/(nh)+1/n^2`$ before applying densities. There are at most $`h`$ slopes per height and chart. Summing the error to height $`n`$ gives at most 5. The four directions outside the open charts are the axes and diagonals. Each costs at most 4 per ordered pair before densities, since the normalized count in a piece is at most 2.

Choose one containing piece for each predecessor, drop the distinctness restriction for an upper bound and divide the ordered sum by two. Inequality (2) and the enclosure give
```math
\begin{aligned}
 R_z
 &\le \frac L{2Q}\sum_{\text{charts}}\mathcal A(H)
    +\frac{81u^2}2\left[4\left(5+\frac{4(3+\log K)}Q\right)+16\right]
 \\ &\le (\alpha_{r_z}-\gamma)L +60000u^2 .
\end{aligned}
```
Indeed $`Q\ge1`$ and $`\log K=9\log 10\le81`$ make the bracketed contribution including its prefactor at most $`55890u^2`$. This proves the claim. Only the number of convex covering pieces must be bounded uniformly for this argument. Finiteness for each individual pivot suffices for the exceptional slopes and the quadratic bins.

## Checks and limits

Run `python -E -B -S check_refine.py` from the project directory for the [exact small checks](check_refine.py). They exercise the endpoint conventions, the primitive multiplication count and radial thinning. This proof is a replacement for the slope-mesh comparison in [Part B of the paper](paper/PROOF.md). Constructing the particular continuous pieces and verifying their angular enclosures remain separate requirements. The refined partition is a proof device and need never be enumerated on the actual large boards.
