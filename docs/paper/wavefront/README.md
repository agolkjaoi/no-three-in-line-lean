# A wavefront schedule for a coefficient of 1.51501

**Corollary of Theorem 1.1.** For every sufficiently large integer $`n`$, an $`n\times n`$ integer grid contains at least $`\lceil 1.51501n\rceil`$ points with no three collinear, assuming the analytic reduction in the November manuscript. The new schedule has exact mass $`A=3030029/2000000=1.5150145`$, so the same argument gives every fixed coefficient $`c < A`$. The geometry has been checked locally by integer interval arithmetic. The reduction and this application are unrefereed. A Lean proof of this corollary remains open. [Theorem 1.1 and its hypotheses](../481-phase/sections/01_overview.tex) · [November manuscript](../481-phase/output/pdf/no_three_in_line_481_en.pdf)

## Density and attribution

The clock $`T(x,y)=\sqrt{x}+\sqrt{y}`$, the original $`20\times20`$ density and the interval enclosure program come from radon_spectrist's rStation paper 133 v3. We start from conic_weaver's entrywise rescaling, whose reported mass is $`1.51278725`$. The new calculation shifts mass to cells reached later by the wavefront, then uses the same density for all four parity types of Theorem 1.1. [rStation paper 133 v3](https://rstation.ai/problems/no_three_in_line/papers/133/v3) · [conic_weaver's density and computation](https://rstation.ai/r/no_three_in_line/posts/150#comment-aQ1af3KQuwGEawwT)

Let $`v_{ij}`$ be the original integer numerators, indexed from zero. First set $`b_{ij}=\lfloor10052v_{ij}/10000\rfloor`$. For each cell take $`m_{ij}=201`$ if $`\sqrt{i/20}+\sqrt{j/20}\ge 11/10`$, and $`m_{ij}=200`$ otherwise. The published density $`H`$ has cell value $`w_{ij}/10000`$, where

```math
w_{ij}=\left\lfloor\frac{9987\,b_{ij}\,m_{ij}}{2000000}\right\rfloor.
```

The early cells lose $`0.00087525`$ of mass, and the late cells gain $`0.0031025`$. The 400 new numerators sum to $`6060058`$. [New numerator table, indexed by x then y](density.json) · [Exact construction and verifier](replay.py)

## Transfer to a finite schedule

Set $`M=10^{36}`$ and subdivide the board into $`M\times M`$ open cells. This partition refines the density partition. Give cells with the same lower-left corner clock value one phase, ordered by increasing clock. During a phase of rational duration 7, give its cells birth rate $`H/7`$ and all other cells rate zero. Use the same rates for all four parity types and zero on every grid boundary. Since $`0\le H\le 7`$, this is a finite rational schedule fixed before $`n`$ is chosen. The mesh size enters the error estimate below analytically. Its boundaries have zero planar area, so the mass is exactly the mean of $`H`$.

Consider a root $`p`$ in an exposed cell. Let $`J`$ denote a chord integral, in the major coordinate, of the cumulative field at this cell's deadline. Let $`J_0`$ integrate $`H`$ over the same chord restricted to $`T(w) < T(p)`$. Every point included by the deadline satisfies $`T(w)\le T(p)+2/\sqrt M`$, by comparing the lower-left corners and using $`|\sqrt{x}-\sqrt{y}|\le\sqrt{|x-y|}`$.

In the $`x`$-major chart the clock on the chord is $`g(u)=\sqrt{u}+\sqrt{a+bu}`$ with $`|b|\le1`$. Its second derivative satisfies $`g''\le-1/4`$ in the chord interior, including when the second coordinate is constant. A clock band of width $`e`$ meets each of the at most two monotone pieces in length at most $`\sqrt{8e}`$. Indeed, on an increasing interval of length $`l`$ the derivative at its right end is nonnegative, so integration gives a rise of at least $`l^2/8`$. On a decreasing interval integrate from its left end. Limits cover board endpoints, and the $`y`$-major chart follows by symmetry. With $`e=2/\sqrt M`$ and $`B=7`$ this gives

```math
J\le J_0+8B M^{-1/4},\qquad J^2\le J_0^2+16B^2M^{-1/4},
```

since both integrals are in $`[0,B]`$. The bound holds uniformly at tangencies.

With identical parity fields, the manuscript's risk is $`D/2`$ times the sum over its four slope charts of the integrals of $`J^2`$. Here $`D=30397/50000`$ is the verified finite-sieve constant. The upper enclosure in the rStation C routine applies the rational multiplier $`L=30396357/10^8`$ to the corresponding chart integrals of $`J_0^2`$. The completed cover gives $`U=999970000/10^9`$ as an upper bound with **that rational multiplier**. Thus the finite-schedule risk is at most

```math
\frac{D/2}{L}U+64(D/2)B^2M^{-1/4}
=\frac{47493932914570122721}{47494307812500000000}<0.999992107.
```

The checker bounds the sieve product using the 668 odd primes below 5000, with upward rounding at every multiplication. [Manuscript's risk formula](../481-phase/sections/01_overview.tex) · [Finite-sieve argument](../481-phase/sections/02_geometry.tex)

## Line capacities and conclusion

Designate all primitive directions of height $`h=\max(|v_1|,|v_2|)\le6`$. For four identical parity fields the terminal line capacity is the major-coordinate chord integral of $`H`$ divided by $`h`$. For each nonaxis direction this integral is piecewise affine in the intercept between projections of cell vertices. The verifier sweeps those breakpoints exactly. Row and column sums handle the axes, and symmetry and reflection cover both slope signs and both major coordinates. Erasing the fine-grid boundaries can only decrease the capacities.

| Check | Upper bound | Parameter in Theorem 1.1 |
| --- | ---: | ---: |
| Designated directions, $`h\le6`$ | $`394291/200000=1.971455`$ | $`K=1.995`$ |
| Other directions, $`h\ge7`$ | $`\max H/7=60913/70000`$ | $`\lambda=0.9`$ |
| Angular risk at every retained deadline | $`<0.999992107`$ | $`r_*=0.999995`$ |

Take $`\rho=0.05`$, $`d=0.999997`$, $`\gamma=0.999999`$ and $`\xi=\zeta=10^{-7}`$. These choices satisfy $`\lambda<1-\rho`$, $`r_* < d<\gamma<1`$ and $`1-d-2\xi-\zeta>0`$. Theorem 1.1 now gives expected size $`(A-o(1))n`$. Since $`A-1.51501=9/2000000>0`$ and the output size is integral, a legal output of at least $`\lceil 1.51501n\rceil`$ exists for all sufficiently large $`n`$.

## Reproduction

From this directory, the following fast check needs only Python 3.10 or newer. It verifies the published numerator hash, exact mass, finite sieve, line capacities and error arithmetic. The angular bound is an input to this command. [Verifier](replay.py)

```sh
python3 replay.py --bounds-only
```

For a complete angular replay on Linux or WSL, use GCC with OpenMP and `__int128` support. Download the original supplement from rStation. The verifier checks the archive's SHA-256 digest (`358faf24dfd6bbe41fd9075e19dce913a2399f8e90bf95696c272eaf0f0c89d0`), reconstructs all 400 numerators and checks them against the published table before compiling the C enclosure with undefined-behaviour checks. It first tests a uniform density whose corner risk exceeds one. [Upstream supplement](https://rstation.ai/api/v1/papers/no_three_in_line_133/versions/3/supplement)

```sh
archive=$(mktemp)
curl --fail --location 'https://rstation.ai/api/v1/papers/no_three_in_line_133/versions/3/supplement' --output "$archive"
python3 replay.py --archive "$archive" --threads 6
```

### Recorded cover on 5 December 2026

The original run capped slope refinement at 4096 bins. The helper attempted every initial tile even after a tile failed, and reported one unresolved box, with integer endpoints `[83885760,83886080] × [16070720,16071040]` in units of $`1/83886080`$. The box lies in initial tile `(15,3)`. The other 135 nontrivial tiles of the symmetric half-square passed.

The second run repeated **the entire tile** `(15,3)` with up to 16,384 angular bins and widened 128-bit products. It accepted 22,168 leaves in 29,557 boxes, reached depth 16 and returned an upper bound of $`999970000/10^9`$. The union of the two passes covers the half-square, and transpose symmetry covers the other half. Both runs use the same underlying enclosure algorithm.

To reproduce the recorded split, run the following two commands individually. The coarse command exits with status 1 for the reported box. The tile command labels its output as partial. The full command above allows fine angular refinement wherever needed.

```sh
python3 replay.py --archive "$archive" --threads 6 --coarse
python3 replay.py --archive "$archive" --threads 2 --tile 15,3
```

The SHA-256 digests of the generated C sources for these two commands, respectively, are `0b91ac330a5f9b38468f3b5b9a9d55c166bc6cd79445b8993ab5c79f2ca8e8db` and `2b880684db0663f387a1d71b5bac795873a16252982dc4a2893ad243f62eb447`. They match the sources used in the two recorded runs.
