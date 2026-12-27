# D5 from piecewise affine clocks

**Local Lean checkpoint, 27 December 2026.** [The partition theorem](NTL157/PatchTarget.lean) is `GridLine.target_of_patches : PatchInputs → Target157802`. The conclusion is the exact integer inequality on actual no-three-in-line sets from [Assembly](NTL157/Assembly.lean). The implication is proved in Lean. [The manuscript version](NTL157/DiscountTarget.lean) accepts the role-dependent exponent cutoff directly, as detailed in Section 6. Existence of the inputs for the corrected design remains open in Lean.

**Later reduction.** [TUNING.md](TUNING.md) supplies the primes, shared experiment and all role tests in Lean from deterministic geometric inputs. Section 6 below records an earlier choice of scales. The new proof uses smaller logarithmic powers.

## 1. What the new theorem needs

For every sufficiently large $`n`$, supply the data of [PatchInputs](NTL157/PatchTarget.lean). There are three groups of hypotheses.

* **The original board.** [Board](NTL157/RangeTarget.lean) extends [Ready](NTL157/LabelReady.lean) with $`\log n\ge10^{100}`$, mass at least $`(\mu-\tau/2)n`$ and the following inequality at every supported pivot $`x`$. Use the two risks on **original** masses $`w_y`$ of predecessors, with the same ordering and low/high split as the design.

  ```math
  R_{\rm low}(x)+R_{\rm high}^{\rm cut}(x)
      \le(\alpha_x-3\gamma/4)\log n,\qquad
  \gamma=\frac1{2\cdot10^9},\qquad \tau=\frac1{500000000000}.
  ```

  The high term includes only primitive heights $`h\le n/(B_t+1)`$ for ordered role pair $`t`$, as explained in Section 4. Here $`\mu`$ is `tableMass`. The assumptions in `Ready` still include [the layout and low line loads](NTL157/ScaleProfile.lean), the labels, moduli, phase and quadratic draw from [LIFTS.md](LIFTS.md). The bound on $`\log n`$ is an internal cutoff for one estimate. It does not give an effective board threshold for the full argument.
* **A single partition.** [Patches.Exact](NTL157/RayPatches.lean) identifies the support as the disjoint union of $`u`$ intersections of affine half-planes in integer grid coordinates. Each piece has one role, one site mass and a list of affine keys. A grid point in a piece precedes $`x`$ precisely when its keys precede the supplied deadline of $`x`$ in strict lexicographic order. Use equal list lengths for ordinary lexicographic comparison. The formal predicate returns false on exhausting either list without a strict comparison.
* **Arithmetic by role.** Supply [Motion.PerRole](NTL157/RunRoles.lean) for the same $`u`$. This is one [Motion.Valid](NTL157/RunMotion.lean) test per occupied pivot role, each with at most $`21^2`$ ordered predecessor role pairs. The radius at a pivot of role $`v`$ equals $`B_0 p_v k_v`$ with $`B_0=2001`$. The label, radius and hence every such test are unchanged on replacing the pivot by any other site of that role. This reduction to at most $`21^3`$ triples concerns the shift and short arithmetic only. The unfiltered risk inequality above still concerns every pivot.

The proof builds both batches internally. [The previous theorem](NTL157/LabelTarget.lean) required an estimate of a weighted average over pivot ticks and phases plus a budget comparison at every pivot. Sections 2–5 prove both, including all omitted pairs. A second entry point, [target_of_tiling](NTL157/RangeTarget.lean), accepts disjoint matched tiles directly when the order has a different description.

## 2. A clock produces intervals

Write $`W\ne0`$ for an integer displacement, $`h=\|W\|_\infty`$ and $`L_W=\lfloor n/h\rfloor`$. A code $`(b,i,W)`$ describes $`x+iW`$ and $`x+bW`$, with $`b>0`$, $`0<|i|\le b`$ and $`\gcd(b,|i|)=1`$. The displacement absorbs the common signed factor. Use only displacements occurring in at least one actual high-line pair. For $`b>1`$ there is no tie $`|i|=b`$. [RayCodes](NTL157/RayCodes.lean) proves that on such a displacement the numerical conditions and the two separate predecessor tests characterize actual codes. For the reverse direction an existing pair witnesses that $`W`$ is an integer multiple of a primitive high direction. The indices of the two new points on this line are $`ig`$ and $`bg`$ for the same nonzero integer $`g`$. Their absolute order is therefore correct. The tie at $`b=1`$ is handled by the short tests.

