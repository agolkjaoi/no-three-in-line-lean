# Shared moduli with different band widths

[Current proof for 1.57802](../../FILTER_LEMMA.md) · [Audit and dependencies](../../AUDIT.md) · [Japanese original](shared_ja.md)

English edition of the unrefereed probability note of 24 December 2026. Sections 1–6 give the argument used in the proposed bound. Sections 7–8 discuss overlapping roles and a separate example.

## 1. Statement

Use the [continuum criterion](layered.tex) and the [discount table for grouped layers](cluster.md). Write $`v`$ for the region of the pivot and $`x,y`$ for two predecessor regions. There are finitely many regions, fixed as $`n`$ grows. Region $`x`$ uses modulus label $`C_x`$. The prime for label $`c`$ has exponent $`a_c`$, and the filter in region $`x`$ has half-width $`n^{-w_x}`$. We require

```math
 0 < w_x\le a_{C_x},\qquad e_*:=\max_x(a_{C_x}+w_x)<1.                 \qquad\text{(1)}
```

Regions sharing a modulus may differ in width and processing time. This removes the earlier restriction $`\max a_c<1/3`$. When the width and modulus exponents coincide, the condition is $`a_c<1/2`$, in agreement with the earlier four-point extension.

For $`d=\min(w_x,w_y)`$ the discount is unchanged.

```math
 \lambda_{v;xy}=
 \begin{cases}
 \max(d/2,\min(w_v,d)) & C_x=C_y=C_v,
 \\ d/2 & C_x=C_y\ne C_v,
 \\ \max(d/3,\min(w_v,d)/2) & C_x\ne C_y.
 \end{cases}
```

**Proposition.** Assume the finite polygonal partition, density and ordering hypotheses of the continuum criterion. Suppose every primitive line load is less than 2 and every pivot of positive density satisfies

```math
 \sum_{x,y}(1-\lambda_{v;xy})\langle J_x,J_y\rangle
  <1-a_{C_v}-w_v
```

Both inequalities must have uniform slack. Then $`\liminf F(n)/n\ge\int g`$. The inner product integrates the product of the two unit-speed predecessor chord integrals over unoriented angles and multiplies the result by $`3/\pi^2`$. This proposition does not specify a new density.

