# A common quadratic lift removes the local pair hypotheses

Local Lean checkpoint of 27 December 2026 for the corrected $`1.57802`$ design. The new theorem [GridLine.target_of_labels](NTL157/LabelTarget.lean) is conditional on an eventual family of labeled boards. It proves all the individual high-line group comparisons from the data of a board. A sufficient condition for the remaining aggregate estimate uses a deterministic cover and the original weight of omitted pairs. Neither that cover for the corrected table nor the full numerical theorem is proved here.

Read [EXCEPTIONS.md](EXCEPTIONS.md) for the predecessor codes, mesh inequalities and the generic proxy theorem. This note constructs the proxy and discharges its local tests.

## 1. One polynomial on all sites

Write $`G=2001M`$. Denote the product of the distinct label primes by $`P_*`$. Draw a phase $`\theta\in\mathbb F_M`$ and, independently, one uniform anisotropic homogeneous quadratic form $`Q_p`$ for each label prime $`p`$. Use the Chinese remainder theorem on **each of the three coefficients** to make a polynomial $`Q`$ modulo $`P_*`$. Evaluate this polynomial at every site. For every label prime and every site $`Y`$ we have
```math
 Q(Y)\bmod p=Q_p(Y\bmod p).
```
This identity also holds when $`Y`$ uses another label in its own pass test. A site's own projected test is unchanged. The extra coordinates provide a consistent representation for calculations at a different prime.

[LabelCRTForm](NTL157/LabelCRTForm.lean) proves the projection and splits the product of forms into the chosen component and the remaining components. If a role prime divides $`P_*`$, primality gives a matching factor. Several roles can use the same factor. [phase_of_crt](NTL157/LabelCRT.lean) obtains the phase split and the all-site form condition from the product experiment. The general [Ready](NTL157/LabelReady.lean) interface only requires this factorization for each role separately. No joint independence across the role groups is needed for the estimates.

The layout uses labels from 1 to 9. Equal labels correspond exactly to equal primes. Use the parameters of [ScaleProfile](NTL157/ScaleProfile.lean) and assume $`n^{12}\le M`$. For every role of prime $`p`$ with radius $`2001 p k_r`$, assume $`M\le p^2 k_r`$ and $`1\le p\varepsilon^2`$. The common scale $`U`$ obeys $`2049\le U^{12}\varepsilon^2`$ with $`\varepsilon=10^{-46}`$. These inequalities imply $`U\ge2`$ and $`p\ge10^{92}`$. The additional $`\log n\ge10^{46}`$ cutoff enters the final payment. None of these coarse thresholds is intended to predict the achievable board size.

## 2. Shared predecessor prime, arbitrary pivot prime

Fix a pivot $`Z`$ and a code $`(b,i,W)`$ with sites $`Z+iW,Z+bW`$. Their roles $`r,s`$ use a common prime $`p`$ and may have different widths. Let $`c_0,c_r,c_s`$ be the labels. The pivot intercept has integer representative $`u`$ modulo $`GP_*`$ and signed tick $`z`$ on the pivot window. For label $`c`$ let
```math
 T_c=u+M(c_0^2-c^2)
   +2001p[p^{-1}(c_0-c)\theta]_M,\qquad F=bT_{c_r}-iT_{c_s}.
```
Brackets select the least nonnegative representative. Write
```math
 \begin{aligned}
 k&=b-i,\qquad m=b(c_0-c_r)-i(c_0-c_s),
 \\ \Phi&=kz+M[b(c_0^2-c_r^2)-i(c_0^2-c_s^2)]+2001m[\theta]_M,
 \\ v&=(F-\Phi)/G,\qquad \ell=ib(b-i).
 \end{aligned}
```
Here $`u\equiv z\bmod G`$ and $`2001p[p^{-1}h]_M\equiv2001[h]_M\bmod G`$, so $`v`$ is integral. Its inputs are the intercept, signed tick, phase, prime, labels and coefficients. In particular it is constant throughout the displacement group for a fixed intercept and phase. It does not use any form coordinate.

