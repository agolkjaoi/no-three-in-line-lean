# D5 with one charge per phase rule

**Local partial formalization, 27 December 2026.** The main implication is [target_of_shifts](NTL157/ShiftTarget.lean). The new Lean proof covers simultaneous shifts, the large-coefficient comparison including its boundary and divisibility errors, and a reduction to an averaged remainder on the original grid. The corrected input still needs an actual arithmetic construction, a proof that its pairs split into the required domains, and an estimate of the remainder. This note does not assert a complete Lean proof of the lower bound.

## 1. What remains to be estimated

Use the original support, layout, role parameters, low-line slack and baseline mass in [SCALES.md](SCALES.md). Write $`\tau=1/500000000000`$, $`\gamma=1/(2\cdot10^9)`$. For each pivot $`x`$ let $`R_x`$ be its original mean high risk on a sample of the outer coordinates. Its available budget after the original low risk $`A_x`$ is
```math
G_x=(\alpha_x-5\gamma/8)\log n-A_x.
```
In this section $`R_x`$ denotes a risk. In the scale discussion below we use $`\rho`$ for a geometric width.

At $`x`$ choose a finite list of $`m_x`$ phase rules and any finite collection of weighted domains, each attached to one rule. Let $`C_x`$ be the sum of the weighted kernel sums over these domains, and set
```math
B_x=\sum_i w_i(\#S_i+\eta_x N_i^2).
```
Here $`S_i`$ is the set of primitive pairs in one domain, $`w_i\ge0`$ is constant on that domain, $`N_i`$ includes a buffer for translations, and $`0<\eta_x\le1`$. Sections 2 and 3 specify the tests on the rules and domains. They give
```math
\Pr(C_x>B_x)\le15m_x/T_x,
```
where $`T_x>0`$ is a common accuracy parameter for the rules at this pivot. There is **no factor for the number of domains or displacements**.

Fix $`\delta>0`$ on the board and write $`p_\delta(t)=\min(1,\max(0,1+t/\delta))`$. A sufficient replacement for the weighted failure condition of [SCALES.md](SCALES.md) is
```math
\sum_x b_x\left(
 \mathbb E\,p_\delta\big((R_x-C_x)-(G_x-B_x)\big)
 + 15m_x/T_x\right)\le\frac{\tau^2}{12}n. \qquad\text{(1)}
```
Indeed on $`C_x\le B_x`$, a violation $`R_x>G_x`$ makes the clipped quantity one. Otherwise a failed rule pays one. This comparison is pointwise and needs no independence of $`R_x`$ and $`C_x`$. The outer average uses the original finite window and all external data. The map extracting the uniform phase from the external data is an explicit product equivalence.

[ShiftBatch](NTL157/ShiftBatch.lean), [ShiftClip](NTL157/ShiftClip.lean) and [ShiftTarget](NTL157/ShiftTarget.lean) prove this route to the integer conclusion. Only the remainder is charged in (1). For example, on an event where $`R_x-C_x\le G_x-B_x-\delta+F_x`$ with $`F_x\ge0`$, the clipped term is at most $`F_x/\delta`$. The complement can be charged by its probability. This allows the small-coefficient exceptions and the D4 excess to be treated differently. No such bound for the actual table is assumed to have been checked.

## 2. Finite simultaneous shifts

Use prime $`M`$, a positive integer base $`B`$, and period $`BM`$. The signed pivot tick $`z`$ is uniform on $`[-V,V)\cap\mathbb Z`$, with $`V>0`$. The external phase $`\theta`$ is uniform in $`\mathbb Z/M`$. [ShiftLaw](NTL157/ShiftLaw.lean) proves this joint law from the original passing window and an external product equivalence. A signed representative is unique in a window whose length is at most its period. Each representative has the same number of lifts in the common intercept group.

A rule has two integer phases $`P=X+z+Bx[\theta]_M`$ and $`P'=Y+z+By[\theta]_M`$. Here $`x,y`$ are frequency coefficients, local to this section. Success means that for every column $`j\bmod M`$ some $`u,v,k\in\mathbb Z`$ satisfy
```math
Q\mid u,v,\quad |u|,|v|\le QA,\quad
|uP-vP'+B[j]_M-BMk|\le2Br. \qquad\text{(2)}
```
The [rule tests](NTL157/ShiftRule.lean) use $`Q>0`$ and allow any of four proofs.