We keep the modulus and width scales separate in the four-point bound. We also switch to averaging over quadratic forms at the reciprocal width when there are few primitive directions. The earlier [convolution bounds](cluster.md), [discretization estimates](layers.md) and [compensated sweep](layered.tex#L253-L340) supply the other steps.

## 2. Probability space

Independently for each label $`c`$, choose an odd prime $`p_c\asymp n^{a_c}`$. Use disjoint candidate sets for different labels, with probability at most $`n^{-a_c+o(1)}`$ per candidate. For example, for each exponent choose separate intervals between constant multiples of the scale and sample uniformly from the primes in each interval. The prime number theorem gives enough choices. Independently for each prime choose a uniformly random anisotropic homogeneous binary quadratic form $`Q_c`$ over $`\mathbb F_{p_c}`$. Anisotropic means that the form is nonzero on every nonzero vector.

Let $`P=\prod_c p_c`$, and let $`q`$ be the number of labels. Choose $`U,V_1,V_2,\Theta`$ independently and uniformly on $`\mathbb R/P\mathbb Z`$. Set $`W(z)=U+z\cdot V`$ and $`\Theta_c=c\Theta+c^2/(2(q+1)^3+1)`$. In region $`x`$, with $`c=C_x`$, keep just the sites satisfying

```math
 \|W(z)-\Theta_c-Q_c(z)\|_{p_c}\le R_x=n^{-w_x}
```

Multiply each retained mass by $`p_c/(2R_x)`$. The norm denotes distance to the nearest multiple of $`p_c`$. Distinct sites pass independently in pairs even conditional on the primes, forms and $`\Theta`$. Each resulting mass is $`O(n^{e_*-1})`$. In each region the expected total mass equals its original mass, and the variance is $`O(n^{e_*})`$.

## 3. Four points on a line

For this calculation apply the filter of a single region to the entire grid. In this section only, write $`X=n^{a_c}`$, $`Y=n^{w_x}`$ and $`P_0=XY`$, so $`1 < Y\le X`$. Conditional on a specified site $`z`$ passing, the law of $`p=p_c`$ changes by at most a constant factor, leaving each prime with probability at most $`n^{o(1)}/X`$. In a segment of $`N`$ consecutive sites in primitive direction $`D`$ containing $`z`$, let $`Z`$ count the other sites that pass. Uniformly for $`1\le N\le n`$,

```math
 \mathbb E[Z(Z-1)(Z-2)\mid z\text{ passes}]
 \ll n^{o(1)}\left(\frac{N^3}{P_0^3}+\frac{N^2}{P_0^2}\right).           \qquad\text{(2)}
```

### Lattice estimates

Write the three displacements in steps as $`g r_1,g r_2,g r_3`$. Here $`g>0`$ is their greatest common divisor, and $`r\in\mathbb Z^3`$ is primitive with distinct nonzero entries. Work in a dyadic range $`B\le\|r\|_\infty<2B`$. Put $`r^{[2]}=(r_1^2,r_2^2,r_3^2)`$. Let $`\lambda`$ be the length of a shortest nonzero integer vector in $`r^\perp`$, and $`M`$ the corresponding minimum with the additional constraint of orthogonality to $`r^{[2]}`$.

The planar lattice has covolume $`\|r\|_2\asymp B`$. Indeed, adjoining an integer solution of $`r\cdot u=1`$ to a basis gives a basis of $`\mathbb Z^3`$. Lattice rows parallel to a shortest vector have spacing $`\asymp B/\lambda`$. Reduce the parallel component of the second basis vector to at most $`\lambda/2`$ in absolute value to see that $`\lambda\ll\sqrt B`$. Thus the number of points in any ball of radius $`T`$ is

```math
 O(1+T/\lambda+T^2/B).                                        \qquad\text{(3)}
```

For a ball centered at zero with the origin excluded, the constant term can be dropped.

There are $`O(B^2H^2)`$ vectors $`r`$ with $`\lambda\le H\ll\sqrt B`$. For a fixed primitive normal of length $`\asymp h`$, (3) gives $`O(B^2/h)`$ such vectors. Sum over normals in dyadic ranges. Also, $`O(H^3)`$ vectors $`r`$ have $`M\le H`$. For each nonzero integer normal $`l`$ there are at most two projective solutions to $`l\cdot r=l\cdot r^{[2]}=0`$. If all three entries of $`l`$ are nonzero, eliminating one variable leaves a quadratic with a cross term. If an entry vanishes there is no admissible $`r`$. Each projective solution gives at most one primitive vector up to sign. Hence

```math
 \sum_r\lambda^{-1}\ll B^{5/2},\qquad
 \sum_r M^{-1}\ll B^2 .                                       \qquad\text{(4)}
```

In the second sum we bound the terms with $`M>B`$ together.

### Probability that all three displaced sites pass

Subtract the pivot condition and absorb the linear term into the slope. A necessary condition for all three sites to pass is

```math
 \left\|r_i u-g^2r_i^2\sigma/p\right\|_{\mathbb T}\ll1/P_0
 \quad (i=1,2,3)                                               \qquad\text{(5)}
```

Here $`u`$ is uniform on the unit circle and $`\sigma=Q_c(D)`$ is uniform on $`\mathbb F_p^\times`$ by anisotropy and invariance under nonzero scalar multiplication. These variables are independent. The independent uniform intercept $`U`$ keeps $`u`$ uniform even conditional on the pivot passing.

Let $`F_p`$ be $`P_0^3`$ times the probability of (5). For every $`p`$,

```math
 F_p\ll1+P_0/\lambda+P_0^2/B.                                 \qquad\text{(6)}
```

Indeed, for fixed $`\sigma`$ and $`0\le u<1`$ consider the integer vectors $`s`$ satisfying $`\|ur-(g^2\sigma/p)r^{[2]}-s\|_\infty\ll1/P_0`$. Then $`r\times s`$ lies in a ball of radius $`O(B/P_0)`$ about a fixed center. Vectors $`s`$ with the same cross product differ by integer multiples of $`r`$, giving $`O(1)`$ choices. Each $`s`$ allows an interval of length $`O(1/(BP_0))`$ for $`u`$. Apply (3).

Suppose $`p\nmid g`$ and $`r,r^{[2]}`$ are linearly independent modulo $`p`$. Write $`pu=\alpha+t`$, with $`0\le\alpha<1`$ and $`t\in\{0,\ldots,p-1\}`$. For some integer vector $`s`$,

```math
 \|s-\alpha r\|_\infty\ll1/Y,\qquad
 s+tr\equiv g^2\sigma r^{[2]}\pmod p
```

Thus $`l=r\times s`$ satisfies

```math
 l\ne0,\quad |l|\ll B/Y,\quad l\cdot r=0,\quad p\mid l\cdot r^{[2]}.
```

Linear independence gives the nonvanishing. For each $`l`$ there are $`O(1)`$ choices of $`s`$, an interval of length $`O(1/(BY))`$ for $`\alpha`$, and at most one pair $`(t,\sigma)`$ for a given $`s`$. The contribution per $`l`$ is at most $`O(P_0^3/(BY X^2))=O(XY^2/B)`$.

If $`l\cdot r^{[2]}\ne0`$, the integer is bounded by a fixed power of $`n`$ in absolute value. The probability that the random prime divides it is at most $`n^{o(1)}/X`$. If it is zero, the two orthogonality conditions leave $`O(B/(YM))`$ choices. By (3), the average contribution in the independent case is

```math
 \ll n^{o(1)}\frac{XY^2}B
 \left\{\frac1X\left(\frac B{Y\lambda}+\frac B{Y^2}\right)
       +\frac B{YM}\right\}
 =n^{o(1)}O(1+Y/\lambda+P_0/M).                              \qquad\text{(7)}
```

Equations (4) and $`Y^2\le P_0`$ bound the sum over $`r`$ by $`n^{o(1)}O(B^3+P_0B^2)`$.

### Exceptional cases and summation

The events $`p\mid g`$ and linear dependence modulo $`p`$ each have probability at most $`n^{o(1)}/X`$. For the second use $`r\times r^{[2]}\ne0`$. After averaging over these exceptions the first two terms of (6) fit in (7). It remains to bound the last term.

In the dependent case $`r^{[2]}=t r\bmod p`$, so for some nonzero $`t`$ every coordinate is $`0`$ or $`t`$ modulo $`p`$. A coordinate or a difference is divisible by $`p`$, so $`p\ll B`$. Choose one coordinate with nonzero residue first. Each of the other two has at most two possible residues. Thus a fixed $`p`$ allows $`O(B^3/X^2)`$ vectors $`r`$. Even after averaging over primes this contributes at most $`O(P_0^2 B^2/X^2)\le O(P_0 B^2)`$.

If $`p\mid g`$, necessarily $`g\gg X`$. Counting all $`r`$ gives $`n^{o(1)}O(P_0^2 B^2/X)`$. Sum over dyadic $`B\le N/g`$ and then $`g\gg X`$ to get $`n^{o(1)}O(P_0^2N^2/X^2)\le n^{o(1)}O(P_0N^2)`$. The other terms sum to $`n^{o(1)}O(N^3+P_0N^2)`$ over all $`g`$ and $`B\le N/g`$. Division by $`P_0^3`$ proves (2).

## 4. Removing heavy lines

Take $`L=\log n`$, $`0<\kappa<1-e_*`$ and $`0<3\theta<\min(\kappa,1-e_*)`$. In each region remove its sites on lines of height $`h>n^\kappa`$ carrying more than $`n^{-\theta}`$ mass from that region. For a given passing site, such a line must contain $`\gg n^{1-\theta}/P_0`$ other passing sites. This threshold diverges uniformly. Since $`N\ll n/h`$ and each height has $`O(h)`$ directions, (2) and Markov's inequality bound the conditional removal probability by

```math
 \ll n^{3\theta+o(1)}\sum_{n^\kappa < h\le n}
        \left(h^{-2}+\frac{P_0}{nh}\right)=o(1).
```

The expected loss across all regions is $`o(n)`$. Dependence of the multiplier on the prime causes no difficulty because each multiplier is $`O(P_0)`$ and the passing probability is $`O(P_0^{-1})`$.

For lower directions, condition on the pivot phase, primes and quadratic forms. As in (1) of [the earlier sweep paper](layered.tex), the mass on any fixed line segment, excluding the pivot, has its original mean and conditional variance $`O(n^{e_*-1} L/h)`$. The normalized interval in each region has Fourier coefficients $`O((1+|l|/P_0)^{-1})`$, so the covariance of the multipliers at displacements $`gi,gb`$ is $`O(P_0/\sqrt{|i|b})`$. Combine regions by Cauchy–Schwarz. Take $`0<2s<1-e_*-\kappa`$. Remove all sites on a low line whose mass exceeds the original by more than $`n^{-s}`$. The pivot's own increase is $`O(n^{e_*-1})`$. Summing Chebyshev bounds gives removal probability $`O(n^{e_*-1+\kappa+2s}L)=o(1)`$. The variance is $`o(h^{-2})`$ uniformly for $`h\le n^\kappa`$. Summing the differences of the squared predecessor chord masses bounds the low-direction risk by its unfiltered value plus $`o_{\Pr}(L)`$.

For a high direction write $`X_D`$ for the predecessor-pair risk before removals and put $`Y_D=\min(X_D,Cn^{-2\theta})`$. For sufficiently large fixed $`C`$, the risk after removals is at most $`Y_D`$. Conditional on the primes, all forms, $`W(z)`$ and $`\Theta`$, the variables $`D\cdot V`$ for distinct unoriented primitive directions are pairwise independent and uniform. The $`Y_D`$ are thus pairwise independent too. The sum of their variances is at most $`Cn^{-2\theta}\sum_D\mathbb E[X_D\mid W(z),\Theta,(p_c,Q_c)_c]`$. Averaging this bound conditional on the pivot passing gives $`O(n^{-2\theta}L)`$ by Section 5. The risk after removals is therefore at most the sum of the conditional means of the original $`X_D`$ plus $`o_{\Pr}(L)`$. We do not assume independence of the removals themselves.

## 5. Switching at the reciprocal width

The displacements are $`giD,gbD`$, where $`g\ge1`$, $`0<|i|\le b`$, $`i\ne b`$ and $`(i,b)=1`$. Put $`k=b-i`$. We consider heights $`h>n^\kappa`$, hence $`H=n/(bg)>n^\kappa`$. The original pair weight for each $`D`$ is $`m_D=O(n^{-2})`$, with sum $`M_{ibg}=O((bg)^{-2})`$.

### Predecessors with different moduli

For $`C_x\ne C_y`$ use the [grouped-layer argument](cluster.md). If $`p_{C_x}\nmid gi`$ and $`p_{C_y}\nmid gb`$, the two integer lifts average independently and give the periodic convolution of that note. In exceptional divisibility cases the determinant of the three phases gives mean one conditional on the pivot passing, or incompatibility makes the contribution vanish. Summing the original weights over the exceptions gives $`O(\sum_{j=x,y}(1+L)/p_{C_j})=o(1)`$ without an upper restriction on the modulus exponent.

### Predecessors with a common modulus

Write $`C_x=C_y=c`$, $`p=p_c`$, $`W_*=\max(w_x,w_y)`$ and $`T=n^{W_*}`$. For $`p\nmid gibk`$ the conditional expectation of the multiplier is a function $`F(\sigma)`$ determined by $`\sigma=g^2Q_c(D)`$ and the residual at the pivot. Use the same integral at zero. The normalized phases satisfy

```math
 bX-iY'=\frac{k(W(z)-\Theta_c-Q_c(z))+ibk\sigma}p\pmod1.
```

For the later average over quadratic forms, use the Chinese remainder theorem to lift the residues $`Q_j(z)`$ to one integer $`q_z\bmod P`$. Hold $`W(z)-q_z`$ and $`\Theta`$ fixed in place of $`W(z)`$ and $`\Theta`$. The uniform intercept makes these two variables independent of the forms, and they determine whether the pivot passes. This keeps $`F`$ fixed in the average even if the pivot uses a different modulus from $`c`$.

The equally spaced roots and the average modulo $`p`$ give

```math
 0\le F(\sigma)\le1+\frac{p}{2bR_x}\le1+\frac{pT}{2b},\qquad
 \overline F:=\frac1p\sum_{\sigma\bmod p}F(\sigma)
 =\mathcal D_{ib}(k(W(z)-\Theta_c))
 \le1+\frac{T}{2b}.                                            \qquad\text{(8)}
```

Here $`\mathcal D_{ib}`$ is the periodic convolution of interval densities with half-widths $`bR_x,|i|R_y`$. The first bound still holds when $`p\mid gibk`$. We have $`\sum_{p\mid g}g^{-2}=O(p^{-2})`$. If $`p\mid ibk`$, then $`b\ge p/2`$ with $`O(1+b/p+b\mathbf1_{p\mid b})`$ choices for $`i`$. Thus the total contribution is $`O(1+(1+L)/p+T/p)=O(1)`$.

In the nonexceptional case with $`C_v=c`$, if $`bR_x+|i|R_y+kR_v<1`$, then $`F(\sigma)=0`$ for every nonzero $`\sigma`$. Otherwise one of the three half-widths is at least $`1/3`$. The periodic convolution of the three interval densities then gives a conditional mean of $`O(1)`$ for $`\overline F`$ given that the pivot passes. If $`C_v\ne c`$, the phase $`W(z)-\Theta_c\bmod1`$ stays uniform conditional on pivot passage and the mean is 1. Under anisotropy $`\sigma`$ is uniform on the nonzero residues, so $`p/(p-1)`$ times the mean over all residues in (8) is an upper bound. The conditional risk from high directions before removals therefore has mean $`O(L)`$ given pivot passage. The nonexceptional terms with $`g>n^\xi`$ have expectation $`O(Ln^{-\xi})`$ for every fixed $`\xi>0`$.

Now take $`g\le n^\xi`$ and $`2\xi<1-e_*`$.

**Case $`b\le Tn^\xi`$.** Then $`H/p\gg n^{1-e_*-2\xi}`$. Apply the [primitive-direction residue bound (3)](layered.tex#L167-L185). Every nonzero value of an anisotropic form has $`p+1`$ preimages, so the same proof applies. Omitting the terms already shown to vanish gives

```math
 \sum_D m_D F(g^2Q_c(D))
 \le\frac p{p-1}\left(M_{ibg}+\frac{o(1)}{(bg)^2}\right)\overline F .
```

The errors sum to $`o(L)`$ in expectation.

**Case $`b>Tn^\xi`$.** First average over all forms $`A x^2+B xy+C y^2`$ with three independent uniform coefficients. Evaluations on two nonparallel directions modulo $`p`$ are independent and uniform. For a given direction there are $`O(H^2/p+H)`$ candidates parallel to it modulo $`p`$, since fixing a suitable coordinate determines the residue of the other. By (8), $`\overline F\le1+o(1)`$ and the second moment of the multiplier is $`O(1+pT/b)`$. Thus for $`S=\sum_Dm_D F(g^2Q_c(D))`$,

```math
 \mathbb ES=M_{ibg}\overline F,\qquad
 \mathrm{Var}\,S\ll
 \frac1{(bg)^4}\left(1+\frac{pT}b\right)
                   \left(\frac1p+\frac1H\right).
```

The last two factors have product $`o(1)`$ since $`T/b < n^{-\xi}`$ and $`pT/(bH)=gpT/n\ll n^{\xi+e_*-1}`$. Anisotropy has probability bounded below by a positive constant. Returning to anisotropic forms therefore gives $`\mathbb E|S-M_{ibg}\overline F|=o(1)/(bg)^2`$, summing to $`o(L)`$.

For predecessors sharing a modulus we can thus preserve vanishing on nonzero residues and return to the [convolution bound](cluster.md) with multiplier $`\mathcal D_{ib}`$. The small-coefficient exclusion and the large-coefficient Parseval estimate there depend only on widths and labels. In particular, since $`\lambda_{v;xy}\le W_*`$, the large-$`b`$ case here cannot fall in the discounted range $`h>n^{1-\lambda_{v;xy}+\eta}`$. It need not be counted again in the large-coefficient convolution estimate.

## 6. Applying the sweep

Require also $`\kappa<1-\max_{v,x,y}\lambda_{v;xy}`$. By Section 5 and the earlier convolution estimates, for any fixed small $`\eta>0`$ the risk at a surviving pivot is bounded above by its unfiltered pair sum with heights above $`n^{1-\lambda_{v;xy}+\eta}`$ omitted for each pair of regions, plus $`o_{\Pr}(L)`$. The probability is conditional on pivot passage. Section 4 provides the truncation for line removals. Discard pivots violating the required margin as well. The expected lost mass is $`o(n)`$. The uniform slack absorbs the increase of order $`\eta`$ in each original coefficient.

The line and risk hypotheses of the [sweep lemma](layered.tex#L253-L340) now hold with site exponents $`\alpha_v=1-a_{C_v}-w_v`$. Take $`\chi`$ smaller than each of $`s,\theta`$ from Section 4 and $`(1-e_*)/4`$. The sweep gives the proposition of Section 1.

## 7. Multiple clocks at one location

The disjoint regions of Section 1 can be extended to **split mass at a location across several moduli, widths and times**. Let finitely many roles $`j=1,\ldots,K`$ have densities $`g_j`$ with possibly overlapping supports and separate clocks. Impose the earlier polygonal hypotheses on the total order of virtual pairs $`(z,j)`$ and the predecessor sets for each role. Use $`\sum_jg_j`$ for capacity, integrate the earlier part of each role for its chord, and check each role of positive density. Then $`\liminf F(n)/n\ge\sum_j\int g_j`$.

Independently of the phases, choose the role $`T_z`$ at each grid site $`z`$ independently and uniformly. Keep only that role there and multiply its density by $`K`$. Restrict the original total order to the surviving virtual pairs.

- Independence across sites preserves the mean and variance estimates for each region's total mass. For the four-point estimate of Section 3 and the heavy-line removal of Section 4, bound the count by applying the role's filter to all sites. Increase the constant in the site mass bound by $`K`$.
- For low directions, condition on the pivot's role and passage and on the phases and forms. Consider the mass away from the pivot on a line. Averaging first over roles sums the filtered masses of all roles at each site, to which the variance estimate of Section 4 applies. The expected additional variance from independent role choices is at most the site mass bound $`O(n^{e_*-1})`$ times the expected total $`O(1/h)`$.
- For high directions, distinct unoriented directions use disjoint sets of sites off the pivot, preserving pairwise independence across directions. The two sites in a predecessor pair are distinct. The probability $`1/K^2`$ of their assigned roles cancels both factors of $`K`$. Section 5 therefore applies to the virtual role weights.

Each site has only one role at the final sweep, so overlapping supports cannot cause double use of a site.

## 8. An example separating three choices of width

Use constant density $`c=1.2983`$ on the unit square and sweep from left to right. Write $`x`$ for the horizontal coordinate. To the right of $`u=0.48`$, require width exponents at most $`\epsilon=10^{-6}`$. Under this restriction the three criteria below differ strictly, even allowing changes of modulus label and arbitrary finite polygonal partitions. Use the costs of Section 1.

| Restriction | Bound on the supremum of the score |
|---|---:|
| All modulus exponents at most $`1/3`$, widths variable | $`>1.00080`$ |
| Width exponent equal to the modulus exponent for each modulus, all below $`1/2`$ | $`>1.00050`$ |
| Section 1 with two widths sharing a modulus | $`<0.99996`$ attainable |

The score is the site cost plus the discounted risk. The last two rows show an obstruction with fixed width per modulus and an example that works with variable widths. The restriction on the right is essential. We claim no limit here for other clocks or for uniform density in general.

### Earlier chords

Put $`q=6c^2/\pi^2`$. At abscissa $`x`$, the squared chord norm from $`0\le x'\le s\le x`$ is $`qH_x(s)`$, where

```math
 H_x(s)=s-(x-s)\log\frac{x}{x-s},\qquad H_x(x)=x,
 \qquad H(s)=H_1(s).
```

Indeed, let $`y`$ be the distance to the top or bottom boundary, $`r`$ the absolute slope, and $`v=x-s`$. Measuring the chord in the horizontal coordinate gives

```math
 \int_0^\infty(\min(x,y/r)-v)_+^2\,dr
 =y\left(\frac{s^2}{x}+\int_v^x\frac{(t-v)^2}{t^2}dt\right)
 =2y H_x(s).
```

The two boundary distances sum to 1, and the squared speed cancels the angular Jacobian. For fixed $`s`$, $`H_x(s)`$ decreases on $`x\ge s`$.

### A feasible choice

Set $`t=0.441`$. On $`x\le u`$ use a single prime with exponent $`a=0.354`$. Use width exponent $`a`$ when $`x\le t`$ and $`b=0.303`$ when $`t < x\le u`$. On $`x>u`$ use a different prime and set both exponents to $`\epsilon`$.

Every discount in the first interval is $`a`$. In the second interval each is at least $`b`$. In the last interval a predecessor pair from $`x'\le u`$ earns $`b/2`$, with an additional $`(a-b)/2`$ if both are in $`x'\le t`$. Drop all other discounts and bound each interval using its right endpoint. This yields

```math
 \begin{aligned}
 2a+q(1-a)t&<0.99993,
 \\ a+b+q(1-b)u&<0.99983,
 \\ 2\epsilon+q\{1-(b H(u)+(a-b)H(t))/2\}&<0.99996 .
 \end{aligned}
```

The primitive line load is at most $`c<2`$, so Section 1 applies.

### Modulus exponents at most one third

Take pivots near the right edge. The discount is at most $`1/6`$ on pairs from $`x'\le u`$ and at most $`\epsilon`$ on other pairs. A lower bound for the supremum of the score is

```math
 q(1-H(u)/6-\epsilon)>1.00080.
```

### Equal width and modulus exponents

Each modulus now has one exponent $`d_j<1/2`$. If any score on $`x\le u`$ exceeds $`1.00050`$ we are done. Put

```math
 A=1.00050
```

and suppose all scores on this part are at most $`A`$. For a pivot of exponent $`d_j\ge1/4`$ all predecessor discounts are at most $`d_j`$. This forces $`2d_j+(1-d_j) qx\le A`$, so

```math
 d_j\le D(x):=\frac{A-qx}{2-qx}\qquad(x\le u).
```

Since $`D(u)>1/3`$, this also holds for $`d_j<1/4`$.

For a chord through a pivot with $`x>u`$, restrict to the part in $`0\le x'\le u`$ and assume it has positive length. Let $`f_j`$ be the length fraction for modulus $`j`$. Sort the moduli in decreasing exponent order and put $`s_j=\sum_{k\le j}f_k`$, $`s_0=0`$. The horizontal projection of this part is an interval $`[l,u]`$. The first $`j`$ moduli together reach at least $`l+(u-l)s_j\ge us_j`$ on the right. Thus $`d_j\le D(us_j)`$. The same conclusion holds for split fractions as in Section 7.

Choose two points independently on this part. For a common modulus the discount is $`d_j/2`$, and for distinct moduli use one third of the smaller exponent as an upper bound, allowing an extra $`\epsilon`$ overall for exceptions due to the pivot's own width. The mean discount is at most $`W/2+\epsilon`$, where

```math
 W=\sum_j D(us_j)\left(f_j^2+\frac43 s_{j-1}f_j\right).
```

We have $`D(us)-D(u)\le L_0(1-s)`$ with $`L_0=(2-A)qu/(2-qu)^2<2D(u)/3`$. Now

```math
 \sum_j(1-s_j)(s_j^2-s_{j-1}^2)
 =\sum_j f_j s_{j-1}^2
 \le \sum_j f_j s_{j-1}.
```

Consequently,

```math
 W\le D(u)+\left(L_0-\frac{2D(u)}3\right)\sum_j f_j s_{j-1}\le D(u).
```

The other pairs earn at most $`\epsilon`$. Integrating over the chords and taking $`x\uparrow1`$ gives the following lower bound on the supremum of the score.

```math
 q(1-D(u)H(u)/2-\epsilon)>A
```

To check these constants run `python3 -B -S check_shared.py` in this directory. The [checker](check_shared.py) uses rational bounds with remainders for the alternating series in Machin's formula and the power series for the logarithm.
