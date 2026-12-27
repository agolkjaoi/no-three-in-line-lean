# Changes prompted by the Lean proofs

Local research note, 27 December 2026. The section labels refer to the difference-set revision of the 1.57802 transfer. All improvements here leave the table and claimed coefficient unchanged. See [README.md](README.md) for the remaining proof obligations.

## A. A single tolerance and finite sums

Fix a board. Let $`w_o`$ be the probability of a draw and $`r_i(o)`$ the raw mass of site $`i`$, including the pass multiplier. In particular a failed pass contributes zero. The unbiasedness statement $`\sum_o w_o r_i(o)=u_i`$ suffices. Each estimate under a passing pivot is multiplied by $`u_i`$ in this notation.

For a given site, omit its index. Write $`D`$ for the low-line or marking failure, $`N`$ for bad non-slope data, $`H`$ for the upper estimate of high risk and $`e`$ for its centre. On $`N^c`$ suppose $`e\le B+T`$ with $`T>0`$. On $`D^c`$ retain $`r`$ whenever $`H\le B+2T`$. At every outcome
```math
r\le r_{\rm kept}+r\,1_D+r\,1_N+
  r\,1_{N^c}(H-e)^2/T^2.
```
Only the last case uses the gap $`H-e>T`$. This gives the pivot loss bound by summation. The definition of retention never consults $`N`$.

For the square term use $`q=w r\,1_{N^c}`$ and write $`H=\sum_i y_i`$, $`e=\sum_i e_i`$ with directions now indexed by $`i`$. Let $`0\le y_i\le a`$. The two finite hypotheses in [Moments.lean](NTL157/Moments.lean) controlling the mixed terms are
```math
\sum_o q(y_i-e_i)(y_j-e_j)\le0\ (i\ne j),\qquad
\sum_o q(a-2e_i)(y_i-e_i)\le0 .
```
All factors inside the sums are evaluated at $`o`$. Conditional pairwise independence and exact centering on each stratum imply these hypotheses when the good-mean event and the centre are fixed on that stratum. The general lemma takes the displayed inequalities as inputs. The new construction in D1 and D2 derives both equalities for a common slope plane. Since
```math
(y_i-e_i)^2\le a e_i+(a-2e_i)(y_i-e_i)
```
by $`y_i^2\le a y_i`$ and $`e_i^2\ge0`$, summing bounds the square cost by $`u\,a(B+T)`$. The weights are never normalized again. After summing over sites, some single draw clears any strictly smaller threshold. No concentration of total remaining mass is required.

Put $`\mu=4039731200025609/2560000000000000`$. Ask for original mass between $`(\mu-\epsilon)n`$ and $`2n`$, each of the three loss contributions at most $`\epsilon u_i/6`$, and a sweep losing at most the fraction $`\epsilon`$. For $`n>0`$ there is a draw above $`(\mu-3\epsilon)n`$ whenever $`0<\epsilon\le1`$. The sweep gives at least $`(\mu-5\epsilon)n`$ by $`\mu\le 2`$. For the fixed target one can use
```math
\epsilon=1/500000000000,\qquad
\mu-5\epsilon-\frac{157802}{100000}
=\frac9{2560000000000000}>0 .
```
This replaces a family of tolerances by a single tolerance in [Handoff.lean](NTL157/Handoff.lean). It does not give a numerical starting size of the board. The more general lower-envelope theorem is in [Assembly.lean](NTL157/Assembly.lean).

## C. Two windows from one integer count

Write $`I_r=[-r,r)\cap\mathbb Z`$ and let $`D_N(r,s;w)`$ be $`N/(4rs)`$ times the number of pairs $`(x,y)\in I_r\times I_s`$ with $`x-y\equiv w\bmod N`$. Fixing a coordinate and counting one residue in the longer interval gives
```math
|D_N-1|\le \frac{N}{2\max(r,s)}.
```
Partitioning these pairs by the value of $`(x-y-w)/N`$ modulo $`p`$ proves
```math
\frac1p\sum_{j=0}^{p-1}D_{pN}(r,s;w+jN)=D_N(r,s;w).
```
[Kernel](NTL157/Kernel.lean) also treats exact divisibility, support, reindexing and containment after translating the two windows.

