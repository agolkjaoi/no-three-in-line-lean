# Reducing collinear pairs with several interval widths

[Current filtering argument](../../FILTER_LEMMA.md) · [Audit and dependencies](../../AUDIT.md) · [Shared-modulus extension](shared.md) · [Japanese original](layers_ja.md)

**Historical single-modulus argument.** This note assumes $`0 < a<1/4`$ and uses the cutoff $`H=n^{1/2}`$. The proposed $`1.57802`$ bound uses the [progression estimate (M9)](#5-large-coefficients-and-averaging-over-the-pivot-interval) below, with different estimates for the distribution of residues and for high directions. See the [grouped case](cluster.md#4-triples-with-one-modulus) for the change of notation.

**Scope in the original draft.** This argument can replace Sections 2–5 and 6.1 of the draft for which it was written. The general input density $`f`$ here corresponds to the modified density $`g`$ there. Use the exponents $`\alpha_j`$ below for the individual sites in the sweep of that draft's Section 6. We also give the height cutoff and the procedure for removing heavy lines. For reference, the bundled paper gives the [continuum reduction](layered.tex#L65-L87) and the [compensated sweep](layered.tex#L253-L340).

## 1. Assumptions and discounts

As in Section 1 of the original draft, take a fixed piecewise constant density $`f`$, site centers $`p_z`$ and masses $`m_z^0=f(p_z)/n`$. Put $`L=\log n`$. Partition the positive-mass sites into a fixed number of layers. Each layer, and its intersection with the set of predecessors of any pivot, must be representable by a bounded number of convex polygons, with a uniform bound on their numbers of sides. We may specify which boundaries are included and allow segments and single points. Impose the same conditions on the partition defining the density. These assumptions allow a piecewise affine clock with lexicographic tie breaking by coordinates.

Fix $`0 < a<1/4`$. Give each layer $`j`$ an exponent $`0\le\delta_j\le a`$. A layer with $`\delta_j=0`$ is unrestricted. Set

```math
 e_j=\begin{cases}
 a+\delta_j & \delta_j>0,
 \\ 0 & \delta_j=0,
 \end{cases}
 \qquad \alpha_j=1-e_j,\qquad e=\max_j e_j<1/2 .
```

The processing order need not follow the layer numbers. Denote the layer of the pivot by $`v`$ and those of its two predecessors by $`x,y`$. Define the discount by

```math
 d=\min(\delta_x,\delta_y),\qquad
 \lambda_{v;xy}=\max\{\min(\delta_v,d),\ d/2\}. \qquad\text{(M1)}
```

Here $`v,x,y`$ are layer labels. If either predecessor is unrestricted, the discount is zero.

Let $`R_z^0`$ be the sum of the products of the original masses over pairs of predecessors collinear with the pivot $`z`$. Write the two predecessors as $`z+giD,z+gbD`$, where $`D`$ is an oriented primitive vector, $`g\ge1`$, $`0<|i|\le b`$, $`i\ne b`$ and $`(i,b)=1`$. In a tie in distance, select the orientation by a fixed half-plane rule. Write $`R_z^{xy,0}`$ for the contribution when the two predecessors in this order belong to layers $`x,y`$. Negative $`i`$ are included. Choose any symmetric cutoffs $`s_{v;xy}=s_{v;yx}`$ with $`0 < s_{v;xy}<\lambda_{v;xy}`$ for positive discounts and $`s_{v;xy}=0`$ for zero discounts.

**Claim.** One can choose masses $`m_z`$ that preserve the mass of each layer up to $`o(n)`$, satisfy $`m_z\le Cn^{-\alpha_v}`$, and give the following uniform bound at every pivot of positive mass.

```math
 R_z(m)\le R_z^0-
 \sum_{x,y}R^{xy,0}_{z,\,h>n^{1-s_{v;xy}}}+o(L) . \qquad\text{(M2)}
```

Here $`h`$ is the height of the primitive direction, its maximum absolute coordinate. If the original line masses have fixed slack below 2, so do the new line masses. Also, for some fixed $`\kappa>0`$, we have $`A_\ell=O(h(\ell)^{-1}+n^{-\kappa})`$, where $`A_\ell`$ is the sum of the new masses on line $`\ell`$.

The angular integral of Section 1 of the original draft gives the same discount on products of chord integrals. At pivot $`p`$, let $`J_x`$ be the chord integral of the density on the predecessors in layer $`x`$. Sum over the four direction charts, integrating $`t`$ from 0 to 1 in each. If

```math
 \frac3{\pi^2}\int \sum_{x,y}(1-\lambda_{v;xy})J_xJ_y\,dt
 \ <\ \alpha_v \qquad\text{(M3)}
```

holds with uniform slack, then $`\liminf F(n)/n\ge\int f`$, where $`F(n)`$ is the largest size of a set with no three collinear points on the $`n\times n`$ grid. Sum over ordered pairs of layer labels. For distinct layers, combining both orders in (M2) gives the cross term in the expansion of a square. The formula for a band of heights follows by polarization from the formula for a square. To ignore ties in the integral, impose the original discretization assumptions, in particular that the clock is constant on no region of positive area. Strict slack lets us reduce each positive $`\lambda`$ slightly to $`s`$.

## 2. Common map and variance

Take an odd prime $`p\asymp n^a`$ and a quadratic nonresidue $`\nu`$ modulo $`p`$. Set $`Q(z)=z_1^2-\nu z_2^2`$ and write $`2B`$ for its polarization. Since $`Q`$ is the norm on $`\mathbb F_{p^2}`$, it vanishes only at the origin and takes each nonzero value on $`p+1`$ vectors. Let $`U,V_1,V_2`$ be independent uniform points on the circle $`\mathbb T=\mathbb R/\mathbb Z`$. Write $`V=(V_1,V_2)`$ and set

```math
 u_z=U+z\cdot V-Q(z)/p,\qquad
 f_t(u)=\frac{\mathbf{1}_{\lVert u\rVert_{\mathbb T}\le t}}{2t}.
```

For a restricted layer $`j`$, put $`R_j=n^{-\delta_j}`$, $`t_j=R_j/p`$ and $`m'_z=m_z^0 f_{t_j}(u_z)`$. For an unrestricted layer put $`m'_z=m_z^0`$. The phases $`u_z`$ at two distinct sites are independent and uniform. Even conditional on $`u_z=u`$, the vector $`V`$ remains uniform. Under this conditioning, $`D\cdot V`$ for distinct unoriented primitive directions are pairwise independent and uniform. These facts follow because surjective torus maps induced by integer matrices preserve normalized Haar measure. The total mass in each layer has variance $`O(n^e)`$.

At each pivot it suffices to show that the excess over the principal terms on the right of (M2) is at most $`o_{\Pr}(L)`$, conditional on $`\lVert u_z\rVert_{\mathbb T}\le t_v`$ for a restricted pivot and unconditionally otherwise. Indeed, for any fixed tolerance $`\epsilon L`$, a uniform failure probability $`o(1)`$ implies an expected filtered mass of $`o(n)`$ on failing sites. The retention probability of a restricted site cancels its multiplier. We can then take $`\epsilon\downarrow0`$ in stages.

Split the directions at height $`H=n^{1/2}`$. In a low direction, let $`C^0,C'`$ denote the original and filtered masses of any fixed part of the line excluding the pivot. Conditional on any $`u_z=u`$, we have

```math
 \mathbb{E}[C'\mid u]=C^0,\qquad
 \mathbb{E}[|C'-C^0|^2\mid u]\le C n^{e-1}h^{-1}\log n. \qquad\text{(M4)}
```

Indeed, the phases on the line are $`u+jW+c_j`$, where $`1\le |j|\le N=\lfloor n/h\rfloor`$, $`W`$ is uniform on the circle and $`c_j`$ are fixed shifts. Each multiplier has variance $`O(n^e)`$. Write two distinct indices as $`gi,gb`$, reversing both signs if necessary. If either term is unrestricted, the covariance is zero. Otherwise, the Fourier coefficient bound $`|\widehat f_t(k)|\le C(1+t|k|)^{-1}`$ bounds the absolute covariance by

```math
 \sum_{l\ne0}|\widehat f_{t_x}(bl)\widehat f_{t_y}(-il)|
 \le \frac{C}{\sqrt{b|i|t_xt_y}}\le\frac{C n^e}{\sqrt{b|i|}} .
```

The first inequality follows from Cauchy–Schwarz and $`\sum_{l\ne0}(1+q|l|)^{-2}\le C/q`$. At each $`b`$ the sum over $`i`$ is $`O(n^e)`$, and there are at most $`N/b`$ choices of $`g`$. Multiplying by the original pair weights $`O(n^{-2})`$ and including the diagonal gives (M4).

For $`h\le H`$ the right side of (M4) is uniformly $`o(h^{-2})`$. On squaring predecessor mass sums, the repeated-site terms for the original masses cost $`O(1)`$ in total. Cauchy–Schwarz and the bound of $`O(h)`$ directions at each height therefore give an upper bound on the filtered predecessor pair sum of its original value plus $`o_{\Pr}(L)`$.

For $`h>H`$ the predecessor pair sum in each direction is $`O(n^{2e-1})=o(1)`$. Given $`u_z=u`$, directions are pairwise independent. The conditional variance of their sum is at most $`o(1)`$ times the sum of the conditional means. Below we estimate the latter sum and show that it averages to $`O(L)`$ over the allowed $`u`$. Thus the actual sum equals its conditional mean up to $`o_{\Pr}(L)`$.

## 3. Residues of primitive directions and exceptional coefficients

If just one predecessor is restricted, its multiplier has conditional mean one. From now on fix a pair of restricted predecessor layers. Put $`R_*=\max(R_x,R_y)=n^{-d}`$. Let $`M_{ibg}`$ be the total original pair weight for coefficients $`i,b,g`$, restricted to heights $`h>H`$. For $`Y=n/(bg)`$ we need only consider $`Y>H`$, and

```math
 M_{ibg}\le C/(bg)^2,\qquad
 \sum_g M_{ibg}\le C/b^2. \qquad\text{(M5)}
```

Indeed, there are $`O(Y^2)`$ possible $`D`$, each with weight $`O(n^{-2})`$.

Put $`\sigma=g^2Q(D)\bmod p`$. If $`p\nmid g`$ then $`\sigma\ne0`$, and the weight at a fixed nonzero residue satisfies

```math
 M_{ibg}(\sigma)=\frac{M_{ibg}+O(\omega_n/(bg)^2)}{p-1},\qquad
 \omega_n=p^2/H=o(1). \qquad\text{(M6)}
```

Pulling the predecessor conditions back to the $`D`$-plane gives a bounded number of polygons with bounded numbers of sides. In each part of area $`S`$, the count of primitive points in a given nonzero vector residue class is

```math
 \sum_{l\le Y,\,p\nmid l}\mu(l)
 \left(\frac{S}{p^2l^2}+O(Y/(pl)+1)\right)
 =\frac{6S}{\pi^2(p^2-1)}+O(Y).
```

This uses Möbius inversion, the boundary error for a lattice of spacing $`pl`$, and $`p\gg\log n`$. Sum over the $`p+1`$ residue classes for $`\sigma`$ and compare with the average over all nonzero values. The error is $`O(pY/n^2)`$ after weighting. Since $`Y>H`$, this gives (M6).

Given pivot phase $`u`$, the variable $`w=gD\cdot V-2g B(z,D)/p`$ is uniform. The other two phases satisfy

```math
 X=u+iw-i^2\sigma/p,\quad Y'=u+bw-b^2\sigma/p,\quad
 bX-iY'=(b-i)u+ib(b-i)\sigma/p.
```

Given $`Y'`$, the variable $`X`$ is uniform on the corresponding $`b`$ roots. The conditional expected product of the multipliers is therefore at most $`1+p/(2bR_x)`$. By (M5), terms with $`p\mid g`$ cost $`O(L/p^2+1/(pR_x))=O(1)`$ in total. If $`p\mid ib(b-i)`$, then $`b\ge p/2`$, and for each $`b`$ there are $`O(1+b/p+b\mathbf{1}_{p\mid b})`$ eligible $`i`$. These terms therefore cost

```math
 O\left(\sum_{p/2\le b\le n}
 \frac{1+b/p+b\mathbf{1}_{p\mid b}}{b^2}
 \left(1+\frac p{2bR_x}\right)\right)
 =O((1+L)/p+1/(pR_x))=O(1).
```

The last step uses $`pR_x\gg1`$.

For the remaining coefficients, bound the error in (M6) from above and include $`\sigma=0`$ by positivity. The average over all $`\sigma`$ is

```math
 D_{ib}(s)=\int_{\mathbb T} f_{R_x}(s+iw) f_{R_y}(s+bw)\,dw,\qquad s=pu .
```

Indeed, fixing $`Y'`$ and averaging uniformly over $`\sigma`$ gives a uniform choice of $`X`$ among $`bp`$ roots spaced $`1/(bp)`$ apart. Given $`pX,pY'`$, the choices among the $`p`$ lifts in each coordinate are independent and uniform. Averaging the interval multipliers over these lifts gives $`f_{R_x},f_{R_y}`$ respectively. Thus the contribution to the conditional mean is at most

```math
 \frac p{p-1}\left(M_{ibg}+C\omega_n/(bg)^2\right)D_{ib}(s). \qquad\text{(M7)}
```

Equivalently, $`D_{ib}(s)`$ is the periodized convolution of the uniform intervals with half-widths $`bR_x,|i|R_y`$, evaluated at $`(b-i)s`$. In fact its Fourier expansion is

```math
 D_{ib}(s)=\sum_{l\in\mathbb Z}
 \widehat f_{R_x}(bl)\widehat f_{R_y}(-il)
 \exp(2\pi\mathrm i l(b-i)s),\qquad
 \widehat f_R(t)=\frac{\sin(2\pi R t)}{2\pi R t}
```

with $`\widehat f_R(0)=1`$. The coefficients are absolutely summable. Finite Fourier approximation and $`L^1`$ convergence of the products justify the formula.

## 4. Small coefficients and transition bands

For a restricted pivot, $`s`$ is uniform on $`[-R_v,R_v]`$. Otherwise $`s`$ is uniform on the circle, and we put $`R_v=1/2`$ for convenience. Let $`k=b-i>0`$. When the pivot is restricted, a necessary condition for $`X,Y'`$ both to pass outside the exceptional cases is

```math
 bR_x+|i|R_y+kR_v\ge1 . \qquad\text{(M8)}
```

This follows from $`\sigma\ne0`$ and the three-phase identity. For an unrestricted pivot we do not use this condition and have $`\mathbb E_s D_{ib}(s)=1`$. For a restricted pivot, when (M8) fails the original contribution vanishes. When (M8) holds, the mean of $`D_{ib}`$ in (M7) is $`O(1)`$. Indeed, convolve the two uniform intervals above with a third of half-width $`kR_v`$ and evaluate the density at zero. The largest half-width is at least $`1/3`$, so the periodized density of that interval is at most $`1+3/2`$. This proves that the total conditional mean averaged over the allowed $`u`$ is $`O(L)`$.

Take arbitrarily small fixed $`\xi,\zeta>0`$. By the arguments for (M5) and (M8), the range $`|i|<\zeta b`$ has mean cost $`O(1+\zeta L)`$. For any fixed $`t`$, the transition band $`n^{t-\xi}\le b\le n^{t+\xi}`$ has mean cost $`O(1+\xi L)`$. Apply Markov's inequality to these ranges.

For a restricted pivot, the range $`b < n^{\min(\delta_v,d)-\xi}`$ contributes zero outside the exceptional cases because (M8) fails. Furthermore, put $`J=\lfloor n^{d/2-\xi}\rfloor`$. For $`b\le J`$ we need $`\lVert ks\rVert_{\mathbb T}\le2JR_*`$. Summing over $`1\le k\le2J`$ gives a probability of at most

```math
 O(J^2R_*+JR_*\log(2J)/R_v).
```

Indeed, count the length of the subset of $`[-kR_v,kR_v]`$ within $`2JR_*`$ of an integer. If $`\delta_v\le d/2`$ the probability is $`o(1)`$. Thus, writing $`\lambda=\lambda_{v;xy}`$, the contribution from $`b < n^{\lambda-\xi}`$ vanishes with probability $`1-o(1)`$, apart from the $`O(1)`$ exceptional contribution.

## 5. Large coefficients and averaging over the pivot interval

In the range $`b\ge n^{\lambda+\xi}`$ and $`|i|\ge\zeta b`$, we show that replacing $`D_{ib}(s)`$ in (M7) by one gives an upper bound for the sum up to $`o_{\Pr}(L)`$.

If $`\delta_v\ge d`$, then $`\lambda=d`$ and the interval convolution gives $`D_{ib}(s)\le1+1/(2\zeta bR_*)=1+o(1)`$. Now suppose $`\delta_v < d`$. We have $`bR_v\gg n^\xi`$ and $`b^2R_*\ge n^{2\xi}`$. The bound for $`bR_v`$ allows the factor $`1/2`$ at an unrestricted pivot. The estimates below include the numerator error in (M7).

Fix $`b,g`$. Only the nonexceptional coefficients remain, so assume $`p\nmid bg`$. The weight $`M_{ibg}`$ attached to $`i`$ is a sum over $`D`$. For each $`D`$ the condition that $`z+giD`$ belongs to the specified layer and precedes the pivot, and the density value there, are constant on a bounded number of intervals in $`i`$. Each weight is $`O(n^{-2})`$ and there are $`O((n/(bg))^2)`$ possible $`D`$. The term $`\omega_n/(bg)^2`$ is also independent of $`i`$. We may isolate the single index $`i=-b`$ to handle the distance tie rule.

On each interval, Möbius inversion expresses the restriction $`(i,b)=1`$ as a signed sum over at most $`\tau(b)=n^{o(1)}`$ arithmetic progressions with common differences $`l\mid b`$. Here $`\tau(b)`$ counts divisors. The condition $`p\nmid i(b-i)`$ excludes two residue classes, so we need only subtract at most two progressions from each one. It therefore suffices to show that for each such arithmetic progression $`\mathcal P`$ with a fixed sign of $`i`$ and $`\zeta b\le|i|\le b`$,

```math
 \mathbb E_s\left|\sum_{i\in\mathcal P}(D_{ib}(s)-1)\right|
 \le C_\zeta(\log n)^2\left(\frac{1}{bR_*}+\frac1{R_v}\right)+o(1). \qquad\text{(M9)}
```

For each frequency $`l\ne0`$, the sum of the phases on any subinterval of a progression with common difference $`q`$ satisfies

```math
 \left|\sum_i e^{-2\pi\mathrm i li(s+c)}\right|
 \le C\min\{b,\lVert lq(s+c)\rVert_{\mathbb T}^{-1}\}.
```

The average of the right side is $`O(\log n\,(1+1/(|l|R_v)))`$ uniformly in $`c`$. Indeed, integrate the period-one function over an interval of length $`2|l|qR_v`$, using the bound $`O(\log n)`$ for its integral over one period.

If $`|l|bR_y\le1`$, then $`\widehat f_{R_y}(-il)`$ is bounded as a function of $`i`$ and has total variation $`O(1)`$ on the interval. We may therefore sum by parts. If $`|l|bR_y>1`$, split the sine into two exponentials, take $`c=\pm R_y`$ and apply summation by parts to $`1/i`$. On each sign interval we have $`|i|\ge\zeta b`$. In both cases, including the bound on $`|\widehat f_{R_x}(bl)|`$, the contribution at frequency $`l`$ is bounded in mean absolute value by

```math
 O_\zeta\left(
 \min\left\{1,\frac{1}{|l|bR_*}\right\}
 \log n\left(1+\frac{1}{|l|R_v}\right)\right).
```

Summing up to $`1\le |l|\le n^5`$ gives (M9). Bounding both sines trivially gives a tail of $`O_\zeta(1/(bR_xR_y n^5))=o(1)`$.

Combining (M9) with the decomposition of the weights into intervals and the number of progressions gives a mean absolute error at fixed $`b,g`$ of at most

```math
 \frac{n^{o(1)}}{(bg)^2}\left(\frac{1}{bR_*}+\frac1{R_v}+o(1)\right)
 =o(1)\frac{b}{(bg)^2}.
```

The last step uses $`b^2R_*\ge n^{2\xi}`$ and $`bR_v\gg n^\xi`$. The sum over $`b,g`$ is still $`o(L)`$. The sum of the remaining weights in (M7) is at most the original sum for the corresponding pairs plus $`O((1/p+\omega_n)L)=o(L)`$.

Taking $`n\to\infty`$ first and then $`\xi,\zeta\downarrow0`$ handles the large coefficients $`b\ge n^{\lambda+\xi}`$ and the transition bands. If $`h>n^{1-s_{v;xy}}`$, then $`b\le n^{s_{v;xy}}`$. For a positive discount, choose $`\lambda-\xi>s_{v;xy}`$ to apply the small-coefficient estimate. The number of layer pairs is fixed, so combining all the estimates gives (M2).

## 6. Pruning lines and applying the sweep

Fix a direction of height $`h\le H`$ and a candidate $`z`$ of positive mass. Conditional on $`u_z=u`$, estimate (M4) applies to the entire line except for $`z`$ itself. The change in the pivot's own mass contributes $`O(n^{-1+e})`$. Choose $`0<\kappa<(1/2-e)/2`$ and remove all mass on every such line with $`A'_\ell>A_\ell^0+n^{-\kappa}`$. Here $`A'_\ell`$ and $`A_\ell^0`$ denote the filtered and original line masses. For each $`z`$, Chebyshev's inequality and the count of $`O(h)`$ directions per height bound the sum of conditional failure probabilities by

```math
 O\left(\sum_{h\le H}h n^{2\kappa} n^{e-1}h^{-1}\log n\right)
 =O(n^{2\kappa+e-1/2}\log n)=o(1).
```

Thus the expected mass removed is $`o(n)`$. For $`h>H`$ we already have $`A'_\ell=O(n^{e-1/2})`$. After the necessary deletions there is a realization preserving the mass of each layer up to $`o(n)`$, with $`A_\ell=O(h^{-1}+n^{-\kappa})`$.

The strict slack in (M3) and the bound (M2) let us fix $`\epsilon>0`$ so that the risk at every surviving pivot is at most $`(\alpha_v-2\epsilon)L`$. In the sweep proof of Section 6 of the original draft, monitor common updates by splitting at height $`n^{\kappa'}`$, where $`0<\kappa'<\min(\kappa,(1-e)/4)`$. The high directions contribute $`O(n^{-\kappa'}L)`$ and the remaining intersections contribute $`O(n^{4\kappa'-(1-e)})`$. Reduce $`\epsilon`$ further if necessary. The same sweep lemma applies with retirement threshold $`n^{\alpha_v-\epsilon}`$.