* If $`2r\ge M`$, take $`u=v=k=0`$.
* If $`X=Y=x=y=0`$, choose $`R\in\mathbb N`$ with $`BM\le QAR`$, $`QV\le2Br`$ and $`RT\le V`$. Outside $`|z| < R`$, use $`u=-\mathrm{sgn}(z)Q\lfloor B[j]_M/(Q|z|)\rfloor`$, $`v=k=0`$. At most $`2R`$ ticks can fail, a fraction at most $`1/T`$. See [OverlapSame](NTL157/OverlapSame.lean).
* For the two remaining tests assume $`A\le M`$, $`Q\ne0\bmod M`$, and $`2r\le M`$. If one of $`x,y`$ is nonzero modulo $`M`$ and $`MT\le A(2r)`$, the [fixed-tick bound](NTL157/Frequency.lean) gives failure at most $`1/T`$.
* For $`x\ne y\bmod M`$, put $`H=2r>0`$. Require $`QA\le Br`$, $`T\le A`$, $`MT\le A^2H`$, and $`BM(\lfloor\log_2(2A)\rfloor+2)T\le A^2V`$. The bound is $`15/T`$ by the argument below.

### The mixed case

Use the $`A^2`$ candidates $`(a,b)`$ with $`0\le a,b < A`$. Count the candidates for which $`Q(aP-bP')+B[j]_M`$ belongs to $`[-Br,Br)`$ modulo $`BM`$. At fixed $`z,\theta`$ each candidate covers exactly $`H`$ columns. The mean count per column is $`\mu=A^2H/M`$. A strict majority of covered columns supplies (2) by subtraction. A failed row therefore costs at least $`M\mu^2`$ in the sum of squared deviations by the [exact row calculation](REDUCTIONS.md).

At fixed $`z`$, distinct frequencies $`Q(ax-by)\bmod M`$ have independent window tests under uniform $`(\theta,j)`$. Distinct equal-frequency partners have a nonzero signed difference
```math
d=(a-b)-(a'-b').
```
For fixed first candidate, each $`d`$ occurs at most once, since the frequency and the coordinate difference determine the two coordinates modulo $`M`$ and $`A\le M`$. There are at most $`A`$ partners and $`\sum 1/|d|\le2\mathcal H_{2A}`$, where $`\mathcal H_m=\sum_{j=1}^m1/j`$. See [OverlapPartners](NTL157/OverlapPartners.lean).

If the windows meet, subtraction cancels the column and requires $`|Qdz+c-BMt|\le BH`$ for some integer $`t`$ and fixed $`c`$. For general nonzero $`l`$, modulus $`G`$ and radius $`R\ge |l|`$, the [tick count](NTL157/OverlapTicks.lean) for $`|lz+c-Gt|\le R`$ is at most $`9(VR/G+R/|l|)`$. When $`R\le G`$, there are at most $`2V|l|/G+3`$ possible quotients and at most $`3R/|l|`$ ticks per quotient. For $`R>G`$ use all $`2V`$ ticks. Here $`|Qd|\le 2QA\le BH`$. Each intersection contains at most $`H`$ columns. Consequently the sum of intersection sizes over all ticks and all off-diagonal partners of one candidate is at most
```math
K=9H^2(AV/M+2B\mathcal H_{2A}).
```

Expanding the centered square, unequal-frequency covariance vanishes. For the diagonal and the other equal-frequency terms discard the nonpositive subtractions. The total over $`z,\theta,j`$ is at most $`A^2M(2VH+K)`$. Divide by $`M\mu^2`$ per failed row and by $`2VM`$ rows. The failure proportion is bounded by
```math
\frac{M}{A^2H}+\frac{9}{2A}+\frac{9BM\mathcal H_{2A}}{A^2V}\le\frac{15}{T}.
```
See [OverlapVariance](NTL157/OverlapVariance.lean), [OverlapSum](NTL157/OverlapSum.lean), [OverlapRate](NTL157/OverlapRate.lean) and [OverlapMixed](NTL157/OverlapMixed.lean).

## 3. From one successful rule to every domain

