# From actual high-line pairs to a two-variable cost test

Local checkpoint of 27 December 2026. English proof and verification guide for D4 and its interface with D5. The target is the corrected $`1.57802`$ design. The implication in [ProxyTarget](NTL157/ProxyTarget.lean) is proved in Lean. [LIFTS.md](LIFTS.md) proves its local comparisons for a prescribed proxy under the labeled layout and draw assumptions. Existence of the input family remains open in Lean.

## 1. What the reduction buys

For each pivot, give one function $`P_j(z,\theta)`$ per group of earlier pairs. A group fixes two signed step coefficients and two roles. The arguments are the signed pivot tick $`z`$ and the external phase $`\theta`$. Extra randomness, including the selected quadratic form, is absent from $`P_j`$. After the local comparisons below, the only remaining **aggregate error test** is a weighted sum of
```math
T_x=\frac{1}{2V_x M}
 \sum_{z=-V_x}^{V_x-1}\sum_{\theta\in\mathbb F_M}
 {\bf1}_{\mathrm{Clear}(z,\theta)}
 \left[\sum_j P_j(z,\theta)-\mathrm{cost}_x(z,\theta)\right]_+ .
```
Here $`V_x`$ is the pivot radius and $`\mathrm{cost}_x`$ is the sum over long comparison domains in [SHIFTS.md](SHIFTS.md). The other tests include the baseline mass, line loads, margin and success probabilities. The exact contract is in Section 5.

There is no independent input for the multiplicities of earlier pairs, the list of exceptional displacements, a separate bound on the mesh cost or the count of common-form errors. This is a sufficient condition for a proof. Enumerating the two-variable grid for an asymptotic family would still be impractical. The purpose of $`T_x`$ is to make an analytic estimate possible.

## 2. Index the earlier pairs once

Fix a pivot $`x`$ in the ordered support of a [grid design](NTL157/GridDesign.lean). On a high primitive line through $`x`$, take two different earlier sites. Write their nonzero signed step numbers as $`j_1,j_2`$ in the primitive orientation, which has positive second coordinate or points right on a horizontal line. Put the more distant point second. In an equal-distance tie the second step is positive. Let
```math
g=\operatorname{sgn}(j_2)\gcd(|j_1|,|j_2|),\quad
i=j_1/g,\quad b=j_2/g,\quad W=g\,d
```
for primitive direction $`d`$. The sites are $`x+iW`$ and $`x+bW`$. The code $`c=(b,i,W)`$ satisfies
```math
1\le b < n,\qquad -b\le i < b,\quad i\ne0,\quad \gcd(i,b)=1,\qquad
0<\|W\|_\infty\le\lfloor n/b\rfloor.
```
Conversely the two sites recover the line and the oriented steps. The reduced fraction $`i/b`$ is unique with positive denominator, and the far displacement then determines $`W`$. In particular, a nonprimitive $`W`$ must not be used in place of $`d`$ for the high-line test. See [Atlas](NTL157/Atlas.lean), [uniqueness](NTL157/AtlasUnique.lean), [order](NTL157/AtlasOrder.lean) and [codes](NTL157/AtlasCodes.lean).

For pivot intercept $`u`$ and external draw $`t`$, let $`A_c(u,t)`$ be the product of the two raw masses averaged over the $`M^2`$ slope vectors. Projecting a uniform slope vector onto any nonzero displacement modulo $`M`$ gives a uniform scalar. Undo that projection on each primitive line and interchange the finite sums. [AtlasMean](NTL157/AtlasMean.lean) gives the original high-line conditional mean exactly as $`\sum_c A_c(u,t)`$. There is no factor of two.

For any subset of codes let $`j=(b,i,r,s)`$ record the ordered roles of the two sites. For fixed $`j`$ one vector indexes each term. As $`i`$ lies in $`[-b,b)`$ and there are 21 roles, at most $`2b\cdot21^2=882b`$ groups have denominator $`b`$. [AtlasGroups](NTL157/AtlasGroups.lean) gives this count and the sum identity for every subset, including those retained below.

## 3. Charge all affordable exceptions before restricting the sample