Fix the sign of the offset and a piece. Along the ray suppose that offsets $`l`$ and $`m`$ pass the grid, piece and deadline tests, where $`0 < l < k < m`$. The point at $`k`$ is an integer grid point since its coordinates are integral and lie between the corresponding coordinates at the two ends. Every affine key $`f`$ satisfies
```math
 (m-l) f_k=(m-k)f_l+(k-l)f_m.
```
This proves the strict and closed half-plane tests. For the first key in a lexicographic test, both endpoint values are at most the deadline entry. If either is strictly smaller, the value at $`k`$ is strictly smaller. Otherwise both equal the deadline entry and one proceeds to the next key. This proves the test by induction even on a constant clock piece. A stage number, an affine clock value and the two coordinates in tie order can form one key list. See [RayBetween](NTL157/RayBetween.lean), [RayClock](NTL157/RayClock.lean) and [RayPatches](NTL157/RayPatches.lean).

Consequently each piece contributes at most one interval per sign. [RunCells](NTL157/RunCells.lean) takes its first and last positive integer offsets, using $`[1,0]`$ for the empty interval. Distinct pieces cannot contain the same signed offset. The explicit step check excludes reads outside the board, where the total read function returns the pivot by default.

## 3. The partition of the codes

Fix the pivot. Let $`t`$ be the ordered pair of roles of the near and far sites. The cutoffs $`J_t,B_t`$ and $`D`$ in [Cuts.Good](NTL157/RangeCut.lean) satisfy
```math
 J_t\ge8,\qquad B_t\le J_t(\log n)^{66},\qquad D\ge10^{46}.
```
Here $`B_t`$ is the last middle denominator. $`D`$ controls the thin range and is separate from the sieve cutoff $`D_0`$ below.

1. Use one [short triple](NTL157/CanonicalShort.lean) per $`t`$ for $`b\le J_t`$. Its width is the larger of $`2001p_jk_j`$ at the two roles. `ShortTests` consists of the three integer comparisons for modulus, separation and strict deletion, and the [cap](NTL157/ShortRate.lean) divided by $`M`$ at most $`\tau^2/(432\cdot441)`$. The proof chooses the common-label test when all three labels agree. The same labels give the required equal primes by `Ready.periods`. Every such code is covered, and the summed allowance is at most $`\tau^2/432`$.
2. Omit $`b>J_t`$ if $`b\le B_t`$ or $`D|i|\le L_W`$. Section 5 pays for these codes. The thin test includes equality. A middle code also passing the thin test is charged only once.
3. For the rest, take the far interval $`[l_f,h_f]`$ on the positive ray and the near interval $`[l_e,h_e]`$ on the chosen sign. With $`H=\lfloor L_W/D\rfloor+1`$, intersect

   ```math
   \begin{aligned}
   \max(H,J_t+1,B_t+1,l_f)&\le b\le\min(L_W,h_f),
   \\ \max(H,l_e)&\le |i|\le\min(L_W,h_e)
   \end{aligned}
   ```

   with $`|i|\le b`$ and the coprimality test. The extra $`b\ge H`$ follows from $`|i|\ge H`$. Restore the sign after clipping.

[ShiftRect](NTL157/ShiftRect.lean) and [RunSlice](NTL157/RunSlice.lean) prove the membership equivalence. [RunActual](NTL157/RunActual.lean) proves that each resulting code is actual, has the prescribed roles and weight, and determines its two intervals and sign. [RunFind](NTL157/RunFind.lean) gives the converse for every long code. Retain only nonempty rectangles after clipping and sieving. Thus there are at most $`K=2u^2`$ tiles per displacement, with no factor for the number of phases or the number of directions in a rule test.

## 4. The primitive height restriction and the budget