Fix the sign of the second coefficient. The remaining coefficient pair $`(p,q)`$ is positive and coprime and ranges over the integer points of a rectangle intersected with $`q\le p`$. Use $`P'`$ or $`-P'`$ according to that sign. Reversing $`v`$ in (2) suffices for the latter case. The weight is constant on the domain. Use the normalized [two-window kernel](NTL157/Kernel.lean)
```math
D_G(r,s;w)=\frac{G}{4rs}\#\{(i,j)\in[-r,r)\times[-s,s)\cap\mathbb Z^2:i-j\equiv w\bmod G\}.
```
The summand at $`(p,q)`$ is $`D_{MB}(pa,qb;pP-qP')`$ with $`a,b`$ positive integer width factors and $`B\mid a`$. In this section $`H`$ is a lower bound on both coefficients. Take $`H\ge1`$, $`H\le N`$ and require $`p+E,q+E\le N`$. The positive integer buffer $`E`$ satisfies $`QA\le E`$ and $`2Br\le E\max(a,b)`$.

For a fixed column translate by $`(u,v)`$ from (2). At the translated pair $`(p',q')`$ use radii $`(|p'|+2E)a,(|q'|+2E)b`$ and phase $`p'P-q'P'+B[j]_M`$. The increases are at least $`Ea,Eb`$. The larger width absorbs the entire reduced phase error by shifting that coordinate of the kernel, so the old pairs inject into the new ones. The ratio of areas is at most $`(1+3E/H)^2`$. See [ShiftWindow](NTL157/ShiftWindow.lean).

Enlarge the target set to the union of **all** allowed translations with displacement at most $`E`$ in either coordinate and both coordinates divisible by $`Q`$. This set is independent of the column. Every new summand has average one over the columns by the exact kernel identity and $`B\mid a`$. The [averaging lemma](NTL157/ShiftAverage.lean) allows different injections for different columns.

Choose an integer $`D\ge1`$ such that every positive integer at most $`D`$ divides $`Q`$. The surplus outside the rectangle cut by the diagonal is at most $`6E(2N+1)`$, from four strips of width $`E`$ and a diagonal strip of width $`2E`$. Inside, any new pair has gcd greater than $`D`$. A smaller nontrivial gcd would also divide both original coordinates. For a divisor $`j>D`$ the two nonzero coordinates give at most $`(2N/j)^2`$ possibilities. Summing with $`1/j^2\le1/(j-1)-1/j`$ gives $`4N^2/D`$. It follows that
```math
\sum_{(p,q)\in S}D_{MB}(pa,qb;pP-qP')
\le (1+3E/H)^2\big(\#S+6E(2N+1)+4N^2/D\big).
```
For $`0<\eta\le1`$, $`64E\le\eta H`$ and $`64\le\eta D`$, this is at most $`\#S+\eta N^2`$. Indeed $`\#S\le N^2`$, the inflation factor is at most $`1+\eta/4\le2`$ and the two surpluses total at most $`22\eta N^2/64`$. See [ShiftEdges](NTL157/ShiftEdges.lean), [ShiftSieve](NTL157/ShiftSieve.lean), [ShiftDomain](NTL157/ShiftDomain.lean) and [ShiftError](NTL157/ShiftError.lean). Summing with nonnegative weights proves the claim for every domain at once on the intersection of rule successes.

## 4. Fixed-loss specialization on paper

The following scale choices explain how the finite inequalities can be used. [RANGES.md](RANGES.md) gives a formalized partition of the actual displacements with a different sufficient choice of cutoffs. The limits of the parameters still require formalization. Use the role exponents $`d=\min(w_1,w_2)`$, $`w_v`$ and $`\lambda`$ from Part A of the accompanying paper. Let $`\rho`$ be the larger predecessor half-width before division by the label prime, and $`R_v`$ the analogous pivot width. Thus $`\rho\sim n^{-d}`$, $`R_v\sim n^{-w_v}`$ and $`M\rho,MR_v`$ are integers. Use $`B=B_0`$ from D1. For a fixed accuracy $`\eta`$ choose
```math
D=\lceil64/\eta\rceil,\quad Q=D!,\quad
L=\lceil\log_2(2n)\rceil,\quad T=\sqrt L,\quad
A=\lceil n^\lambda L\rceil,\quad r=A M\rho,\quad V=BMR_v,\quad E=2QA .
```
Taking a common multiple in place of the factorial also works. $`Q`$ is fixed before $`n`$ varies. This avoids tracking a growing cutoff when the desired loss is fixed.