Let $`w_c`$ be the product of the two initial masses, $`U_0=81/n^2`$ and $`H_n=\sum_{b=1}^n1/b`$. The layout bounds each mass by $`9/n`$, hence $`w_c\le U_0`$. The bar below is the average over the whole pivot window and the whole external draw. For a role prime $`p`$ mark $`c`$ when **both** conditions hold:
```math
\begin{aligned}
& p\mid b\quad\text{or}\quad p\mid i\quad\text{or}\quad p\mid(b-i)
       \quad\text{or}\quad W\equiv0\pmod p,
\\ & \overline{A_c}\le 2U_0(1+p^2/b).
\end{aligned}
```
The last vector congruence concerns both coordinates. The [test](NTL157/ExceptionGrid.lean) is deterministic. It is defined by a finite mean for use in a proof, not as a request to compute every mean. Section 4 supplies ways of establishing this inequality. Keep exactly the unmarked codes.

For each $`b`$ there are at most $`9(n/b)^2`$ nonzero vectors. The same count with $`n/(bp)`$ applies to the zero residue, since the zero vector has been excluded. There are at most $`2b`$ numerators. The nonzero multiples of $`p`$ with absolute value at most $`b`$ number at most $`2b/p`$. The gap $`b-i`$ is nonzero with absolute value at most $`2b`$ and determines $`i`$, contributing at most $`4b/p`$. Both tests are empty if $`p>2b`$. The exception count is therefore at most
```math
9(n/b)^2\left(2b\,{\bf1}_{p\mid b}
 +6(b/p)\,{\bf1}_{p\le2b}+2b/p^2\right).
```
See [numerators](NTL157/ExceptionIndex.lean), [vectors](NTL157/ExceptionBox.lean) and [slices](NTL157/ExceptionSlice.lean).

Write $`q_b=(1+p^2/b)/b^2`$. For the three terms before multiplication by $`2,6,2`$, respectively, we have
```math
\sum_{p\mid b} bq_b\le H_n/p+2,\qquad
\sum_{2b\ge p}(b/p)q_b\le H_n/p+4,\qquad
\sum_b (b/p^2)q_b\le H_n/p+2.
```
All sums have $`1\le b\le n`$. In the first sum substitute $`b=pj`$. In the second keep the lower endpoint $`\lceil p/2\rceil`$ when summing $`p/b^2`$. Use $`1/b^2\le 2/b-2/(b+1)`$ throughout. Thus the sum of the marked means for one role is at most $`2B_p`$, with $`B_p=729(10H_n/p+32)`$. Without the exception tests the sum of $`U_0`$ over all codes is at most $`1458H_n`$. These are the [three prices](NTL157/ExceptionPrice.lean) and their [combined bounds](NTL157/ExceptionWeight.lean).

Set $`\xi=4/n^8`$. On every draw,
```math
\mathrm{originalMean}_x\le
  \sum_{c\ \mathrm{kept}} [A_c-U_0\xi]_+ + F_x,\qquad
 F_x=\sum_{\text{roles }r}\sum_{c\ \mathrm{marked\ at}\ r} A_c
       +1458\xi H_n.
```
Every unretained code occurs at least once in the second sum. Repeated roles or primes cause no difficulty because each $`A_c`$ is nonnegative. Each retained code loses at most $`U_0\xi`$. By linearity, $`\overline{F_x}\le \sum_r 2B_{p_r}+1458\xi H_n`$. See [ExceptionFee](NTL157/ExceptionFee.lean) and [ExceptionAvg](NTL157/ExceptionAvg.lean). The bound uses the unconditional average on the pivot sample space. Conditioning this bound on the success of the short tests would require an additional argument.

## 4. Prove local tests on the retained groups

Write $`G=2001M`$, with $`M`$ the slope prime. We use the labeled layout of [AtlasRaw](NTL157/AtlasRaw.lean), with $`L=G P_*`$ for a common multiple $`P_*`$ of the role primes. Its phase splits the external sample as $`\mathbb F_M\times F`$ and its quadratic data are fixed in the first coordinate. Use integer predecessor radii $`R_r=2001p_r k_r`$ and $`R_s=2001p_s k_s`$ in their own periods $`Gp_r,Gp_s`$. Write $`c_0,c_r,c_s\in[1,9]`$ for labels and $`p,q`$ for the corresponding predecessor primes. Assume distinct labels have distinct primes and equal labels have equal primes. All roles of a label may have different radii. The following sufficient hypotheses are used where needed. They are not additional conclusions about the actual numerical table.