The same pair count controls two tests of $`aj/M+A`$ and $`bj/M+B`$ with half-widths $`t,u>0`$ on $`0\le j < M`$. Assume $`M\mid N`$, $`N>0`$, $`a\ne0`$, $`b>0`$, $`\gcd(a,b)=1`$, and that $`U=NbA,V=NaB,r=Nbt,s=N|a|u`$ are integers. Set $`C=Nab/M`$ and $`H=|C|`$. For each successful $`j`$, choose any integer witnesses $`m,l`$ putting the phases into the two half-open windows. Send every $`0\le h < H`$ to
```math
(Cj+U-Nbm+h,\ Cj+V-Nal+h).
```
Both coordinates lie in the windows enlarged by $`H`$. The second coordinate before adding $`h`$ can equal $`s`$ when $`a<0`$. Equal pairs force $`b\Delta m=a\Delta l`$, whence $`\Delta m=az,\Delta l=bz`$ and $`\Delta h=C(Mz-\Delta j)`$. The range of $`h`$ forces $`\Delta h=0`$, then $`\Delta j=0`$. This argument needs only a choice of witnesses per $`j`$. Subtracting the two boundary strips costs at most $`4H(1+(r+s+H)/N)`$ pairs. Since $`rs=NMHtu`$,
```math
\frac{\Pr(\text{both})}{4tu}\le D_N(r,s;U-V)+\frac{2+2(r+s+H)/N}{2Mtu}.
```
[Tilt](NTL157/Tilt.lean) proves the integer injection and boundary count. [TiltBound](NTL157/TiltBound.lean) proves the normalized inequality, including the reversal of the open endpoint for negative $`a`$.

## D1 and D2. Use one cyclic intercept

Write $`G=B_0 M`$ and $`P=\prod_c p_c`$ for the product of distinct label primes, all coprime to $`M`$. All coordinates below are integer ticks. A uniform $`U`$ modulo $`GP`$ consists of its residue $`u`$ modulo $`G`$ and the independent reductions of the quotient $`(U-u)/G`$ modulo the $`p_c`$. This follows by the division algorithm and the Chinese remainder theorem. In particular no coprimality between $`G`$ and $`P`$ is needed for this decomposition. Combine the three coefficients of the label forms modulo $`P`$ in the same way. Write $`Q(z)`$ for the resulting value modulo $`P`$.

For $`X\in\mathbb Z/M\mathbb Z`$ put
```math
\ell_P(X)=B_0 P[P^{-1}X]_M \pmod {GP}.
```
This is additive. On projection modulo $`Gp`$ for $`p\mid P`$, it gives $`\ell_p(X)`$, since $`(P/p)[P^{-1}X]_M\equiv p^{-1}X\bmod M`$. The original test of label $`c`$ at site $`z`$ is the projection of the single expression
```math
U+\ell_P(z\cdot V-c\Theta)-Mc^2-GQ(z).
```
The formulas and the preservation of joint sums are in [JointLift](NTL157/JointLift.lean) and [Label](NTL157/Label.lean). For radius $`r`$ ticks and period $`q=Gp`$, $`0<2r\le q`$, the passing fraction is $`2r/q`$. The mass multiplier $`q/(2r)`$ has expectation one when multiplied by the pass indicator.