The two integer mesh offsets modulo $`Gp`$ are
```math
 X=T_{c_r}-G[Q_p(Z+iW)-Q_p(Z)]_p,\qquad
 Y=T_{c_s}-G[Q_p(Z+bW)-Q_p(Z)]_p .
```
Any integer representatives of the bracketed residues work. Expanding $`Q_p(Z+tW)`$ cancels the constant and linear terms in
```math
 i(Q_p(Z+bW)-Q_p(Z))-b(Q_p(Z+iW)-Q_p(Z))
    =ib(b-i)Q_p(W).
```
Thus
```math
 bX-iY\equiv \Phi+Gv+G\ell[Q_p(W)]_p\pmod{Gp}.
```
The sign is positive with the near site first. The pivot contribution in this calculation uses its projection to $`p`$ even when its own label prime differs. Replacing the argument in the periodic kernel gives, for $`R=b(2001p k_r)`$ and $`S=|i|(2001p k_s)`$,
```math
 A_{(b,i,W)}\le w_{(b,i,W)}
 \left[D_{pG}\!\left(R,S;\Phi+Gv+G\ell[Q_p(W)]_p\right)+4/n^8\right].
```
[MeshLiftTick](NTL157/MeshLiftTick.lean) supplies the fixed term. [MeshLift](NTL157/MeshLift.lean) proves the modular identity and periodic kernel equality. [AtlasLift](NTL157/AtlasLift.lean) and [AtlasLiftBox](NTL157/AtlasLiftBox.lean) apply it to the actual board. Consequently [shared_local](NTL157/LabelShared.lean) can use the integer lift $`v`$ in the positive-excess estimate of [ProxyShared](NTL157/ProxyShared.lean). The form selected for that estimate remains uniform after freezing the other coordinates.

## 3. Every group has a prescribed price

In the general case let $`R=b(2001p_r k_r)`$, $`S=|i|(2001p_s k_s)`$ and let $`V`$ be the pivot radius. Call a group active if
```math
 M\nmid m\qquad\text{or}\qquad
 (k\ne0,\ |k|\le R+S,\ G\le R+S+|k|V).
```
A group is covered when some entry of the supplied short batch meets the label, prime, cutoff and radius conditions of [ShortRange](NTL157/AtlasRawZero.lean) or [CommonRange](NTL157/AtlasRawZeroCommon.lean).

Use the following kernel on every original group, with no test involving a draw or an exceptional displacement:
```math
 K_j(z,\theta)=
 \begin{cases}
 0 & \text{if covered, or if the two predecessor labels agree and the group is inactive},
 \\ D_G(R,S;\Phi) & \text{otherwise}.
 \end{cases}
```
The [price](NTL157/LabelPrice.lean) is $`K_j`$ times the sum of the original pair weights over the entire group. This dominates the price with just the retained weights because all terms are nonnegative.

* A covered group has zero contribution on clear samples after the arithmetic exclusions of [EXCEPTIONS.md](EXCEPTIONS.md). The proof uses the corresponding short support theorem.
* If the predecessor labels differ and the group is uncovered, use [cross_test](NTL157/ProxyPhase.lean). No activity condition is required for this case.
* For a shared label different from the pivot, $`m=k(c_0-c_r)\ne0`$. The bounds $`|m|\le16b<16n\le M`$ give activity. For all equal labels, $`0 < k\le b+|i|\le R+S`$. Inactivity therefore forces $`R+S+|k|V < G`$. If both sites passed, the difference of their ticks would have magnitude at most $`R+S`$ and would be congruent to $`kz+Gq`$ modulo $`Gp`$, where $`q`$ is the quadratic difference. The retained-vector exclusions and anisotropy give $`p\nmid q`$. The magnitude of $`G(q-pt)`$ is at least $`G`$ for every integer $`t`$, contradicting the strict inequality. This deletes the inactive case before averaging and does not charge the short-batch allowance. See [ProxyActive](NTL157/ProxyActive.lean), [ProxyActiveGap](NTL157/ProxyActiveGap.lean) and [ProxyActiveZero](NTL157/ProxyActiveZero.lean).
* The shared active case follows from Section 2 and the actual box estimate.