* For $`2\lambda=d`$ and a nonzero label difference the simple test works since $`A(2r)/M=2A^2\rho`$ grows as $`2L^2`$.
* In the mixed regime $`2\lambda < d`$, distinct predecessor labels give distinct frequencies for the two axes. Since $`3\lambda\ge d`$ and $`2\lambda\ge w_v`$, both $`A^2(2r)/M`$ and $`A^2V/(BM(\lfloor\log_2(2A)\rfloor+2))`$ dominate $`\sqrt L`$. Also $`QA\le Br`$ eventually.
* With three equal labels use the wide case if $`\lambda=d`$. Otherwise $`\lambda=w_v < d\le2w_v`$. Take $`R=\lceil BM/(QA)\rceil`$. Then $`RT/V\to0`$ and $`QV/(2Br)=O(Q/L)`$, giving the common-label test.

Use the two cutoffs $`J=n^\lambda/L`$ and $`B_*=A L^2`$ for the farther coefficient. For a displacement $`W`$ put $`N_0=\lfloor n/\|W\|_\infty\rfloor`$. In the range $`B_*\le p\le N_0`$, $`q\ge N_0/L`$, take $`N=N_0+E`$ and $`H=\lceil N_0/L\rceil`$. Then $`64E/H\le128Q/L`$ eventually fits the fixed $`\eta`$. Only a bounded number of domains per displacement is needed under the polygonal hypothesis. With $`w_i=O(n^{-2})`$ one gets $`\sum_i w_i N_i^2=O(\log n)`$ by summing over displacement heights. Thus one can first choose $`\eta`$ small enough to keep the deterministic enlargement within a fixed fraction of $`\gamma\log n`$. The bound $`15m_x/T`$ tends to zero for bounded $`m_x`$.

For these changed cutoffs, the small-coefficient union bounds of D5 remain $`o(1)`$ by the same powers of $`J`$ in that section. The middle range has $`\log(B_*/J)=O(\log L)`$. If the bounded first-moment estimates of D4 hold, the omitted thin part $`q < N_0/L`$ has expected cost $`O(1)`$ by summing $`O(N_0^2/L)`$ pairs per displacement. These estimates explain why a fixed loss permits the shorter scale choices. They do not validate the decomposition of the raw mean. [SHORT.md](SHORT.md) supplies the short-pair tests and the conditional common-form excess calculation, including their summed costs under finite hypotheses. [EXCEPTIONS.md](EXCEPTIONS.md), [LIFTS.md](LIFTS.md) and [RANGES.md](RANGES.md) give the other range estimates. The geometric and arithmetic instantiation still requires work in Lean.

For clarity, suppose the disjoint primitive counts on the right belong to the original high budget $`B_x^{\rm high}`$, with $`A_x+B_x^{\rm high}\le(\alpha_x-7\gamma/8)\log n`$. Choosing the deterministic enlargement at most $`\gamma\log n/8`$ gives $`G_x-B_x\ge\gamma\log n/8`$. Set $`\delta=\gamma\log n/16`$. On any sample where $`R_x-C_x\le F_x`$ with $`F_x\ge0`$, the clipped term in (1) is bounded by $`F_x/\delta`$. It is therefore enough that the exceptional pivot mass averaged over samples be $`o(n)`$ and that the mass-weighted sum of expected nonnegative errors on the other samples be $`o(n\log n)`$. Uniformity in the pivot is unnecessary here. The fixed number of labels, the row bound and $`T\to\infty`$ take care of the rule charges.

## 5. Reproduction

See [README.md](README.md) for the staged Lean audit. Run `python -E -B -S check_shifts.py` for the [independent integer and rational checks](check_shifts.py). The examples include a case with 16 actual failed rows out of 248 and another with no failures. In the first example 41 rows lack a strict majority. The proof uses only the inclusion of failures in those rows. The script also enumerates half-open kernel counts directly, compares both coefficient signs, and checks an example with a large common multiple and $`\eta=1/2`$. These computations check the formulas. The geometric certificate was not replayed.