At a pivot, translate $`U`$ by its entire offset, including the slope term, leaving every other draw fixed. This is a bijection on the common sample space. The pivot test now sees only the new $`U'`$. The passing $`U'`$ are in bijection with a signed tick $`s\in I_r`$ and one independent residue $`\xi_c`$ for each other label. Indeed one can write $`U'=s+GJ`$ with $`J`$ specified by the residues $`\xi_c`$ and zero at the pivot label. [Fibre](NTL157/Fibre.lean) proves this bijection and the resulting weighted expectation formula for **any** function of the original draw. [Cyclic](NTL157/Cyclic.lean), [Intercept](NTL157/Intercept.lean) and [Plane](NTL157/Plane.lean) handle the count, translation and difference of residuals.

Freeze $`U'`$ and all external data, leaving the common $`V`$ uniform. A predecessor displaced by $`iD`$ depends on $`V`$ only through $`D\cdot V`$. Over a field the map $`V\mapsto(D\cdot V,D'\cdot V)`$ is bijective if $`\det(D,D')\ne0`$. Two nonparallel integer directions of height at most $`n`$ retain this property modulo a prime $`M>2n^2`$. Thus both weighted sums in A vanish for the resulting local profiles. The good-mean indicator is constant on each such fibre. The deletion alarm may depend on $`V`$ and must stay outside this cancellation. See [Slope](NTL157/Slope.lean) and [Local](NTL157/Local.lean).

## D3. One quantitative bound for every signed offset set

Let $`M`$ be prime, $`I\subseteq\{i\in\mathbb Z:0<|i|\le N\}`$ and $`N < M`$. Let $`t=k/M>0`$, $`2k\le M`$, $`8N\le k`$, $`8N^2\le M`$. At a uniform residue $`v`$ let $`Z_i`$ test $`iv/M+A_i`$ modulo one against $`[-t,t)`$, where $`qMA_i`$ is integral for a common positive integer $`q`$. For fixed $`0\le u_i\le1`$ the new finite version of (V) is
```math
\mathbb E\left(\sum_{i\in I}u_i(Z_i-2t)\right)^2
\le 32Nt\bigl(\lfloor\log_2 N\rfloor+2\bigr).
```
For $`N=0`$ read the right side as zero. This applies with $`t`$ equal to the actual radius, including when it is twice the original radius. The $`N`$ in this paragraph bounds offsets. The tick modulus used in C is $`qM`$.

To see the estimate, orient an ordered pair with $`|i|\le|j|`$, write $`i=ga,j=gb`$, $`b>0`$, $`\gcd(a,b)=1`$, and multiply $`v`$ by the unit $`g`$. Both marginals equal $`2t`$. With both half-widths equal to $`t`$, the bound in C gives
```math
\mathbb E[(Z_i-2t)(Z_j-2t)]\le \frac{4t}{b},\qquad
b=\frac{\max(|i|,|j|)}{\gcd(|i|,|j|)}.
```
Indeed, the kernel excess contributes at most $`2t/b`$. Since $`|ab|\le M`$, the remaining probability error is at most $`(8+8bt)/M\le 2t/b`$. The argument includes $`i=j`$ and $`i=-j`$. See [Factors](NTL157/Factors.lean), [Cancel](NTL157/Cancel.lean) and [Covariance](NTL157/Covariance.lean).

For each fixed $`j`$, sum first over $`0<|i|\le|j|`$. Replace the gcd by the sum of all positive common divisors. A divisor $`d`$ of $`|j|`$ contributes at most $`(d/|j|)\cdot(2|j|/d)=2`$. There are at most $`2N/d`$ admissible $`j`$ divisible by $`d`$. Doubling for both orders gives a bound $`8N\sum_{d=1}^N 1/d`$ on the sum of $`1/b`$. Grouping into dyadic intervals proves the stated bound. [Stride](NTL157/Stride.lean) and [Variance](NTL157/Variance.lean) prove the summation and the combined inequality. [TickTest](NTL157/TickTest.lean) and [LineVariance](NTL157/LineVariance.lean) transfer it to the actual cyclic test with radius $`B_0pk`$ and arbitrary fixed intercepts on a line of nonzero direction. The only random coordinate used by that test is $`p^{-1}D\cdot V`$.

### High lines