### The two mesh comparisons

For nonzero displacement $`W\bmod M`$, average over $`W\cdot V`$ with $`V`$ the slope vector. For any fixed draw, let $`X,Y`$ denote the two intercept offsets in their respective periods, including the phase. Reindex the scalar slope by multiplication by $`p`$ for a common prime, or by $`pq`$ for two primes. These are units modulo $`M`$. The resulting affine steps and kernel period $`N`$ are
```math
(a,d,N)=(i,b,Gp)\quad\text{or}\quad(iq,bp,G).
```
This is the exact change of variables in [MeshPlaneGrid](NTL157/MeshPlaneGrid.lean), [MeshPlane](NTL157/MeshPlane.lean) and [MeshCount](NTL157/MeshCount.lean). Set $`t_1=R_r/(Gp)`$, $`t_2=R_s/(Gq)`$. The raw product mean is $`w_c`$ times the simultaneous hit probability divided by $`4t_1t_2`$.

When the steps are coprime, put $`R=bR_r`$, $`S=|i|R_s`$ and $`H=(N/M)|a|d`$. The integer relations $`Nd=Gpb`$ and $`Na=Gqi`$ match both the shifts and the radii. The [two-window inequality](REDUCTIONS.md) gives
```math
 A_c \le w_c\left(D_N(R,S;bX-iY)
 +\frac{2+2(R+S+H)/N}{2M t_1t_2}\right).
```
Here $`D_N(R,S;w)`$ is $`N/(4RS)`$ times the number of tick pairs in $`[-R,R)\times[-S,S)`$ with difference congruent to $`w`$ modulo $`N`$. Assume $`M\ge n^{12}`$ and the scale variable of the design is at least 2. The role bounds imply $`t_1,t_2\in[1/n,1]`$ and $`p,q\le n`$. Thus $`|a|,d\le n^2`$, $`R,S\le Nn^2`$ and $`H\le N`$. The error is at most $`8n^2/(2n^{12}/n^2)=4/n^8`$. See [ExceptionMesh](NTL157/ExceptionMesh.lean), [MeshKernelProduct](NTL157/MeshKernelProduct.lean), [MeshKernel](NTL157/MeshKernel.lean) and [AtlasRawMesh](NTL157/AtlasRawMesh.lean). Since $`0\le w_c\le U_0`$ and $`D_N\ge0`$, the trimmed term is at most $`w_cD_N`$. This is [ProxyKernel](NTL157/ProxyKernel.lean).

### Distinct labels

The determinant test uses
```math
m=b(c_0-c_r)-i(c_0-c_s).
```
For $`b>8`$ one has $`m\ne0`$. Indeed, $`m=0`$ and coprimality would force $`b\mid c_0-c_s`$, hence $`c_s=c_0`$ and then $`c_r=c_s`$. Also $`|m|\le16b<16n\le M`$ by the layout. At fixed intercept and phase-independent coordinates, the linear map from scalar slope and phase to the two affine coordinates has determinant $`-m/(pq)`$. It is bijective. A radius divisible by $`2001p`$ gives exactly $`2k_r`$ hits on that coordinate, regardless of the offset, and analogously for $`q`$. After normalization, $`\overline{A_c}=w_c`$ exactly. See [DistinctMarginal](NTL157/DistinctMarginal.lean), [DistinctSite](NTL157/DistinctSite.lean), [DistinctDraw](NTL157/DistinctDraw.lean), [AtlasRawPhase](NTL157/AtlasRawPhase.lean) and [AtlasRawWide](NTL157/AtlasRawWide.lean).

Consequently a retained code with $`b>8`$ fails every arithmetic exception test. This ensures $`\gcd(iq,bp)=1`$. For $`b\le8`$ the same coprimality follows directly from $`p,q>8`$, $`p\ne q`$ and $`0<|i|\le b`$. A zero vector modulo a label prime in this small case causes no problem. [AtlasRawCross](NTL157/AtlasRawCross.lean) treats both cases.