The high risk in `Board` has the **discount** needed by the geometric estimate. Bounding the sum over every high pair would impose an extra condition that the manuscript does not supply. Write $`d`$ for the primitive direction of a code. For every tiled code,
```math
 (B_t+1)\|d\|_\infty\le b\|W\|_\infty\le n.
```
Thus a tile is paid by the sum over high primitive directions with $`\|d\|_\infty\le n/(B_t+1)`$, taking the cutoff separately at each ordered role pair. [HeightBudget](NTL157/HeightBudget.lean) proves the direction sum equals the sum on its disjoint union of codes. It also proves `heightRisk_powers`. If $`n^{\lambda_t}\le B_t+1`$, the restricted sum is at most the manuscript's sum with $`\|d\|_\infty\le n^{1-\lambda_t}`$. The exponent can depend on the pivot. No reverse implication is used. The fact that the manuscript gives a symmetric cutoff makes the choice of orientation immaterial for this application.

Set $`E_t=2QA_t`$ and $`N=2L_W`$. Write $`r_t=A_t\max(p_jk_j,p_{j'}k_{j'})`$ for $`t=(j,j')`$. The rule uses this radius and the actual phase coefficients from the role triple. For the [rule comparison](NTL157/ShiftRule.lean) see [SHIFTS.md](SHIFTS.md). In addition to the tests of Sections 1 and 3, require $`D_0,A_t,Q>0`$, $`j\mid Q`$ for $`1\le j\le D_0`$, $`0<\eta\le1`$, $`T>0`$, the rule checks and
```math
 64E_t D\le\eta(B_t+1),\qquad
 64\le\eta D_0,\qquad
 \eta K\le10^{-16},\qquad
 441\cdot15/T\le\tau^2/432.
```
A nonempty tile gives $`B_t < L_W`$. Hence $`E_t\le L_W`$ and
$`64 E_t\le\eta H`$ by $`L_W\le D(\lfloor L_W/D\rfloor+1)`$. The enlarged indices fit inside $`N`$. The kernel displacement test follows from
$`2\cdot2001r_t\le E_t\max(2001p_jk_j,2001p_{j'}k_{j'})`$.
The near width is divisible by 2001. These are the remaining local tests of [RunFits](NTL157/RunFits.lean). [RunGlue](NTL157/RunGlue.lean) identifies the two roles, masses and phases. [TilesPack](NTL157/TilesPack.lean) reindexes this family into one batch. Multiple tiles share a rule, so only $`441`$ rule fees occur.

For the budget, [TilingBudget](NTL157/TilingBudget.lean) gives the exact identity
```math
 \mathrm{budget}
 =\sum_{c\ \mathrm{tiled}}w_c+
    \sum_{\mathrm{tiles}\ j} w_j\eta N_j^2.
```
Here $`w_c`$ is the product of the two original masses and $`w_j`$ its constant value on tile $`j`$. Each is at most $`81/n^2`$. With $`\mathcal H_n=\sum_{h=1}^n1/h`$, there are at most $`8h`$ displacements of height $`h`$, including all nonprimitive multiples and both signs. Therefore
```math
 \sum_W L_W^2\le8n^2\mathcal H_n,\qquad
 \sum_j w_j\eta N_j^2
 \le2592\eta K\mathcal H_n\le10368\eta K\log n\le\delta,
 \qquad\delta=\gamma\log n/16.
```
[ThinHeight](NTL157/ThinHeight.lean) and [Padding](NTL157/Padding.lean) prove these estimates. The first sum in the identity is at most $`R_{\rm high}^{\rm cut}(x)`$ by disjointness and the primitive height argument. This leaves the required second margin, since
```math
 \mathrm{budget}+\delta
 \le R_{\rm high}^{\rm cut}(x)+2\delta
 \le (\alpha_x-5\gamma/8)\log n - R_{\rm low}(x).
```
This is [Tiled.fits](NTL157/RangeTiled.lean).

## 5. The omitted mass pays the entire remainder