At slope $`y`$, suppose the passing index set $`S_y`$ satisfies the same-class condition of [Doubled](NTL157/Doubled.lean). Specifically, at $`x`$ with $`px=y`$ in the slope field, the tests are $`ix/M+A_i`$ modulo one of radius $`t`$. For each pair of distinct same-class indices the shifts differ by an integer and $`i-j=pd`$ for some $`d`$ in the fixed signed set $`I`$. Subtracting the two witnesses places $`dy/M`$ modulo one in the doubled window. The half-open endpoints are harmless since the difference lies strictly between $`-2t`$ and $`2t`$.

If $`|S_y|>4m`$, either there are at least $`6m^3`$ ordered triples with residues distinct from each other and from the pivot, or at least $`m`$ offsets in $`I`$ pass this doubled test. In the first alternative one counts available choices after excluding the pivot class and then each chosen class. The second follows by subtracting a single anchor in a class with more than $`m`$ members. [Crowding](NTL157/Crowding.lean) and [Doubled](NTL157/Doubled.lean) give the following consequence. Let $`E`$ be the event that $`|S_y|>4m`$ and there are fewer than $`6m^3`$ such triples. Under the grid hypotheses for **radius $`2t`$** and $`4t|I|\le m`$,
```math
\Pr(E)(m-4t|I|)^2\le 64Nt\bigl(\lfloor\log_2 N\rfloor+2\bigr).
```
For a useful upper bound on the probability one needs strict separation, for instance $`4t|I|\le m/2`$. There is no factor for the number of classes. For the corrected table, [High lines through one passing pivot](FOUR_POINTS.md) now proves the complementary triple bound and sums both branches over all supplied segments. It also verifies the same-role shifts, the doubled-window span reduction and both rounding conventions. The [grid application](LINES.md) constructs the incident segments and carries this one-role average to the common draw.

The independent deterministic step [Mark](NTL157/Mark.lean) is as follows. If role $`r`$ has raw mass at most $`b_r`$ per site, and all passing sites of that role are marked when their number exceeds $`4m_r`$, then the retained load is at most $`\sum_r 4m_r b_r`$. Testing the whole line suffices for any earlier subset. This supplies the predecessor-load hypothesis in the next reduction.

### Low lines

For an earlier subset let $`G,R`$ be its baseline and raw loads. For any nonnegative marked masses bounded pointwise by the raw masses, let $`P_1`$ be their unordered pair mass and $`P_0`$ the baseline pair mass. With baseline site weights $`g_j`$ and $`\eta>0`$,
```math
2(P_1-P_0)\le \eta G^2+(1+1/\eta)(R-G)^2+\sum_j g_j^2.
```
Indeed $`2P_1\le R^2`$, $`2P_0=G^2-\sum g_j^2`$ and $`2G(R-G)\le\eta G^2+(R-G)^2/\eta`$. [Low](NTL157/Low.lean) sums this over low directions. Include an alarm if the sum on the right exceeds $`2T`$. This avoids a square root in the test. For the paper's asymptotics one may use $`\eta=n^{-s}`$, since $`\sum G^2=O(\log n)`$ and the intended squared-error threshold is $`O(n^{-2s})`$. The [grid application](LINES.md) bounds the union of the two line tests. It uses the baseline pair mass and the diagonal correction to control the squared loads directly.

## D4. Condition after squaring the error

For the full set of forms $`\mathcal F`$ and anisotropic event $`\mathcal A`$, let $`\mu_0`$ be the all-form mean of the sum $`S`$ after resetting the value at zero. On $`\mathcal A`$ the sum agrees with the desired one. For any threshold $`t\ge\mu_0`$, Cauchy–Schwarz applied on $`\mathcal A`$ gives
```math
\left(\sum_{q\in\mathcal A}(S(q)-t)_+\right)^2
\le |\mathcal A|\sum_{q\in\mathcal F}(S(q)-\mu_0)^2 .
```
After normalization the squared conditional excess costs at most $`9/2`$ times the variance. Applying the event cost before squaring would give $`(9/2)^2`$.