These cases prove [every_group](NTL157/LabelLocal.lean). The input to [target_of_labels](NTL157/LabelTarget.lean) no longer asks for any individual group inequality.

## 4. A deterministic cover and the weight of the omitted ranges

For pivot $`x`$, let $`C_x`$ be all original predecessor codes and $`w_c`$ the product of the original masses in a code. The new aggregate remainder is
```math
 T_x^*=\frac{1}{2V_xM}\sum_{z=-V_x}^{V_x-1}\sum_{\theta\in\mathbb F_M}
 \left[\sum_{c\in C_x} w_c K_{j(c)}(z,\theta)-\mathrm{cost}_x(z,\theta)\right]_+.
```
This includes every original group and drops the clear indicator. [LabelWeight](NTL157/LabelWeight.lean) and [LabelTail](NTL157/LabelTail.lean) prove that it dominates the remainder in the proxy theorem. For the supplied label data and short and shift batches, it now suffices to verify the baseline, batch checks, margins and allowances in [EXCEPTIONS.md](EXCEPTIONS.md), together with
```math
 \sum_x w_x \frac{T_x^*}{\delta}\le\frac{\tau^2 n}{96},\qquad
 \tau=\frac1{500000000000},\qquad \delta=\frac{\log n}{32\cdot 10^9}.
```
Here $`w_x`$ denotes the mass of the single pivot. This is the final field of the [Checked](NTL157/LabelTarget.lean) structure. The estimate contains no membership test based on an expectation and no sum over forms.

**Optional sufficient test without averaging over phase.** Choose a set $`I_x\subseteq C_x`$ of pairs to omit from the long-domain cover. Require the following.

1. Each omitted code has $`b>8`$ or belongs to a covered group.
2. The shifted domains dominate the sum over $`C_x\setminus I_x`$ for every signed tick and phase.
3. The preceding weighted inequality holds with $`T_x^*`$ replaced by $`11\sum_{c\in I_x}w_c`$.

To prove sufficiency, bound the positive part pointwise by the sum of the omitted terms, which are nonnegative. For a covered or inactive shared group the term vanishes by definition. Otherwise a shared group is active. For distinct labels and $`b>8`$, the frequency is nonzero modulo $`M`$ by the reduced-coefficient argument in Section 4 of [EXCEPTIONS.md](EXCEPTIONS.md). Thus every omitted nonzero term is active. Since $`2001\mid R`$, [Partner.joint_mean](NTL157/PartnerJoint.lean) bounds the joint average of each such kernel by 11. Linearity now gives $`T_x^*\le11\sum_{c\in I_x}w_c`$. [LabelRange](NTL157/LabelRange.lean) and [LabelDomains](NTL157/LabelDomains.lean) prove this including the signed and equal-distance cases.

[RANGES.md](RANGES.md) now proves all three conditions from a partition, arithmetical tests and a board estimate with the primitive height restriction. The factor 11 is a sufficient bound. The aggregate test is still available for other choices.

## 5. Scope and verification

It remains to build the grid, scales and draws for the corrected family, verify the table and geometry interfaces and instantiate the per-role inequalities. [PatchTarget](NTL157/PatchTarget.lean) constructs both batches internally. The label construction lemmas provide the local algebra once the data are supplied. They do not imply the existence of those data for every sufficiently large $`n`$.

Follow [README.md](README.md) for a Lean rebuild. Run `python -E -B -S check_lifts.py` for [independent integer checks](check_lifts.py). The test uses $`M=11`$, primes 3 and 5 and all 240 pairs of anisotropic forms over these fields. It compares 253,440 congruences starting from the original offsets and 9,504 kernel values by two methods, including 1,716 positive values. Reversing the quadratic sign changes 70,400 congruences and omitting the carry changes 69,840. The checks cover equal and different pivot labels. Some signed steps are outside the canonical order by design because the algebraic identity itself does not require that order. The small primes exercise the identity only. They do not satisfy the asymptotic scale conditions.
