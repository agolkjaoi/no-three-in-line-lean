# From filtering with shared moduli to the compensated sweep

[Overview of the 1.57802 draft](README.md) · [Derivation and verification](PROOF.md) · [Audit and comparison with earlier arguments](AUDIT.md) · [Japanese version](FILTER_LEMMA_JA.md) · [Original argument in English](source/theory/shared.md)

**Unrefereed proof draft.** This note gives the filtering argument for 21 roles sharing nine prime moduli, under the exponent conditions used in the current construction. We seek to reduce the contribution of earlier pairs while losing only $`o(n)`$ mass to pruning. Section 9 states the [compensated sweep lemma](source/theory/layered.tex#L253-L340) used at the last step. The numerical checks do not verify this probabilistic argument.

## 1. Geometric hypotheses and claim

Let $`F(n)`$ be the largest size of a subset of the $`n\times n`$ grid with no three collinear. Let $`f`$ be a bounded nonnegative density on the unit square and extend it by zero outside. Assume $`f`$ is constant on the pieces of a finite polygonal partition. Assign one role to each point of positive density and fix a processing order on these points. For each role, require that its region and the part of that region preceding any specified pivot can be described by uniformly bounded numbers of polygons and edges. Fix the conventions on the boundaries as well. For the present table we can break ties in the piecewise affine clocks lexicographically.

For role $`x`$, let $`C_x\in\{1,\ldots,q\}`$ index its modulus, $`a_{C_x}`$ be the modulus exponent and $`w_x`$ the width exponent. Fix the numbers of roles and moduli and the positive exponents. We use

```math
0 < w_x\le a_{C_x},\qquad
e_x=a_{C_x}+w_x,\qquad e_*=\max_x e_x<1,\qquad \alpha_x=1-e_x .
```

Write $`v`$ for the role of the pivot and $`x,y`$ for the roles of two earlier points. Set $`d=\min(w_x,w_y)`$ and define the discount by

```math
\lambda_{v;xy}=
\begin{cases}
\max(d/2,\min(w_v,d)) & C_x=C_y=C_v,
\\ d/2 & C_x=C_y\ne C_v,
\\ \max(d/3,\min(w_v,d)/2) & C_x\ne C_y
\end{cases}
```

For a pivot $`p`$ and direction $`u`$, let $`J_x(p,u)`$ be the integral of $`f(p+ru)`$ with respect to $`dr`$ over points of role $`x`$ preceding $`p`$. Suppressing the pivot in the notation, write

```math
\langle J_x,J_y\rangle=\frac3{\pi^2}\int_0^1
\sum_{u\in\{(1,t),(1,-t),(t,1),(t,-1)\}}J_x(p,u)J_y(p,u)\,dt
```

Changing the values at finitely many directions does not affect the integral.

**Claim.** If both inequalities below hold with uniform positive slack, then $`\liminf F(n)/n\ge\int f`$.

1. On every line with primitive integer direction $`D`$, we have $`\int_{\mathbb R} f(p+rD)\,dr<2`$.
2. At every pivot of positive density, we have $`\sum_{x,y}(1-\lambda_{v;xy})\langle J_x,J_y\rangle<\alpha_v`$.

Condition 2 sums over ordered pairs of roles. Since the chord integrals are uniformly bounded, we can choose a sufficiently small fixed $`0<\eta<\min\lambda`$ and increase the coefficients to $`1-\lambda_{v;xy}+\eta`$ while retaining positive slack. The table already incorporates $`\eta=10^{-8}`$.

**Auxiliary constants.** Put $`L=\log n`$ and choose constants satisfying

```math
0<\kappa<\min(1-e_*,1-\max\lambda),\quad
0<3\theta<\min(\kappa,1-e_*),\quad
0<2s<1-e_*-\kappa,\quad
0<\chi<\min(\theta,s,(1-e_*)/4)
```

For the present value $`e_*=0.872520289284`$ we may take $`(\kappa,\theta,s,\chi)=(0.06,0.015,0.03,0.01)`$. See the [rational arithmetic check](independent/parameters.py). The constants in the estimates below may depend on the fixed design and are uniform in the pivot.

## 2. Earlier pairs on the grid

Represent a grid site $`z`$ by $`p_z=(z+(1/2,1/2))/n`$ and assign it the original mass $`m_z^0=f(p_z)/n`$. The total mass is $`n\int f+O(1)`$. Given an array $`m`$, define its line load and earlier-pair risk by

```math
A_\ell(m)=\sum_{i\in\ell}m_i,\qquad
R_z(m)=\sum_{j\prec i\prec z,\ j,i,z\ {\rm collinear}}m_jm_i
```

Write $`h=\|D\|_\infty`$ for the height of a primitive direction. Each line meets a uniformly bounded number of intervals, so its original load differs from the integral in condition 1 by $`O(1/n)`$. On the line through the pivot in direction $`D`$, the original mass of earlier sites of role $`x`$ is $`J_x(p_z,D/h)/h+O(1/n)`$. The finitely many exceptional directions along ties or boundaries contribute only $`O(1)`$ to the risk.

The sum over pairs in one direction equals half the difference between the square of the earlier mass and the sum of the individual squared masses. Since there are $`O(h)`$ directions of each height, the endpoint errors and the squared masses together cost $`O(1)`$ over all directions. On each of the four slope charts the chord integrals have uniformly bounded variation. Indeed, on each convex piece and for fixed $`r`$, the membership condition cuts out an interval in the slope $`t`$, and it suffices to take $`|r|\le1`$. Products of chord integrals also have uniformly bounded variation. For any bounded function $`G`$ of bounded variation,

```math
\sum_{h\le X}h^{-2}\sum_{0 < j < h,\ (j,h)=1} G(j/h)
=\frac6{\pi^2}\log X\int_0^1G(t)\,dt+O(1).
```

Without the coprimality condition the inner sum is $`h\int G+O(1)`$. Möbius inversion gives the leading coefficient $`\sum_r\mu(r)/r^2=6/\pi^2`$ and bounds the error by a constant times $`\sum_r(1+\log r)/r^2`$. Thus for $`0<\beta\le1`$, heights $`h\le n^\beta`$ contribute $`\beta L\langle J_x,J_y\rangle+O(1)`$ per ordered role pair in the expansion of the square. For distinct roles we add both orders. Our goal is therefore to bound the retained risk for each role pair by its original contribution up to height $`n^{1-\lambda_{v;xy}+\eta}`$, allowing a lower-order error. The cutoff is symmetric in $`x,y`$.

## 3. A single random filter

For each modulus index $`c`$, independently choose an odd prime $`p_c\asymp n^{a_c}`$. Use disjoint intervals for different indices and ensure that each prime has probability at most $`n^{-a_c+o(1)}`$. Even when several exponents coincide, we can take disjoint intervals with endpoints at fixed multiples of the common scale and choose uniformly among the primes in each interval, by the prime number theorem. For each modulus independently choose a uniformly random anisotropic homogeneous binary quadratic form $`Q_c`$ over the corresponding prime field. Anisotropy means that the form is nonzero at every nonzero vector.

Put $`P=\prod_c p_c`$ and sample $`U,V_1,V_2,\Theta`$ independently and uniformly on $`\mathbb R/P\mathbb Z`$. Write $`V=(V_1,V_2)`$. The offsets $`r_c`$ below are independent of $`n`$. Set

```math
W(z)=U+z\cdot V,\qquad
r_c=\frac{c^2}{2(q+1)^3+1},\qquad \Theta_c=c\Theta+r_c,\qquad R_x=n^{-w_x}.
```

Here $`R_x`$ denotes the half-width for role $`x`$, whereas $`R_z(m)`$ denotes the risk at a grid site. A site of role $`x`$ and modulus index $`c=C_x`$ passes the filter if

```math
\|W(z)-\Theta_c-Q_c(z)\|_{p_c}\le R_x
```

The filter multiplies the mass by the pass indicator divided by the pass probability. Thus the site receives mass $`m'_z=m_z^0p_c/(2R_x)`$ if it passes and zero otherwise. Here $`\|\cdot\|_p`$ denotes distance to $`p\mathbb Z`$. Conditional on the primes, the forms and $`\Theta`$, the values of $`W`$ at any two distinct sites are independent and uniform. Indeed, an integer matrix of full row rank over the reals induces a surjective torus map that sends uniform measure to uniform measure. The conditional mean of $`m'_z`$ is $`m_z^0`$, and $`m'_z=O(n^{-\alpha_x})`$. Thus the total filtered mass of each role has variance $`O(n^{e_*})`$. It matters here that the conditional mean is unchanged when we average over the primes.

In what follows we condition on a positive-density pivot $`z`$ passing the filter. Given the primes, $`\vartheta=\Theta\bmod1`$ and the signed residual $`s_v\in[-R_v,R_v]`$ of the pivot test are independent and uniform on their respective domains. Even after fixing $`W(z),\Theta`$ and all forms, $`V`$ is uniform, and the variables $`D\cdot V`$ for distinct unoriented primitive directions are pairwise independent. When averaging over the forms later, use the Chinese remainder theorem to choose a common lift $`q_z\equiv Q_c(z)\pmod{p_c}`$ for all $`c`$ and fix $`W(z)-q_z`$. This variable is independent of the forms. Given the primes, the pivot test depends only on this variable and $`\Theta`$.


## 4. Four points on a line and pruning heavy lines

For this section write $`x`$ for the pivot's role. Apply the test for this one role to every grid site. Put $`X=n^{a_{C_x}}`$, $`Y=n^{w_x}`$, $`P_0=XY`$ and $`p=p_{C_x}`$. We have $`1 < Y\le X`$. Even conditional on a specified site passing, each prime has probability at most $`n^{o(1)}/X`$. The pass probability $`2/(pY)`$ varies by at most a constant factor over the candidate primes.

**Four-point estimate.** Take $`N`$ consecutive sites in a primitive direction, including the pivot $`z`$. Let $`Z`$ count the sites other than the pivot that pass. Uniformly in $`N\le n`$ we claim

```math
\mathbb E[Z(Z-1)(Z-2)\mid z\ {\rm passes}]
\ll n^{o(1)}\left(\frac{N^3}{P_0^3}+\frac{N^2}{P_0^2}\right). \qquad\text{(1)}
```

**Lattice counts.** Write the three ordered displacements in units of the primitive step as $`g r_1,g r_2,g r_3`$, where $`g>0`$ is their greatest common divisor and $`r`$ is a primitive integer vector with distinct nonzero entries. Split into dyadic ranges $`B\le\|r\|_\infty<2B`$ and put $`r^{[2]}=(r_1^2,r_2^2,r_3^2)`$. In the integer lattice in $`r^\perp`$, let $`\ell`$ be the length of a shortest nonzero vector and $`M`$ the length of a shortest nonzero vector also orthogonal to $`r^{[2]}`$.

The planar lattice has covolume $`\|r\|_2\asymp B`$. Indeed, adjoining an integer solution of $`r\cdot u=1`$ to a lattice basis gives a basis of $`\mathbb Z^3`$. Extend a shortest vector to a lattice basis and reduce the parallel component of the second vector to absolute value at most $`\ell/2`$. Its perpendicular component has length $`\asymp B/\ell`$, so minimality gives $`\ell\ll\sqrt B`$. Thus the number of lattice points in a ball of radius $`T_0`$ with arbitrary center is

```math
O((1+T_0/\ell)(1+T_0\ell/B))
=O(1+T_0/\ell+T_0^2/B).
```

For a ball centered at the origin with the zero vector excluded, we can omit the constant term. For a fixed primitive normal of length $`\asymp h`$ with $`h\ll\sqrt B`$, there are $`O(B^2/h)`$ vectors $`r`$ orthogonal to it. Summing over dyadic ranges of normals, the number of $`r`$ with $`\ell\le H\ll\sqrt B`$ is $`O(B^2H^2)`$.

On the other hand, the number of $`r`$ with $`M\le H`$ is $`O(H^3)`$. For a fixed nonzero integer normal $`l`$, the equations $`l\cdot r=l\cdot r^{[2]}=0`$ have at most two admissible projective solutions. If all components of the normal are nonzero, eliminating one variable leaves a homogeneous quadratic with a nonzero cross term. If any component vanishes, there is no solution with distinct nonzero components. Each projective solution has at most one primitive representative up to sign. Summing these bounds dyadically and treating $`M>B`$ in a single group gives

```math
\sum_r\ell^{-1}\ll B^{5/2},\qquad \sum_r M^{-1}\ll B^2 . \qquad\text{(2)}
```

**Three displacements passing.** Subtract the pivot equation and absorb the linear term into the slope. A necessary condition for all three sites to pass is

```math
\|r_i u-g^2r_i^2\sigma/p\|_{\mathbb R/\mathbb Z}\ll P_0^{-1}\quad(1\le i\le3)
```

Here $`u`$ is uniform on the circle and independent of $`\sigma=Q_{C_x}(D)`$, by uniformity of $`V`$ and the integer multiplication map. The primitive direction $`D`$ is nonzero modulo $`p`$. Anisotropy and invariance under nonzero scalar multiplication of the form imply that $`\sigma`$ is uniform over the nonzero residues.

For fixed $`p`$, write $`F_p`$ for the probability of this necessary condition multiplied by $`P_0^3`$. For fixed $`\sigma`$, the cross product $`r\times s'`$ of $`r`$ with the integer approximation vector $`s'`$ lies in a ball of radius $`O(B/P_0)`$ in $`r^\perp`$. Candidates with the same cross product differ by integer multiples of $`r`$, so only $`O(1)`$ of them correspond to $`0\le u<1`$. Each candidate allows an interval of length $`O(1/(BP_0))`$. Counting points in the ball gives

```math
F_p\ll 1+P_0/\ell+P_0^2/B . \qquad\text{(3)}
```

First suppose $`p\nmid g`$ and $`r,r^{[2]}`$ are linearly independent modulo $`p`$. Writing $`pu=t+\alpha`$ with $`0\le\alpha<1`$ and integer $`0\le t < p`$, we need an integer vector $`s'`$ satisfying

```math
\|s'-\alpha r\|_\infty\ll 1/Y,\qquad
s'+tr\equiv g^2\sigma r^{[2]}\pmod p
```

Then $`l=r\times s'`$ is nonzero, has length $`O(B/Y)`$ and satisfies $`p\mid l\cdot r^{[2]}`$. For each $`l`$ there are $`O(1)`$ choices of $`s'`$. Each allows a range of width $`O(1/(BY))`$ for $`\alpha`$ and at most one pair $`(t,\sigma)`$. Each $`l`$ therefore contributes at most $`O(XY^2/B)`$ to $`F_p`$.

If $`l\cdot r^{[2]}\ne0`$, this integer is bounded in absolute value by a fixed power of $`n`$, so a random $`p`$ divides it with probability at most $`n^{o(1)}/X`$. If the dot product vanishes, $`l`$ lies in a one-dimensional lattice with $`O(B/(YM))`$ possible nonzero vectors in range. Thus the average contribution in the independent case is

```math
\ll n^{o(1)}\frac{XY^2}B
\left[\frac1X\left(\frac B{Y\ell}+\frac B{Y^2}\right)+\frac B{YM}\right]
\ll n^{o(1)}(1+Y/\ell+P_0/M).
```

By (2) and $`Y^2\le P_0`$, the sum over $`r`$ is $`n^{o(1)}O(B^3+P_0 B^2)`$.

**Exceptions.** The events $`p\mid g`$ and linear dependence modulo $`p`$ each have probability at most $`n^{o(1)}/X`$. For the latter use $`r\times r^{[2]}\ne0`$. After multiplying by this probability the first two terms in (3) are covered by the bounds already obtained. To handle the last term, distinguish the following cases.

- In the dependent case, primitivity gives $`r^{[2]}\equiv t r`$ with $`t\ne0`$. Each component is congruent to either $`0`$ or $`t`$. A component or a difference of components is a multiple of $`p`$, giving $`p\ll B`$. Once we choose a component with nonzero residue, each of the other two components is restricted to two residues. This gives $`O(B^3/X^2)`$ choices for fixed $`p`$ and a contribution of $`O(P_0^2 B^2/X^2)=O(P_0 B^2)`$.
- If $`p\mid g`$, then $`g\gg X`$. Even counting all $`r`$, the contribution is $`n^{o(1)}O(P_0^2 B^2/X)`$. Summing with $`B\le N/g`$ and $`g\gg X`$ gives $`n^{o(1)}O(P_0^2N^2/X^2)\le n^{o(1)}O(P_0 N^2)`$.

Summing all other terms over $`g`$ and the dyadic ranges $`B\le N/g`$ gives $`n^{o(1)}O(N^3+P_0 N^2)`$. Dividing by $`P_0^3`$ proves (1).

**Pruning high lines.** On any line of height $`h>n^\kappa`$, if the mass of a single role exceeds $`n^{-\theta}`$, remove all sites of that role on the line. To lose the pivot we need $`\gg n^{1-\theta}/P_0\to\infty`$ other sites of the same role to pass. With $`N\ll n/h`$, apply Markov's inequality to (1) and sum over $`O(h)`$ directions per height. Conditional on the pivot passing, its probability of removal is

```math
\ll n^{3\theta+o(1)}
\sum_{n^\kappa < h\le n}\left(h^{-2}+\frac{P_0}{nh}\right)=o(1).
```

Since the number of roles is fixed, the total load of each high line after pruning is $`O(n^{-\theta})`$.


## 5. Variance in low directions and truncation in high directions

Conditional on the pivot passing, fix the primes, the forms and $`W(z),\Theta`$. On a fixed portion of a line through the pivot, excluding the pivot itself, write $`B^0`$ for the original mass and $`B'`$ for the mass immediately after filtering. For $`h\le n^\kappa`$ we have

```math
\mathbb E B'=B^0,\qquad \mathrm{Var}\,B'\ll n^{e_*-1} L/h. \qquad\text{(4)}
```

Indeed, within a single role the normalized pass indicator is a translate of the periodic interval density $`f_t(u)=\mathbf 1_{\{\|u\|_{\mathbb R/\mathbb Z}\le t\}}/(2t)`$ with half-width $`t=R_x/p_{C_x}`$. Its Fourier coefficients are $`O((1+t|l|)^{-1})`$. Write two displacements as $`giD,gbD`$, where $`D`$ is primitive, $`g>0`$, $`0<|i|\le b`$, $`i\ne b`$ and $`(i,b)=1`$. Orient $`D`$ toward the farther site, with a fixed convention for equal distances. Since $`D\cdot V/p_{C_x}`$ is uniform modulo one, the absolute covariance of the two multipliers satisfies the bound

```math
\le\sum_{l\ne0}|\widehat f_t(bl)\widehat f_t(-il)|
\ll \frac1{t\sqrt{b|i|}}
```

The last bound follows by Cauchy–Schwarz. Summing over $`i`$ costs $`O(1/t)`$. With $`N=\lfloor n/h\rfloor`$, sum over $`g\le N/b`$ and then over $`b`$ to obtain $`O(NL/t)`$. Add the diagonal contribution $`O(N/t)`$ and multiply by the pair weight $`O(n^{-2})`$. Combining roles by Cauchy–Schwarz gives (4).

Remove all sites of a low line if its mass immediately after filtering exceeds its original mass by more than $`n^{-s}`$. The pivot's own change is $`O(n^{e_*-1})=o(n^{-s})`$. Summing Chebyshev's inequality over all low directions gives removal probability $`O(n^{e_*-1+\kappa+2s}L)=o(1)`$. Applied to the earlier sites, (4) gives variance $`o(h^{-2})`$ uniformly. Hence $`B^0=O(1/h)`$ gives $`\mathbb E|(B')^2-(B^0)^2|=o(h^{-2})`$. It follows that the risk from pairs in low directions is at most its original value plus $`o_{\Pr}(L)`$. The original sum of individual squares costs only $`O(1)`$ over all directions.

For each high direction truncate the earlier-pair risk $`X_D`$ before pruning to $`Y_D=\min(X_D,Cn^{-2\theta})`$. By Section 4 we may choose $`C`$ large enough that the contribution after pruning is at most $`Y_D`$. Write $`\mathcal F`$ for the conditioning information above. Given $`\mathcal F`$, the variables $`Y_D`$ for distinct unoriented directions are pairwise independent. Thus

```math
\mathrm{Var}\left(\sum_D Y_D\mid\mathcal F\right)
\le C n^{-2\theta}\sum_D\mathbb E[X_D\mid\mathcal F].
```

Section 6 shows that the sum on the right has mean $`O(L)`$ conditional on the pivot passing. Hence after pruning the contribution from high directions is at most $`\sum_D\mathbb E[X_D\mid\mathcal F]+o_{\Pr}(L)`$. We require no independence between pruning decisions in different directions.

## 6. Multipliers for two earlier sites and averaging over directions

Write two sites preceding the pivot $`z`$ as $`z+giD,z+gbD`$ in the order of Section 5. Let their roles be $`x,y`$ and set $`k=b-i`$. Restrict to $`h>n^\kappa`$. The original pair weight $`m_D`$ is $`O(n^{-2})`$. Since the height of the direction is at most $`H=n/(bg)`$, we have

```math
M_{ibg}=\sum_D m_D\ll(bg)^{-2},\qquad
\sum_g M_{ibg}\ll b^{-2}. \qquad\text{(5)}
```

Set the weight to zero for ineligible directions. When summing over $`i,b,g`$, first fix the role pair. Put $`R_*=\max(R_x,R_y)=n^{-d}`$. Write $`\mathcal D_{ib}`$ for the density modulo one of the sum of two independent uniforms on centered intervals of half-widths $`bR_x,|i|R_y`$. This density has mean one and is supported on $`\|w\|_{\mathbb R/\mathbb Z}\le bR_x+|i|R_y`$. The bound on a periodized interval density gives

```math
\sup \mathcal D_{ib}\le 1+\frac1{2\max(bR_x,|i|R_y)}.
```

### 6.1 Earlier sites with different moduli

Suppose $`C_x\ne C_y`$ and $`p_{C_x}\nmid gi,\ p_{C_y}\nmid gb`$. Fix the fractional part of $`D\cdot V`$. The residues of its integer part modulo the two primes are independent and uniform. Averaging over the integer lifts removes the integer offsets, leaving two periodic interval densities with half-widths $`R_x,R_y`$. Integrating over the fractional part and using $`(i,b)=1`$, we find that the conditional mean of the product of multipliers is exactly

```math
\mathcal D_{ib}(w),\qquad
w=kW(z)-b\Theta_{C_x}+i\Theta_{C_y}\pmod1 . \qquad\text{(6)}
```

Indeed, integrating the product of the two periodic functions leaves only the Fourier frequency pairs $`(bl,-il)`$.

**Phase and resonance.** Write $`w=m\vartheta+r+ks_v`$ modulo one, where

```math
m=kC_v-bC_x+iC_y,\qquad r=kr_{C_v}-br_{C_x}+ir_{C_y}.
```

If $`m=0`$, the three indices are distinct and $`i/b=(C_x-C_v)/(C_y-C_v)`$ implies $`b\le q`$. Hence

```math
r=\frac{b(C_x-C_v)(C_y-C_x)}{2(q+1)^3+1},\qquad 0<|r|<1/2.
```

Since there are only finitely many possibilities, the three sites cannot all pass for sufficiently large $`n`$. This follows from the necessary condition obtained by reducing the two tests modulo one, so it holds even in the exceptional divisibility cases. For $`m\ne0`$, the integer coefficient matrix of $`W(z),D\cdot V,\Theta`$ in the tests for the pivot and the earlier sites has determinant $`\pm gm`$. Surjectivity on the torus of period $`P`$, followed by projection to the respective moduli, makes the three phases independent and uniform even with the constants and quadratic forms fixed. Thus when we condition only on the pivot passing, the mean product of the multipliers is one.

If $`p=p_{C_x}`$ divides $`gi`$, use $`\sum_{g:\,p\mid g}g^{-2}=O(p^{-2})`$ and count $`O(b/p)`$ choices with $`p\mid i`$. If $`p=p_{C_y}`$ divides $`gb`$, the case $`p\mid g`$ is the same and for $`p\mid b`$ we count $`O(b)`$ choices at that $`b`$. By (5) the total expected cost of these exceptions is $`O(\sum_{c=C_x,C_y}(1+L)/p_c)=o(1)`$.

### 6.2 Earlier sites sharing a modulus

Suppose $`C_x=C_y=c`$, and put $`p=p_c`$ and $`T=n^{\max(w_x,w_y)}`$. Absorb the linear term of $`Q_c(z+tD)`$ into the uniform slope and set $`\sigma=g^2Q_c(D)\bmod p`$. For each earlier site take the signed residual in the filter test, divide by $`p`$ and reduce modulo one. The resulting phases $`X,Y'`$ satisfy

```math
bX-iY'=\frac{k(W(z)-\Theta_c-Q_c(z))+ibk\sigma}{p}\pmod1
```

We can express the right side in terms of $`W(z)-q_z`$, so the phase residual can be held fixed when averaging over the forms. Given $`Y'`$, the $`b`$ roots for $`X`$ are equally spaced and equally likely. This relation defines the conditional mean $`F(\sigma)`$ of the product of multipliers even at residue zero. Counting roots gives

```math
0\le F(\sigma)\le1+\frac p{2bR_x}\le1+\frac{pT}{2b}.
```

If $`p\nmid ibk`$, averaging over all residues yields $`bp`$ equally spaced roots. Using the interval densities after multiplying both phases by $`p`$, we get

```math
\overline F=p^{-1}\sum_\sigma F(\sigma)
=\mathcal D_{ib}\big(k(W(z)-\Theta_c)\big)\le1+\frac T{2b}. \qquad\text{(7)}
```

For terms with $`p\mid gibk`$, use the first bound on $`F(\sigma)`$. If $`p\mid g`$, we gain a factor $`p^{-2}`$ in the sum over $`g`$ in (5). If $`p\mid ibk`$, we have $`b\ge p/2`$ and $`O(1+b/p+b\mathbf1_{p\mid b})`$ possible values of $`i`$ for each $`b`$. The cost is therefore $`O(1+(1+L)/p+T/p)=O(1)`$, using $`w_x,w_y\le a_c`$.

**Before adding the zero residue.** From now on suppose $`p\nmid gibk`$. If $`C_v=c`$ and

```math
bR_x+|i|R_y+kR_v<1 \qquad\text{(8)}
```

then the linear combination of the three residuals has absolute value less than one and cannot be congruent to the nonzero residue $`ibk\sigma`$ modulo $`p`$. Anisotropy guarantees that the actual $`\sigma`$ is nonzero. We discard this term first, since replacing the multiplier by the average (7) including zero would lose this cancellation.

For the remaining terms with $`C_v=c`$, at least one of the three half-widths $`bR_x,|i|R_y,kR_v`$ is at least $`1/3`$. Averaging (7) over the pivot residual gives the value at zero of the convolution of three periodic interval densities, which is $`O(1)`$. For $`C_v\ne c`$ the argument is uniform modulo one, giving mean one. For anisotropic forms, $`\sigma`$ is uniform among nonzero residues, so $`p/(p-1)`$ times (7) bounds the mean from above. Combining the cases of equal and different moduli with (5) gives the mean bound $`O(L)`$ needed in Section 5.

### 6.3 Two ranges for the number of directions

Take $`0<\xi<\eta`$ with $`2\xi<1-e_*`$. Apart from the exceptions already handled, the terms with $`g>n^\xi`$ have expected cost $`O(Ln^{-\xi})`$. For pairs sharing a modulus we may therefore restrict to $`g\le n^\xi`$.

**The range $`b\le T n^\xi`$.** We have $`H/p\gg n^{1-e_*-2\xi}`$. For each nonzero residue $`\sigma`$, the original weight summed over directions giving that residue satisfies the uniform bound

```math
\le \frac{M_{ibg}+\omega_n/(bg)^2}{p-1},\qquad \omega_n=o(1), \qquad\text{(9)}
```

Here is the argument. In the plane of direction vectors $`D`$ the weight is constant on each of a bounded number of polygonal pieces of diameter $`O(H)`$. For a piece of area $`S`$, count primitive points in a fixed nonzero vector residue class modulo $`p`$ from above. Exclude common factors only for primes up to $`\sqrt L`$. Their product is $`n^{o(1)}`$ and coprime to $`p`$. For each divisor $`l`$ of this product, the lattice spacing is $`pl`$ and the boundary error is $`O(1+H/(pl))`$. Inclusion-exclusion gives the upper bound

```math
(6/\pi^2+O(L^{-1/2}))S/p^2+n^{o(1)}(1+H/p).
```

An invertible change of variables and scalar multiplication turn an anisotropic form into the norm from the quadratic extension field, so each nonzero value has $`p+1`$ preimages. Möbius inversion counts $`6S/\pi^2+O(H\log(2H))`$ primitive points in total. After multiplying the bound for one nonzero value by $`p-1`$, the excess over the total is at most $`O(H^2/\sqrt L+H\log(2H)+n^{o(1)}(p^2+pH))=o(H^2)`$. The same boundary errors apply to degenerate pieces. Multiplying by the original weight $`O(n^{-2})`$ yields (9). Omitting terms already discarded by (8), multiply (9) by $`F`$ and sum. The upper bound is $`p/(p-1)`$ times $`(M_{ibg}+\omega_n/(bg)^2)\overline F`$. The preceding mean estimates bound the sum of the errors by $`o(L)`$ in expectation.

**The range $`b>T n^\xi`$.** We dispense with (9) here. Fix the pivot phase using the common lift of Section 3. First average over all quadratic forms with three independent uniform coefficients. Evaluations in two directions that are nonparallel modulo $`p`$ are independent and uniform. For any given direction, fixing one coordinate at a time shows that $`O(H^2/p+H)`$ candidates have parallel residues. Each direction is primitive, so its residue vector is nonzero. By (7) we have $`\overline F\le1+o(1)`$ and $`\mathbb E F^2\ll 1+pT/b`$. Thus for $`S'=\sum_D m_D F(g^2Q_c(D))`$ we have

```math
\mathbb E S'=M_{ibg}\overline F,\qquad
\mathrm{Var}\,S'\ll(bg)^{-4}(1+pT/b)(1/p+1/H).
```

Since $`H>n^\kappa`$, $`T/b < n^{-\xi}`$ and $`pT/(bH)=gpT/n\ll n^{\xi+e_*-1}`$, the product of the last two factors is $`o(1)`$. Over the odd prime field the probability that the leading coefficient is nonzero and the discriminant is a nonsquare is $`(p-1)^2/(2p^2)`$. Even after conditioning again on anisotropy, the mean absolute deviation from the original mean is $`o(1)/(bg)^2`$. Summing gives $`o(L)`$. In this range it suffices to recover the original contribution as an upper bound up to that error. Since $`\lambda\le\max(w_x,w_y)`$, this range contains none of the small $`b`$ to be discarded in the next section.


## 7. When small coefficients make no contribution

Fix the role pair and put $`\lambda=\lambda_{v;xy}`$ and $`J=\lfloor n^{\lambda-\xi}\rfloor`$. Exceptional divisibility cases have already been charged separately. A necessary condition for any term with $`b\le J`$ to contribute is $`\|w\|_{\mathbb R/\mathbb Z}\le2JR_*`$. We distinguish three cases by the modulus indices.

- **$`C_x=C_y=C_v`$.** Here $`w=ks_v`$. If $`w_v\ge d/2`$, then $`\lambda=\min(w_v,d)`$, so $`2J(R_*+R_v)=o(1)`$ and (8) removes all such terms. If $`w_v < d/2`$, we have $`\lambda=d/2`$. For each $`1\le k\le2J`$, count the copies of the target interval, repeated with period one, that meet an interval of length $`2kR_v`$. The probability of the union is $`O(J^2R_*+JR_*\log(2J)/R_v)=o(1)`$.
- **$`C_x=C_y\ne C_v`$.** Here $`w=k((C_v-C_x)\vartheta+r_{C_v}-r_{C_x}+s_v)`$ is uniform modulo one for each $`k`$. Summing over $`k`$ gives $`O(J^2R_*)=o(1)`$.
- **$`C_x\ne C_y`$.** Section 6 excluded $`m=0`$. Counting all $`(i,b)`$ gives $`O(J^3R_*)`$. Alternatively, enlarge the target to allow for $`ks_v`$. There are $`O_q(J)`$ choices of $`m`$, and the common denominator $`2(q+1)^3+1`$ allows only a fixed number of values of $`r\bmod1`$. This count gives $`O_q(J^2(R_*+R_v))`$. Using the first or second bound according to which term attains the maximum in $`\lambda=\max(d/3,\min(w_v,d)/2)`$ gives $`o(1)`$.

The last count requires control of the number of constant terms remaining for fixed $`m`$. A fixed common denominator for the rational shifts suffices. The proof does not rely on a finite numerical approximation for any particular denominator.

## 8. Recovering the original weights for large coefficients

Consider $`b\ge n^{\lambda+\xi}`$ and $`|i|\ge\zeta b`$, where $`\zeta>0`$ is a small fixed constant. Omit terms already handled in Section 6. By (5) and the mean bounds conditional on the pivot passing, the transition band $`n^{\lambda-\xi}\le b\le n^{\lambda+\xi}`$ and the terms with $`|i|<\zeta b`$ cost $`O(1+(\xi+\zeta)L)`$ in expectation. We now bound the upper error when replacing the multiplier by one.

### 8.1 At least two moduli among the three sites

Take a dyadic interval $`B\le b<2B`$, truncating the end intervals if needed. Write $`0\le c_{ib}\ll B^{-2}`$ for the original weights summed over $`g`$. With the primes fixed these weights are independent of the phases. Set aside the extra terms in (9), whose total is $`o(L)`$ in expectation. The sum of interest and the Fourier coefficients of each density are

```math
S=\sum_{i,b}c_{ib}(\mathcal D_{ib}(m\vartheta+r+ks_v)-1),\qquad
\widehat{\mathcal D}_{ib}(l)=\widehat f_{R_x}(bl)\widehat f_{R_y}(-il).
```

The coefficients have absolute value $`\ll_\zeta (1+BR_*|l|)^{-1}`$. Using both factors bounds the tail $`|l|>n^5`$ by $`O_\zeta((B^2R_xR_y n^5)^{-1})=o(n^{-3})`$. We now restrict to $`0<|l|\le n^5`$.

**Case $`\lambda=d/2`$.** Fix $`s_v`$ and apply Parseval's identity in $`\vartheta`$. By the divisor bound, each output frequency $`ml\ne0`$ admits $`n^{o(1)}`$ factorizations. For a given $`m`$ there are $`O_q(B)`$ pairs $`(i,b)`$ because at least one coefficient in the linear form is nonzero. Cauchy–Schwarz and the count of $`O(B^2)`$ pairs in total give

```math
\mathbb E|S|^2\ll_\zeta n^{o(1)} B\,B^{-2}
 \sum_{l\ne0}(1+BR_*|l|)^{-2}
\ll_\zeta n^{o(1)}B^{-2}R_*^{-1}\le n^{-2\xi+o(1)} .
```

**Case $`\lambda < d/2`$.** Here $`C_x\ne C_y`$ and $`w_v < d`$. Substituting $`k=b-i`$ gives $`m=k(C_v-C_y)+b(C_y-C_x)`$, so $`(m,k)`$ determines $`(i,b)`$ uniquely. This holds even if the pivot shares a modulus with one of the two earlier sites. For fixed $`m,l`$, the frequencies $`k`$ in the variable $`ls_v`$ are distinct. Covering an interval of length $`2|l|R_v`$ by whole periods bounds the mean square by $`1+1/(2|l|R_v)`$ times its one-period average. We can therefore replace the factor $`O_q(B)`$ above by this bound, obtaining

```math
\mathbb E|S|^2\ll_\zeta n^{o(1)}B^{-2}
\left((BR_*)^{-1}+R_v^{-1}\right)\le n^{-2\xi+o(1)} .
```

We absorbed a harmonic sum into $`n^{o(1)}`$ and used $`3\lambda\ge d`$ and $`2\lambda\ge w_v`$. In both cases, summing the root mean squares over $`O(L)`$ intervals gives $`o(1)`$.

### 8.2 All three sites share a modulus

If $`w_v\ge d`$, then $`\lambda=d`$ and the bound $`\mathcal D_{ib}\le1+1/(2\zeta bR_*)=1+o(1)`$ suffices. Now assume $`w_v < d`$. We have $`bR_v\ge n^\xi`$ and $`b^2R_*\ge n^{2\xi}`$. The frequency in $`\vartheta`$ is zero, so we estimate directly in $`s_v`$.

Fix $`b,g`$. For each direction $`D`$, the role of $`z+giD`$, its precedence relative to the pivot and its density are constant on each of a bounded number of intervals in $`i`$. Möbius inversion expresses the indicator of $`(i,b)=1`$ as a signed sum of indicators of $`n^{o(1)}`$ arithmetic progressions. To impose $`p\nmid i(b-i)`$, subtract the intersections of each progression with at most two residue classes. For each resulting progression $`\mathcal P`$ on which $`i`$ has fixed sign, we claim

```math
\mathbb E_{s_v}\left|\sum_{i\in\mathcal P}
   (\mathcal D_{ib}((b-i)s_v)-1)\right|
\ll_\zeta L^2\left(\frac1{bR_*}+\frac1{R_v}\right)+o(1). \qquad\text{(10)}
```

To prove this, consider an exponential sum of frequency $`l\ne0`$ over any contiguous part of the progression with common difference $`q'`$. Its absolute value is bounded by a constant times

```math
\min(b,\|lq'(s_v+c)\|_{\mathbb R/\mathbb Z}^{-1})
```

The integral over one period of the minimum as a function of its phase is $`O(L)`$, so its average over $`s_v`$ is $`O(L(1+1/(|l|R_v)))`$ uniformly in the shift $`c`$. If $`|l|bR_y\le1`$, the function $`\widehat f_{R_y}(-il)`$ is bounded and has total variation $`O(1)`$ in $`i`$, so we may use summation by parts. If $`|l|bR_y>1`$, expand the sine into two exponentials and apply summation by parts to $`1/i`$ with $`c=\pm R_y`$. Using $`|i|\ge\zeta b`$ and the bound on $`\widehat f_{R_x}(bl)`$, the contribution of each frequency is

```math
\ll_\zeta L\min(1,(|l|bR_*)^{-1})\left(1+\frac1{|l|R_v}\right).
```

Summing over $`1\le |l|\le n^5`$ gives (10). For the tail the two Fourier coefficients give $`O_\zeta((bR_xR_y n^5)^{-1})=o(1)`$.

There are $`O((n/(bg))^2)`$ directions and each weight is $`O(n^{-2})`$. Hence for fixed $`b,g`$ the mean absolute error is

```math
\ll\frac{n^{o(1)}}{(bg)^2}
\left(\frac1{bR_*}+\frac1{R_v}+o(1)\right)
=o(1)\frac{b}{(bg)^2}.
```

Here we used the lower bounds on $`b^2R_*`$ and $`bR_v`$. The sum over $`b,g`$ is still $`o(L)`$.

## 9. Retained mass and the sweep lemma

Since $`gbh\le n`$, any height $`h>n^{1-\lambda+\eta}`$ forces $`b\le n^{\lambda-\eta}`$. These directions are high by the choice of $`\kappa`$. Since $`\xi<\eta`$, Section 7 allows us to discard their contribution with probability tending to one. Sections 5, 6 and 8 bound the remaining contribution from above by the original sum over pairs in the corresponding range, up to the errors estimated there. To make the treatment of the transition band explicit, write $`R_z^{\rm cut}`$ for the earlier-pair risk at the pivot after pruning and set

```math
B_z=\sum_{x,y}(1-\lambda_{v;xy}+\eta)\langle J_x,J_y\rangle
```

Using the height cutoff from Section 2, Markov's inequality gives, for any fixed $`t>0`$,

```math
\limsup_{n\to\infty}\sup_z
\Pr\big(R_z^{\rm cut}>(B_z+t)L\mid z\ {\rm passes}\big)
\le C(\xi+\zeta)/t .
```

The constant $`C`$ on the right comes from the mean bound on the transition band and is independent of $`\xi,\zeta`$. Since the left side is independent of both auxiliary cutoffs, letting $`\xi,\zeta\downarrow0`$ now gives zero. Choose $`t`$ smaller than half the uniform slack retained in Section 1. Remove any pivot exceeding the threshold above. This cannot increase any other pivot's risk or any line load.

The conditional probability of removing a site given that it passes is uniformly $`o(1)`$. The product of the pass probability $`O(n^{-e_v})`$ and the multiplier on passing $`O(n^{e_v})`$ is bounded. Thus the expected mass removed is $`o(n)`$. By the variance estimate of Section 3 and Markov's inequality, for every sufficiently large $`n`$ there is a realization with total mass $`n\int f+o(n)`$ after filtering and pruning. For instance, the expected absolute error in the mass divided by $`n`$ tends to zero, so we may take a realization with absolute error in that ratio at most twice its expectation.

**[Sweep lemma](source/theory/layered.tex#L253-L340) used here.** Suppose we have a fixed order and an array $`m`$ of total mass $`O(n)`$. The site exponents $`\alpha_v`$ belong to a fixed finite set with minimum $`\alpha_*>0`$. Let $`0<\chi<\alpha_*/4`$. For a sufficiently small fixed $`\epsilon>0`$, assume the following bounds hold at each positive-mass site and on every line.

```math
m_z\le Cn^{-\alpha_v},\qquad A_\ell(m)\le2-\epsilon,\qquad
A_\ell(m)\le C(h^{-1}+n^{-\chi}),\qquad
R_z(m)\le(\alpha_v-2\epsilon)L
```

Then there is a random set with no three collinear and expected size $`\sum_zm_z-o(n)`$.

Here $`\alpha_*=1-e_*`$. On low lines we have the original $`O(h^{-1})`$ bound plus $`n^{-s}`$, and on high lines we have $`O(n^{-\theta})`$. The hypotheses of Section 1 and the discretization in Section 2 leave positive capacity slack. Choose $`\epsilon<\min(\chi,\alpha_*-4\chi)`$ small enough to fit within the remaining capacity and risk margins. All four hypotheses then hold. Some realization has size at least the expectation, giving $`\liminf F(n)/n\ge\int f`$.

**Application to the 1.57802 draft.** Assuming the [geometric bounds and certificate for the corrected table](PROOF.md), we have $`\int f=4039731200025609/2560000000000000>1.57802`$. Thus the claim is that $`F(n)\ge\lceil1.57802n\rceil`$ for every sufficiently large $`n`$. We give no effective starting size.