For a field of odd order $`p`$, each nonzero leading coefficient and each linear coefficient exclude exactly $`(p+1)/2`$ constant terms by reflection. This gives $`2|\mathcal A|=p(p-1)^2`$. Evaluation is uniform on nonzero values at every fixed nonzero vector under this draw. For the all-form calculation at independent $`u,v`$, translation by
```math
z\longmapsto s\,\det(z,v)^2/\det(u,v)^2
```
changes the value at $`u`$ by $`s`$ while preserving the value at $`v`$. Hence the mixed moment of the centred evaluations vanishes by finite summation. [Excess.lean](NTL157/Excess.lean) and [Anisotropic.lean](NTL157/Anisotropic.lean) combine these facts. A bound for the sum over each parallel residue class remains an input.

## D5. Recover shifts with a smaller failure charge

Write $`Z_j`$ for the number of candidates covering column $`j`$ and $`\mu`$ for the exact mean over the $`M`$ columns of **each** row. If the positive columns form a strict majority, their set of differences is the entire group. Subtracting two witnesses gives the required shift. For a row that fails this test, sum
```math
2\mu Z_j+\mu^2\le (Z_j-\mu)^2+4\mu^2\,1_{\{Z_j>0\}} .
```
At $`Z_j=0`$ this is equality. Else the difference is $`(Z_j-2\mu)^2`$. Since $`\sum_j Z_j=M\mu`$ and at most half the columns are positive on a failing row, we get
```math
M\mu^2\le\sum_j(Z_j-\mu)^2 .
```
This saves the factor two in the earlier estimate. The exact mean per row is essential. A single overall mean does not give this improvement.

[Phase.lean](NTL157/Phase.lean) proves this for integer windows of radius $`Br`$ in ticks modulo $`BM`$ and a shift stride $`B`$. There are exactly $`2r`$ successful columns per candidate for $`2r\le M`$. With $`A^2`$ candidates the mean is $`2r A^2/M`$. The simultaneous conclusion includes divisibility of both shifts by $`Q`$, bounds $`QA`$ on their absolute values, and a phase error of at most $`2Br`$ ticks.

[Frequency.lean](NTL157/Frequency.lean) then uses independence for different frequencies and a bound of $`A`$ on each equal-frequency class. For prime $`M`$, $`A\le M`$, a nonzero $`Q`$ modulo $`M`$, and at least one nonzero label difference modulo $`M`$, the number $`b`$ of bad phases among the $`M`$ possible values of the phase parameter satisfies
```math
b A(2r)\le M^2 .
```
The estimate applies at fixed pivot residual. It gives the intended small error in the $`\lambda=d/2`$ branch. [SHIFTS.md](SHIFTS.md) proves the same-frequency overlap estimate for the smaller exponent, treats the common label separately and gives the large-coefficient comparison.

## D6. Cap the raw pair sum before any deletion

For a pivot $`z`$ write $`X_D`$ for the unordered pair mass of its raw predecessors along a high direction. Let $`h_z`$ bound the marked predecessor load on every such line when $`z`$ survives the alarms. Replace the separate marking experiment for each direction by the profile
```math
Y_D=\min\{X_D,h_z^2/2\}.
```
For a nonnegative final field $`f`$ dominated by the marked field, hence by the raw field, the actual predecessor pair sum is at most $`X_D`$ by monotonicity. It is at most half the squared load as well. Thus it is at most $`Y_D`$ at every surviving pivot. This proof uses no independence property of the deletions. [Pairs](NTL157/Pairs.lean) proves the bound and identifies $`X_D`$ as a function of one projected slope after recentering.