For one pivot, write $`I`$ for the omitted set in Section 3. First charge the middle range. At fixed $`b`$ there are at most $`2b`$ numerator choices and at most $`9(n/b)^2`$ displacement choices for any nonempty fiber. Multiply by $`81/n^2`$ for a bound of $`1458/b`$. Each doubling of the lower endpoint contributes at most one harmonic unit. Summing separately over $`t`$ gives
```math
 \sum_{\rm middle} w_c\le
 1458\sum_t(1+\lfloor\log_2\lfloor B_t/J_t\rfloor\rfloor)
 \le441\cdot1458\,\frac{\log n}{10^{46}} .
```
Take the integer logarithm of zero to be zero here. For the last inequality let $`L=\log n`$. A dyadic exponent $`k`$ in this bound satisfies $`2^k\le L^{66}`$. Hence $`k\le132\log L`$ using $`\log 2\ge1/2`$. Applying $`\log s\le s-1`$ to $`s=L/10^{49}`$ and to $`s=10`$ yields $`k+1\le L/10^{46}`$ for $`L\ge10^{100}`$. See [Middle](NTL157/Middle.lean) and [MiddleLog](NTL157/MiddleLog.lean).

For the thin range outside the middle, **sum by displacement before considering roles**. There are at most $`L_W`$ denominators and $`2\lfloor L_W/D\rfloor`$ nonzero signed numerators. The height sum in Section 4 gives
```math
 \sum_{\rm thin\ outside\ middle} w_c\le1296\,\mathcal H_n/D .
```
This avoids paying 441 times for the thin test. See [Thin](NTL157/Thin.lean) and [RangeCut](NTL157/RangeCut.lean).

Every omitted code has $`b>8`$. For all other codes the price is zero on skipped groups or bounded by the corresponding tile contribution at each signed tick and phase. This uses the signed kernel identity, the nonnegative prices and disjointness in [Tiling](NTL157/Tiling.lean). Thus the sufficient test in Section 4 of [LIFTS.md](LIFTS.md) gives $`T_x^*\le11\sum_{c\in I}w_c`$ for the remaining expectation. By [RangeScale](NTL157/RangeScale.lean) and [RangeBoard](NTL157/RangeBoard.lean),
```math
 \frac{T_x^*}{\delta}
 \le\frac{11}{\gamma/16}
 \left(\frac{441\cdot1458}{10^{46}}+\frac{1296\cdot4}{10^{46}}\right)
 \le\frac{\tau^2}{864},\qquad
 \sum_x w_x\,T_x^*/\delta\le \frac{\tau^2 n}{96}.
```
The final step uses $`\sum_x w_x\le9n`$ on the original board. The proof of [checked](NTL157/RangeTarget.lean) now supplies the hypotheses of `target_of_labels`. [RunTiled](NTL157/RunTiled.lean) and [PatchTarget](NTL157/PatchTarget.lean) supply the two batches for that proof.

## 6. Matching the exponents in the manuscript

The entry point [target_of_discount](NTL157/DiscountTarget.lean) takes the Part A inequality
```math
 R_{\rm low}(x)
 +R_{\rm high}\big(x;\ h\le n^{1-\lambda_{v;ij}}\big)
 \le(\alpha_v-7\gamma/8)\log n,\qquad
 \lambda_{v;ij}=\frac{\mathrm{discount}(v,i,j)}{6\cdot10^{12}},
```
where $`v`$ is the pivot role. The table indices are supplied by the role map. This version asks for $`n^{\lambda_{v;ij}}\le B_t+1`$ for all triples and uses Section 4 to recover `Board`. It connects the table exponent directly to the finite tiling. The choice of the map, the bounds for the geometric sums and the table verification remain separate obligations.

[RoleCases](NTL157/RoleCases.lean) proves the two arithmetic splits below in integer units of $`1/(6\cdot10^{12})`$. Write $`d=\min(w_i,w_j)`$ and $`w=w_v`$.

* For equal predecessor labels, $`\lambda=\min(w,d)`$ if all three labels coincide, and $`2\lambda=d`$ otherwise. For different predecessor labels, $`3\lambda=d`$ or $`2\lambda=\min(w,d)`$.
* With three equal labels, $`\lambda=d`$ or $`\lambda=w < d\le2w`$. In the remaining cases, $`2\lambda=d`$ or the predecessor labels differ and $`2\lambda < d\le3\lambda`$, $`w\le2\lambda`$.

These statements follow by expanding [the table discount](NTL157/Table.lean). In the common group the table gives $`2w_i\le3w_v`$, which is stronger than the ratio needed here. In the different-label case use the maximum of $`d/3`$ and $`\min(w,d)/2`$. The first split selects the short cap. The second selects the wide, common, simple and mixed tests, respectively.

