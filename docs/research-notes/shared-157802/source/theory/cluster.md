# Filtering regions with different band widths and a shared modulus

[Current filtering argument](../../FILTER_LEMMA.md) · [Audit and dependencies](../../AUDIT.md) · [Extension to larger exponents](shared.md) · [Japanese original](cluster_ja.md)

**Historical draft, 24 December 2026.** This argument assumes $`\max_c a_c<1/3`$. The proposed $`1.57802`$ bound uses larger exponents. The [extension](shared.md) retains the discount formula and the estimates in Sections 3 and 4 below, and replaces the estimates that require the earlier restriction.

We combine the [single-modulus construction with varying widths](layers.md) and the construction with several moduli in [Sections 2–7 of the earlier paper](layered.tex#L65-L251). Numbered equations without a letter prefix refer to that paper. A region using a given modulus can now occupy just part of any layer, and we can still compute its discounts relative to the other moduli. We can specify the processing order, the grouping by modulus and the band widths independently.

## 1. Criterion

Partition the board into finitely many regions. Assign each region $`x`$ a modulus label $`C_x`$ and a width exponent $`w_x`$. For the labels $`c=1,\ldots,q`$, take distinct odd primes $`p_c\asymp n^{a_c}`$. Assume $`0 < w_x\le a_{C_x}`$ and $`a=\max_c a_c<1/3`$. Retain the earlier assumptions of a piecewise constant density and uniformly bounded polygonal complexity, as well as the same line capacity condition.

For a pivot in region $`v`$, let $`x,y`$ be the regions of its two predecessors and put $`d=\min(w_x,w_y)`$. The following coefficients apply.

```math
 e_v=a_{C_v}+w_v,\qquad
 \lambda_{v;xy}=
 \begin{cases}
 \max\{d/2,\min(w_v,d)\} & C_x=C_y=C_v,
 \\ d/2 & C_x=C_y\ne C_v,
 \\ \max\{d/3,\min(w_v,d)/2\} & C_x\ne C_y .
 \end{cases}
```

With the [chord integrals and inner product of the earlier paper](layered.tex#L65-L87), require uniform slack at all pivots of positive density in

```math
 e_v+\sum_{x,y}(1+\eta-\lambda_{v;xy})\langle J_x,J_y\rangle<1
```

for a sufficiently small fixed $`\eta>0`$. The same mass bound follows, namely $`\liminf F(n)/n\ge\int g`$ for the input density $`g`$, where $`F(n)`$ is the maximum number of sites with no three collinear on the $`n\times n`$ grid. In the last case of the discount formula, the pivot may share its modulus with one predecessor but use a wider band. Sharing that modulus alone does not justify taking the discount to be $`d/2`$.

## 2. Construction and averages over high directions

Use the [construction in Lemma 1](layered.tex#L98-L133) with a common $`W`$ and with $`\Theta_c=c\Theta+r_c`$, $`r_c=c^2/(2(q+1)^3+1)`$ and $`Q_c`$ shared by all regions with label $`c`$. The test for retaining a site $`z`$ in region $`x`$ is

```math
 \lVert W(z)-\Theta_{C_x}-Q_{C_x}(z)\rVert_{p_{C_x}}\le R_x=n^{-w_x}.
```

Here $`\lVert t\rVert_p`$ is the distance from $`t`$ to $`p\mathbb Z`$. A retained site carries mass $`O(n^{e_x-1})`$. The phases of two distinct sites are independent and uniform even for fixed $`\Theta`$, so the total mass in each region has variance $`O(n^{2a})`$. Conditional on retaining a specified pivot $`z`$ in region $`v`$, the variable $`\vartheta=\Theta\bmod 1`$ is uniform and independent of the residual $`s`$, the representative of $`W(z)-\Theta_{C_v}`$ modulo one in $`[-R_v,R_v]`$. This residual is uniform on that interval. Conditioning further on $`W(z),\Theta`$ makes the slopes $`D\cdot V`$ in distinct unoriented primitive directions pairwise independent.

Take $`a<\kappa<1-2a`$. For directions of height $`h\le n^\kappa`$, the variance of the mass on a fixed part of the line excluding the pivot is $`O(n^{2a-1}\log(n)/h)`$ as in [(1)](layered.tex#L136-L148). Compute it within each region and use Cauchy–Schwarz to combine the fixed number of regions.

For larger heights, at most two sites in any block of $`\lfloor c_0 n^{w_x}\rfloor`$ consecutive sites pass the test for region $`x`$, with $`c_0>0`$ a sufficiently small fixed constant. Indeed, if three pass, write their displacements from the first as $`giD,gbD`$, where $`0 < i < b`$ and $`(i,b)=1`$. Then $`gb < p_{C_x}`$ and $`2bR_x<1`$. The integer $`g^2ib(b-i)Q_{C_x}(D)`$ is nonzero modulo $`p_{C_x}`$, contradicting the [three-phase identity](layered.tex#L150-L156). Thus the total mass on a line in such a direction is $`O(n^{2a-1}+n^a/h)=o(1)`$. Below we show that the sum of conditional mean risks over high directions averages to $`O(\log n)`$ over the pivot phase. The sum of conditional variances therefore averages to $`o(\log n)`$. As in the earlier paper, it suffices to estimate the conditional means.

Write the displacements of two predecessors along a primitive direction $`D`$ as $`giD,gbD`$, with $`0<|i|\le b`$, $`i\ne b`$, $`(i,b)=1`$, and set $`k=b-i>0`$. The original pair weight summed over directions still satisfies $`M_{ibg}\ll(bg)^{-2}`$ by [(2)](layered.tex#L158-L162).

When $`C_x=C_y=c`$, the upper bound on residue counts in [(3)](layered.tex#L165-L182) applies unchanged with $`p=p_c=O(n^a)`$. The conditional expected product of the multipliers is at most $`1+p/(2bR_x)`$. Hence terms with $`p\mid gibk`$ cost $`O(1+(pR_x)^{-1})=O(1)`$ in total, as before. For the remaining terms include residue zero in the upper bound. The right side of [(4)](layered.tex#L184-L193) then applies to different widths as well. Let $`D_{ib}`$ be the density obtained by convolving on the unit circle the periodizations of the uniform interval densities with half-widths $`bR_x`$ and $`|i|R_y`$. The bound is

```math
 \frac p{p-1}\left(M_{ibg}+O\left(\frac{\omega_n}{(bg)^2}\right)\right)
 D_{ib}\big(k(W(z)-\Theta_c)\big),\qquad \omega_n=o(1).
```

Averaging over integer lifts acts independently in the two coordinates, so the widths can differ.

When $`C_x\ne C_y`$, provided $`p_{C_x}\nmid gi`$ and $`p_{C_y}\nmid gb`$, the exact conditional expected multiplier product is $`D_{ib}(kW(z)-b\Theta_{C_x}+i\Theta_{C_y})`$ by [(5)](layered.tex#L199-L205).

## 3. Triples with more than one modulus

Assume the labels $`C_v,C_x,C_y`$ are not all equal. The argument of the convolution above, modulo one, is

```math
 m\vartheta+r+ks,\qquad
 m=kC_v-bC_x+iC_y,\qquad r=kr_{C_v}-br_{C_x}+ir_{C_y}.
```

If $`m=0`$, the three labels are distinct and coprimality gives $`b\le q`$. In that case $`r`$ is not an integer, so the three sites cannot all pass for sufficiently large $`n`$. If $`m\ne0`$, the three linear forms in the [earlier argument](layered.tex#L207-L218) have determinant $`\pm gm`$. Thus the expected product conditional only on retaining the pivot is exactly one. For distinct predecessor moduli the excluded divisibilities again contribute $`o(1)`$. The range $`|i|<\zeta b`$ and the transition band $`n^{\lambda-\xi}\le b\le n^{\lambda+\xi}`$ therefore have total expected cost $`O(1+(\xi+\zeta)\log n)`$, where $`\lambda=\lambda_{v;xy}`$ and $`\xi,\zeta>0`$ are small fixed constants.

Put $`J=\lfloor n^{\lambda-\xi}\rfloor`$ and $`R_*=n^{-d}`$. If both predecessors pass for some $`b\le J`$, the displayed argument must lie within $`2JR_*`$ of an integer. When $`C_x=C_y\ne C_v`$, counting only $`k`$ gives probability $`O(J^2R_*)`$. When $`C_x\ne C_y`$, counting $`(i,b)`$ gives $`O(J^3R_*)`$. Alternatively, count $`m`$ and $`r\bmod 1`$ and enlarge the interval to account for $`ks`$. This gives $`O_q(J^2(R_*+R_v))`$. Taking the better bound gives probability $`o(1)`$.

For large coefficients, take $`B\le b<2B`$, $`B\ge n^{\lambda+\xi}`$ and $`|i|\ge\zeta b`$. Apply the [Parseval estimates for large coefficients](layered.tex#L222-L246). If $`\lambda=d/2`$, there are $`O_q(B)`$ choices of $`(i,b)`$ for each $`m`$. The divisor bound for the frequency $`m\ell`$ gives a mean square of order at most $`n^{o(1)}/(B^2R_*)`$ for the difference between the weighted multiplier sum in a block and its constant term.

If $`\lambda < d/2`$, then $`C_x\ne C_y`$. Thus $`(m,k)`$ determines $`(i,b)`$ even when $`C_v`$ equals one of the two predecessor labels. For fixed $`m,\ell`$ with $`\ell\ne0`$, the frequencies $`\ell k`$ are distinct. The second mean-square bound from the same argument applies unchanged and is

```math
 \ll n^{o(1)}B^{-2}\left((BR_*)^{-1}+R_v^{-1}\right).
```

Both bounds are $`O(n^{-2\xi+o(1)})`$.

## 4. Triples with one modulus

Only the distribution of $`s`$ remains. Outside the exceptional divisibilities, the integer relation among the three sites requires

```math
 bR_x+|i|R_y+kR_v\ge1.
```

When this holds, the average of $`D_{ib}(ks)`$ over $`s`$ is the value at zero of the periodic convolution of the three uniform intervals with these half-widths. At least one half-width is at least $`1/3`$, so the average is $`O(1)`$. This suffices for the exceptional ranges and the transition band. If $`w_v\ge d/2`$ and $`b < n^{\lambda-\xi}`$, the necessary inequality fails. If $`w_v < d/2`$, summing the probability of $`\lVert ks\rVert_1\le2JR_*`$ over $`1\le k\le2J`$ gives $`O(J^2R_*+JR_*\log(2J)/R_v)=o(1)`$.

For large coefficients and $`w_v\ge d`$, we have $`D_{ib}\le1+1/(2\zeta bR_*)=1+o(1)`$. If $`w_v < d`$, we have $`bR_v\ge n^\xi`$ and $`b^2R_*\ge n^{2\xi}`$. As in [(M9) of the single-modulus note](layers.md#5-large-coefficients-and-averaging-over-the-pivot-interval), take any arithmetic progression $`\mathcal P`$ of indices $`i`$ of one sign with $`\zeta b\le|i|\le b`$. Then

```math
 \mathbb E_s\left|\sum_{i\in\mathcal P}(D_{ib}(ks)-1)\right|
 \ll_\zeta (\log n)^2\left(\frac1{bR_*}+\frac1{R_v}\right)+o(1).
```

For a nonzero frequency $`\ell`$ and common difference $`q'`$, partial sums of the phases are $`O(\min(b,\lVert q'\ell(s+c)\rVert_1^{-1}))`$, with average $`O(\log n(1+1/(|\ell|R_v)))`$. Here $`\lVert\cdot\rVert_1`$ denotes distance to the nearest integer. Write $`\operatorname{sinc}(u)=\sin(2\pi u)/(2\pi u)`$ with value one at zero. If $`|\ell|bR_y\le1`$, the total variation of $`\operatorname{sinc}(i\ell R_y)`$ is $`O(1)`$, so summation by parts applies. Otherwise split the sine into two exponentials, take $`c=\pm R_y`$ and sum by parts with $`1/i`$. Including the factor $`\operatorname{sinc}(b\ell R_x)`$ gives the bound $`\min(1,(|\ell|bR_*)^{-1})`$ up to a constant depending on $`\zeta`$. Sum over $`1\le|\ell|\le n^5`$. The two sine factors bound the Fourier tail for each $`i`$ by $`O_\zeta((b^2R_xR_y n^5)^{-1})`$.

For each $`D`$ the weight is constant on a bounded number of intervals in $`i`$. Möbius inversion for $`(i,b)=1`$ and the exclusions $`p\nmid i(b-i)`$ reduce the sum to a signed combination of $`n^{o(1)}`$ progressions. The numerator error in the earlier residue bound is also independent of $`i`$. There are $`O((n/(bg))^2)`$ directions, and each pair has weight $`O(n^{-2})`$. Thus at fixed $`b,g`$ the mean absolute error is

```math
 \frac{n^{o(1)}}{(bg)^2}\left(\frac1{bR_*}+\frac1{R_v}+o(1)\right)
 =o\left(\frac{b}{(bg)^2}\right).
```

The sum is $`o(\log n)`$. The remaining constant term is bounded above by the original weight sum plus $`O((1/p+\omega_n)\log n)`$.

## 5. Passing to the sweep

For each pair take $`0 < s_{v;xy}<\lambda_{v;xy}`$. Directions of height greater than $`n^{1-s_{v;xy}}`$ have $`b\le n^{s_{v;xy}}`$. Combine the estimates above with the [discretization in Section 2](layered.tex#L65-L87), taking $`s_{v;xy}=\lambda_{v;xy}-\eta`$ and reducing $`\eta`$ further if necessary. For the range of exponents in this historical argument, [pruning low directions](layered.tex#L248-L251) still works with $`e=2a`$. Line masses in high directions are small by Section 2 above. With the finitely many costs $`e_v`$, substitute $`\alpha_v=1-e_v>0`$ into the [sweep lemma](layered.tex#L253-L340) to obtain the claim.