This changes the deletion rule. The capped profile can exceed the contribution remaining after the original local mark, so the new rule may delete additional sites. Its own loss estimate accounts for them. With $`a=h_z^2/2`$ we have $`0\le Y_D\le a`$ and the sum of conditional means is bounded by the sum $`M_z`$ of raw conditional means. The weighted second moment in A applies directly. Keep only unalarmed sites with $`\sum_D Y_D\le B_z+2T_z`$. Their low and high risks together are at most
```math
A_z+T_z+B_z+2T_z=A_z+B_z+3T_z.
```

[Clip](NTL157/Clip.lean) gives the precise interface. The alarm is a single event on the original common draw, including all incident line failures **and** any low-risk failure. Its conditional frequency must be at most $`\epsilon/6`$. Separately the conditional frequency of $`M_z>B_z+T_z`$ must be at most $`\epsilon/6`$. The remaining requirement on the slope draw is the deterministic inequality
```math
(h_z^2/2)(B_z+T_z)\le(\epsilon/6)T_z^2 .
```
[The mean test](NTL157/Rare.lean) removes the multiplicity of slopes from the second frequency. In the outer average over passing intercepts and external data, suppose $`M_z\le B_z+d+F`$ outside an exceptional set $`D`$, where $`F\ge0`$ and $`d < T_z`$. It suffices that
```math
\mathbb E F+(T_z-d)\Pr(D)\le(T_z-d)\epsilon/6.
```
Indeed $`(T_z-d)1_{\{M_z>B_z+T_z\}}\le F+(T_z-d)1_D`$ pointwise. No bound on the raw mean on $`D`$ is needed.

Given the mass bounds in A and the other fields of `Plan.Bounds`, [Board](NTL157/Board.lean) and [Clip](NTL157/Clip.lean) prove that there is one draw and an array of mass greater than $`(\mu-3\epsilon)n`$ satisfying the stated risk bound at every positive site, simultaneously. This intermediate theorem counts the supplied predecessor sets. [GridRisk](NTL157/GridRisk.lean) and [GridExact](NTL157/GridExact.lean) identify the grid sum with the signed-area test, ordered by rank. [The grid proof](LINES.md) also derives the alarm frequency, complete line loads and the incidence estimates at the start of the sweep. The concrete geometry, original low-line slack, sampling data and high-risk mean input remain open. [The sweep proof](SWEEP.md) constructs the process on the selected field and supplies the complete line penalty. [The finite theorem](BLOCKS.md) adds the other two penalties. [SCALES.md](SCALES.md) derives the static parameters and row bound and reduces the analytic input to one weighted tail estimate. The resulting conditional implication uses $`(1-\epsilon)(\mu-3\epsilon)\ge 157802/100000`$ at the fixed tolerance.

## F. All pivots from one threshold identity

Write $`u=W_v`$, $`b(t)=\max(2t,3\min(t,u))`$ and
```math
d_g(t)=\begin{cases}
3\min(t,u)&g=C_v,
\\ 3t-b(t)&g\ne C_v.
\end{cases}
```
These functions are nondecreasing. The actual widths obey $`2W_i\le3W_v`$ inside the pivot group. For $`t=\min(W_i,W_j)`$ the discount is $`b(t)+1_{C_i=C_j}d_{C_i}(t)`$. This is the sum of ten pairwise minima. Use one coordinate for the common part, and one coordinate per group, zero outside that group.

For $`0\le a,b\le K`$ the identity
```math
\min(a,b)=\sum_{k=0}^{K-1}1_{k < a}1_{k < b}
```
reduces each minimum to a sum of products. The proof counts an interval symbolically, so the huge upper limit never needs to be expanded. [Table.lean](NTL157/Table.lean) establishes the integer identity for every pivot and every pair from the actual width vector. This bypasses the external 42-mask equality certificate for purposes of the price inequality. The threshold sums are a proof device. The compressed masks remain convenient for computation.

[Envelope.lean](NTL157/Envelope.lean) supplies this identity to the general price theorem and proves the exact coefficient conversion and slack implication. It does not verify the leaf-specific rounding inequalities, enclosure construction or coverage of all terminals.