### Scale calculation outside Lean

Here is a feasibility check for the new inequalities. It assumes the manuscript's asymptotic windows, fixed $`u`$ and sufficiently large primes. Its limit arguments are **not yet formalized**. Put $`L=\log n`$, $`t_0=n^\lambda`$ and take
```math
 J=\lfloor t_0/L^{32}\rfloor,\quad B=\lfloor t_0 L^{32}\rfloor,\quad
 A=\lceil t_0 L^8\rceil,\quad D=\lfloor L\rfloor .
```
The positive exponents ensure $`J\ge8`$ eventually. For $`L\ge10^{100}`$ the two floor inequalities then imply $`B\le JL^{66}`$ by [run_cuts](NTL157/RunScale.lean). Also $`t_0\le B+1`$. Putting the denominator equal to the upper cutoff into the middle range removes a boundary convention from the tiling.

Choose $`\eta=10^{-17}/(1+u)^2`$, $`D_0=\lceil64/\eta\rceil`$, $`Q=D_0!`$ and $`T=10^{31}`$. These fixed parameters meet the padding, divisor, sieve and fee comparisons. With $`E=2QA`$, the ratio $`64ED/(\eta(B+1))`$ is $`O(Q/(\eta L^{23}))`$. In particular the factorial is held fixed before sending $`n`$ to infinity. No evaluation of this factorial is needed for the asymptotic calculation.

Write $`\rho=\max(p_i k_i,p_j k_j)/M\sim n^{-d}`$ and $`R_v=V/(2001M)\sim n^{-w}`$, with $`V`$ the pivot radius. The short cap divided by $`M`$ tends to zero using the powers $`J^2\rho`$, $`J^3\rho`$ or $`J^2(\rho+R_v)`$ from the first split, together with the mesh bound on $`M`$. In the three-equal case use $`J(\rho+R_v)\to0`$ for strict deletion. For the shift rules $`r=AM\rho`$ is integral.

* If $`\lambda=d`$, then $`2r/M\to\infty`$.
* In the other three-equal case take $`R=\lceil2001M/(QA)\rceil`$. Then $`RT/V\to0`$ and $`QV/(2\cdot2001r)=O(Q/L^8)`$, using $`d\le 2w`$.
* For $`2\lambda=d`$ with a nonzero label difference, $`A(2r)/M\sim2L^{16}`$.
* In the mixed case $`A^2(2r)/M`$ grows at least on the scale $`L^{24}`$ and $`A^2V/(2001M(\lfloor\log_2(2A)\rfloor+2))`$ at least on the scale $`L^{15}`$. The inequalities $`d\le3\lambda`$ and $`w\le2\lambda`$ give the two bounds. Also $`QA\le2001r`$ eventually since $`M\rho\to\infty`$.

The remaining unit and size tests use the primality and growth of $`M`$ and the bounded labels. These choices give a sufficient family of scales conditional on the window and grid construction. They make no practical claim about the size of $`n`$.

## 7. Scope and reproducibility

[README.md](README.md) gives the Lean rebuild instructions. Run `python -E -B -S check_ranges.py` in the project root for the [independent checks](check_ranges.py). The script uses exact integers and fractions. It checks the following.

* A synthetic signed kernel example has 2,808 pairs, 34 tiles and 12 draws.
* Direct enumeration at four pivots on boards of side 47 to 51 yields 10,758 short, 2,012 omitted and 2,309 long codes. Exactly 1,231 nonempty tiles reproduce all long codes with the correct roles, masses and signs. The height cutoff includes 10,022 of the 15,079 codes. All long codes are among them. These examples use small cutoffs to make each branch visible.
* The arithmetic envelope has 28,392 codes, with all 441 ordered role pairs in the middle test. Exact fractions check both final scalar budgets.
* A separate calculation using the 21 literal widths checks all 9,261 triples. The predicted shift cases comprise 205 wide, 56 common, 6,900 simple and 2,100 mixed triples. These are exponent classifications. They do not verify the scale inequalities for actual primes.

The original correction package is unchanged. The later [pixel reduction](NTL157/TuneTransfer.lean) leaves the concrete table and partition, the continuous chord bounds and the geometric angular estimate of Part B to be supplied. The full angular computation remains external. None of the small checks replaces it.