Projection modulo $`G`$ kills the quadratic lift. Define
```math
\Phi=M[b(c_0^2-c_r^2)-i(c_0^2-c_s^2)]+(b-i)z+2001m[\theta]_M .
```
The offset equality $`bX-iY\equiv\Phi\pmod G`$ holds throughout the pivot window by [MeshOffset](NTL157/MeshOffset.lean). Thus for these labels [Labels.cross_test](NTL157/ProxyPhase.lean) proves the local comparison whenever
```math
 P_j(z,\theta)\ \ge\ \left(\sum_{W\ \mathrm{kept\ in}\ j}w_{(b,i,W)}\right)D_G(R,S;\Phi).
```
There is no error term left in this local test and no restriction on the denominator. The option of using the smaller zero proxy for short groups is described below.

### Common labels and the two short-group rules

For a shared prime, $`\gcd(i,b)=1`$ already. Assuming $`G\le pR_r`$, or equivalently $`M\le p^2 k_r`$, discrepancy of the kernel gives
```math
 D_{Gp}(bR_r,|i|R_s;w)+\xi
 \le 1+\frac{Gp}{2bR_r}+\xi\le2(1+p^2/b).
```
An actual pair forces $`n\ge2`$. Thus every arithmetic exception for this prime can be marked by a pointwise bound. In particular each retained code has $`W\ne0`$ modulo $`p`$ and $`p\nmid ib(b-i)`$. See [ExceptionKeep](NTL157/ExceptionKeep.lean) and [AtlasRawCommon](NTL157/AtlasRawCommon.lean). Equal primes suffice here, even if the two roles have different radii.

On the common clear event a short group admits $`P_j=0`$ when a batch entry covers its labels, both radii and denominator, subject to the following hypotheses.

* If the three labels are not all equal, [Labels.local_zero](NTL157/AtlasRawZero.lean) applies the raw support test to each slope, then sums zeros. It uses the actual alignment recovered from the code.
* If all three labels agree, use [Labels.local_common_zero](NTL157/AtlasRawZeroCommon.lean). This needs the common primes and the preceding scale bounds. [FormAt](NTL157/AtlasRawForm.lean) requires one anisotropic form on that prime coordinate for every draw, valid simultaneously for sites of the prime. The quadratic value at the retained vector is nonzero. Multiplying by $`ib(b-i)`$ preserves this fact. Hence the nonzero-lift case of the clear test excludes simultaneous support.

The earlier [short-pair proof](SHORT.md) explains the modular tests themselves. The new implications take the surviving terms in the actual group as their input.

### Long shared groups

The [actual box theorem](NTL157/ProxyBox.lean) supplies the displacement box in the common-prime case. It assumes the preceding scale bounds, $`2049\le U^{12}\varepsilon^2`$ for the design scale $`U`$ and $`1\le p\varepsilon^2`$, where $`\varepsilon=10^{-46}`$. This last condition is stronger than the prime threshold used to pay for the exceptions. A nonempty group witnesses $`\lfloor n/b\rfloor`$ strictly above the high-line cutoff. The grid supplies the location and weight bounds. The exclusions just proved supply the nonzero residues and $`p\nmid ib(b-i)`$. [PartnerScale](NTL157/PartnerScale.lean) gives the remaining scale inequality.

The next lemma isolates the extra identity needed for long shared groups. Write $`\phi=kz+C+2001m[\theta]_M`$, $`\ell=ib(b-i)`$, and suppose the auxiliary draw splits into other data and a uniform anisotropic form $`Q`$. Take an integer lift $`v`$ depending on the intercept, phase and other data, independent of the selected form coordinate. Suppose the per-vector bound on clear samples is
```math
 A_c\le w_c\big[D_{pG}(R,S;\phi+Gv+G\ell[Q(W)]_p)+\xi\big].
```
Assume also $`2001\mid R`$ and the [active test](NTL157/PartnerJoint.lean), which holds if $`M\nmid m`$ or if all three inequalities $`k\ne0`$, $`|k|\le R+S`$ and $`G\le R+S+|k|V_x`$ hold. Then [shared_test](NTL157/ProxyShared.lean) gives the local comparison with any proxy above $`\sum_W w_c D_G(R,S;\phi)`$. Indeed, after trimming, sum the lifted kernels and take only the positive excess over this main term. This is precisely the certified error in [PartnerDraw](NTL157/PartnerDraw.lean). Its upper bound is explained in [SHORT.md](SHORT.md).

The general implication takes the displayed lifted comparison as input. Equality modulo $`G`$ alone does not determine the lift modulo $`pG`$. The subsequent [all-site CRT construction](LIFTS.md) provides the comparison and an integer lift independent of the selected form, even when the pivot label differs.

## 5. A single finite implication

Let $`\tau=1/500000000000`$, $`\gamma=1/(2\cdot10^9)`$ and $`\delta=\gamma\log n/16`$. Use $`\log n\ge10^{46}`$ and all role primes at least $`10^{46}`$. These loose sufficient cutoffs simplify an eventual statement. They are not an estimate of the first board size at which the construction works.

1. [ExceptionRate](NTL157/ExceptionRate.lean) gives $`\overline{F_x}/\delta\le\tau^2/864`$ from Section 3. Indeed $`H_n\le4\log n`$, $`n^8\ge10^{46}`$ and there are 21 role primes counted with repetitions.
2. Let $`L_j`$ be the sum of the trimmed terms in a group and put $`E_j={\bf1}_{\mathrm{Clear}}[L_j-P_j]_+`$. The [local test](NTL157/ProxyGroup.lean) requires $`L_j\le P_j+f_j`$ on clear samples in the window, where $`f_j=0`$ or $`f_j`$ is certified with side $`\lfloor n/b\rfloor`$, weight bound $`U_0`$ and accuracy $`\varepsilon`$. Then $`0\le E_j\le f_j`$ on the whole window. The previous box bound gives $`\overline{E_j}\le324U_0\lfloor n/b\rfloor^2\varepsilon`$. Summing over at most $`882b`$ groups per denominator gives
```math
 \frac{\sum_j\overline{E_j}}{\delta}
 \le\frac{882\cdot324\cdot81\varepsilon H_n}{\delta}\le\tau^2/432.
```
See [ProxyAverage](NTL157/ProxyAverage.lean) and [PartnerPrice](NTL157/PartnerPrice.lean). The result uses no independence across groups.
3. On the clear event the original conditional mean is at most the shift cost plus the sum of $`F_x`$, $`\sum_j E_j`$ and the nonnegative term inside the average in Section 1. The [signed tick law](NTL157/ShiftLaw.lean) gives the last term mean $`T_x`$. The combined mean divided by $`\delta`$ is therefore at most $`T_x/\delta+\tau^2/288`$ by [ProxyTail](NTL157/ProxyTail.lean).
4. Assume the design [parameters](NTL157/ScaleProfile.lean), total mass at least $`(\mathrm{tableMass}-\tau/2)n`$, the shift and short batch checks, shift budget plus $`\delta`$ at most the risk room at each supported pivot, and allowances for each batch at most $`\tau^2/432`$. Require the local tests and
```math
 \sum_x w_x T_x/\delta\le \tau^2 n/96
```
with $`w_x`$ the initial pivot masses. Since $`\sum_x w_x\le 9n`$, the entire cost is bounded by
```math
 \tau^2 n\left(\frac1{96}+9\left(\frac1{288}+\frac2{432}\right)\right)
 =\tau^2 n/12 .
```
This proves the [separated condition](NTL157/ShortTarget.lean). The implication [target_of_proxy](NTL157/ProxyTarget.lean) follows when the inputs exist for every sufficiently large $`n`$.

## 6. Scope and reproduction

The missing work is to construct the design, arithmetic scales, external draw and tests for the given table, and verify the geometry and CRT interface. [RANGES.md](RANGES.md) proves the domain cover and the middle and thin estimates under the stated assumptions. The angular certificate is external. This checkpoint establishes no new value of the lower bound.

Use the [Lean instructions](README.md) to rebuild. Run `python -E -B -S check_exceptions.py` from this directory for the [independent finite checks](check_exceptions.py). The script compares all 4,200 unordered collinear predecessor pairs across 140 pivots on squares of side 1 through 7, with 11,936 further support and height comparisons. It checks 1,625 exceptional slices, 125 harmonic estimates, 24 exact two-label examples including 12 with noncoprime rescaled steps, and 348 matched-grid inequalities. These examples test conventions and identities on small inputs. They do not establish the asymptotic hypotheses above.
