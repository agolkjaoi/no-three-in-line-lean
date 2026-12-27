# A finite reduction for the 1.57802 no-three-in-line design

**Local mathematical draft, 27 December 2026. Difference-set and score revision.** AI-assisted and unrefereed. This paper starts with a geometric enclosure as input. It proves the transfer to a legal grid set for fixed data of the type used by the [corrected design](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/PROOF.md). The external enclosure calculation remains a separate computational obligation. The arguments below have not been formalized in Lean.

Let $`F(n)`$ be the maximum size of a subset of $`\{0,\ldots,n-1\}^2`$ meeting each line at most twice. Three facts suffice.

1. A finite slope comparison bounds the original mass of earlier pairs up to a height cutoff.
2. A random filter realizes that cutoff with small loss at each passing site. A second moment on a finite grid and a difference set provide simultaneous shifts of the large coefficients.
3. A deterministic score converts the surviving masses to a legal set. A line alarm affects only sites on the line. Pair alarms affect their two endpoints.

Everything needed to combine these facts is in this file. The board size still tends to infinity. “Finite” refers to each experiment and the arithmetic of the geometric input. In particular we use real inequalities for logarithms, powers and asymptotic estimates, and Bertrand's postulate for primes.

## A. Statement and assembly

On the unit square let $`f`$ be a fixed bounded nonnegative piecewise constant density extended by zero. Give the positive support a deterministic total order and finitely many roles. Require a finite polygonal partition for the roles and values. For each pivot require that the earlier part of each role at each density value has uniformly bounded polygonal complexity. Disjoint pieces may include lower dimensional strata with prescribed boundaries. What the proof uses is the grid approximation for the entire density and a uniform interval count along lines, including slope charts at fixed signed radius. The two piecewise affine clocks with lexicographic ties in the corrected design give this structure by intersecting the fixed pieces with affine half-planes and tie sets.

Each role $`x`$ has a label $`C_x\in\{1,\ldots,q\}`$, modulus exponent $`a_{C_x}`$ and width exponent $`0 < w_x\le a_{C_x}`$. Put $`e_x=a_{C_x}+w_x`$, $`e_*=\max_x e_x<1`$, $`\alpha_x=1-e_x`$ and $`\alpha_*=1-e_*`$. For pivot role $`v`$ and predecessor roles $`x,y`$ write $`d=\min(w_x,w_y)`$ and set

```math
\lambda_{v;xy}=
\begin{cases}
\max(d/2,\min(w_v,d)) & C_x=C_y=C_v,
\\ d/2 & C_x=C_y\ne C_v,
\\ \max(d/3,\min(w_v,d)/2) & C_x\ne C_y.
\end{cases}
```

Require within each label
```math
\max_{C_x=c} w_x\le2\min_{C_x=c} w_x. \qquad\text{(W)}
```

Write $`\mu`$ for the sum of piece areas times densities. The line and slope hypotheses are these two finite bounds with slack $`\gamma>0`$.

* On every primitive integer direction $`D`$ the full chord, measured in the parameter $`r`$ of $`z+rD`$, has mass at most $`2-\gamma`$.
* At each positive pivot the sum of discounted chord products admits the polynomial upper bounds of Part B with total at most $`2Q(\alpha_v-\gamma)`$ for some fixed $`0 < Q\le\sum_{j=1}^K 1/j^2`$, $`K`$ fixed. The finite mesh bound (M) itself suffices.

**Theorem.** Under these assumptions,
```math
F(n)\ge n\mu-O(n\log\log n/\log n).
```
The constant may depend on the design and slack. With both hypotheses at zero slack one still has $`\liminf F(n)/n\ge\mu`$. Indeed, scale the density by any fixed $`0<\rho<1`$. This scales all line loads by $`\rho`$ and all chord products and their bounds by $`\rho^2`$. Take slack $`\min\{2(1-\rho),(1-\rho^2)\alpha_*\}>0`$ and finally let $`\rho`$ tend to one. No rate at zero slack is used.

**Proof given the three facts.** Sample the centers of the $`n^2`$ board cells, with integer coordinates for arithmetic and center coordinates for geometry. Give site $`z`$ mass $`u_z=f((z+(1/2,1/2))/n)/n`$ and ignore zero masses. Set
```math
L=\log n,\quad r_0=\alpha_*/8,\quad
\kappa=4r_0,\quad \theta=s=\chi=r_0,\quad
\epsilon=\min(r_0,\gamma)/8,\qquad T=\gamma L/8 .
```
All estimates are uniform over pivots. A line of primitive height $`h=\|D\|_\infty`$ is low if $`h\le n^\kappa`$, high otherwise.

**I. Geometry (Part B).** At site $`z`$ of role $`v`$, risk means the sum of products of masses of unordered distinct earlier pairs on lines through $`z`$. Let $`A_z`$ be the original low risk, and $`B_z^{\rm high}`$ the original high risk counting a pair of roles $`x,y`$ only if $`h\le n^{1-\lambda_{v;xy}}`$. All cutoffs exceed $`n^\kappa`$ since $`\lambda\le e_*`$. We have
```math
\sum_z u_z=n\mu+O(1),\qquad
A_z+B_z^{\rm high}\le(\alpha_v-7\gamma/8)L
```
for large $`n`$. Original line loads have slack at least $`3\gamma/4`$.

**II. One passing site (Parts C and D).** Use a single joint filter with pass probabilities $`\pi_z>0`$ and filtered masses $`u_z\mathbf1_{\rm pass}/\pi_z`$. Apply each line's tests locally to these masses and then delete the union of all marked sites. On a low line mark the entire line if its load exceeds the original by more than $`n^{-s}`$.

On each high line treat each role $`x`$ separately. Put $`p=p_{C_x}`$ and $`P_x=p/R_x`$ using the window of D1, so $`P_x\asymp n^{e_x}`$. Set $`m=\lceil n^{1-\theta}/P_x\rceil`$. Mark all passing sites of this role on this line if their number exceeds $`4m`$. Each line and role uses the field before any marks.

Every filtered site has mass $`O(P_x/n)=O(n^{-\alpha_x})`$. Thus every high line keeps mass $`O(n^{-\theta})`$ since $`mP_x/n=O(n^{-\theta})`$ and the number of roles is fixed. All lines have load at most $`2-\epsilon`$ and $`O(1/h+n^{-\chi})`$ for large $`n`$. Lines containing at most one site need only the individual mass bound.

Under the law conditional on $`z`$ passing, the following hold.

* Except with probability $`\delta_z=O(n^{-r_0})`$, the pivot survives both line tests and its pruned low risk is at most $`A_z+T`$.
* Its pruned high risk is at most $`\sum_D Y_D`$, one term per unoriented high direction. Given all data except the slope, these terms are pairwise independent and lie in $`[0,a]`$, $`a=C_1 n^{-2r_0}`$. Their conditional means sum to at most $`M_z`$, a function of the fixed data.
* Except with probability $`\nu_z=O_\gamma(\log L/L)`$, we have $`M_z\le B_z^{\rm high}+T`$.

If the mean bound holds, the conditional variance of the sum is at most $`a M_z`$ since $`Y_D^2\le aY_D`$. Chebyshev bounds the conditional probability of exceeding $`B_z^{\rm high}+2T`$ by $`a(B_z^{\rm high}+T)/T^2`$. Average and add both failure probabilities. No independence with the line tests is needed. On success the risk is at most $`A_z+B_z^{\rm high}+3T\le(\alpha_v-\gamma/2)L`$.

**III. Local sweep (Part E).** Delete simultaneously the sites above this last threshold. Further deletions only decrease risks. The surviving ordered array satisfies
```math
m_v\le Cn^{-\alpha_v},\quad A_\ell\le2-\epsilon,\quad
A_\ell\le C(h^{-1}+n^{-\chi}),\quad R_v\le(\alpha_v-2\epsilon)L ,
\qquad\text{(S)}
```
where $`v`$ now indexes a site, $`A_\ell`$ is its line's load and $`R_v`$ denotes risk in this array. Hence $`F(n)\ge(1-\sigma_n)\sum_v m_v`$ on **every** outcome, uniformly with $`\sigma_n\le\exp(-\Omega(L^{1/3}))`$. Average the inequality. Since the expected final mass at $`z`$ is exactly $`u_z`$ times its conditional survival probability,
```math
F(n)\ge (1-\sigma_n)\sum_z u_z
\left(1-\delta_z-\nu_z-a(B_z^{\rm high}+T)/T^2\right).
```
This proves the theorem. There is no concentration requirement on the total surviving mass. For only the liminf conclusion it suffices in Part E to fix a list length for each desired loss.

## B. One slope mesh

Use the polygonal data with fixed slack $`\gamma>0`$. Sample cell centers and use masses $`f/n`$. Compute the mass parameter $`\mu`$ by multiplying polygon areas by their densities and adding. On a line compute a chord by multiplying the lengths of its parameter intervals by their densities and adding. Include the prescribed boundary values for lines lying in a partition edge. Require the full chord in parameter $`s`$ along $`z+sD`$ to be at most $`2-\gamma`$ for primitive integer $`D`$.

Fix a positive pivot $`z`$ of role $`v`$. Use the four charts $`u(t)=(1,t),(1,-t),(t,1),(t,-1)`$. For each chart and ordered role pair let

```math
G(t)=J_x(z,u(t))J_y(z,u(t)),\qquad
g_h(G)=\frac1h\sum_{j=1}^{h-1}G(j/h),\qquad
\beta_{xy}=1-\lambda_{v;xy}.
```

Here $`J_x`$ is the earlier role-$`x`$ chord in signed radius $`r`$ along $`z+r u(t)`$. Fix an integer $`K\ge1`$ and a number $`0 < Q\le S_K=\sum_{k=1}^K k^{-2}`$. The only angular input on board $`n`$ is

```math
\sum_{u,x,y}\beta_{xy}g_n(G)
\le 2Q(\alpha_v-\gamma)+C/n . \qquad\text{(M)}
```

The mesh constant is uniform over boards and pivots. This is one finite inequality per pivot, with no gcd restriction. Below we give a way to certify it for all $`n`$ at once.

### Proof

An interval of length $`b`$ contains $`b/d+O(1)`$ points of a mesh of step $`d`$, with any endpoint convention. On a line through a site the board points have step $`D/n`$ by primitivity. Thus the original line load equals its full chord plus $`O(1/n)`$ using $`d=1/n`$. The earlier mass on a pivot line in role $`x`$ equals $`J_x/h+O(1/n)`$ using $`d=h/n`$, where $`h=\|D\|_\infty`$ and $`u=D/h`$ up to sign. The total board mass is $`n\mu+O(1)`$ since only $`O(n)`$ cells touch polygon edges.

**Compare two meshes.** For any positive integers $`h,n`$,

```math
|g_h(G)-g_n(G)|\le C_0(1/h+1/n). \qquad\text{(2)}
```

For either role replace the chord at any slope by
```math
n^{-1}\sum_{a=-n}^{n-1} f_{ < z,x}(z+(a/n)u(t))
```
where the subscript restricts to earlier sites of that role. This costs $`O(1/n)`$ uniformly by interval counting. Expand the product. At each fixed pair of radii the integrand is a bounded step function of slope with bounded piece count since both sampled positions move affinely. This includes singleton pieces. The two slope meshes assign each interval masses differing by $`O(1/h+1/n)`$. The sum of the weights in the product is $`4`$, proving (2). This argument works for any two finite positive sampling rules with these interval errors.

**Count only from above.** Put $`X=n^{\beta_{xy}}`$. Let $`P(X)`$ sum $`G(j/h)/h^2`$ over $`h\le X`$, $`0 < j < h`$, $`\gcd(j,h)=1`$. Each such pair gives $`K`$ distinct pairs $`(kj,kh)`$ with the same slope, and $`k`$ is recovered as the gcd. By nonnegativity and (2),

```math
Q P(X)\le S_K P(X)
\le\sum_{h\le KX}\frac{g_h(G)}h
\le \beta_{xy}g_n(G)\log n+O(1).
```

Indeed $`\sum_{h\le KX}1/h\le1+\log K+\beta_{xy}\log n`$, $`\sum_{h\le KX}1/h^2\le2`$ by telescoping, and $`(1+\log n)/n`$ is bounded. $`K`$ is fixed.

The cutoffs are symmetric in $`x,y`$ and include every low direction. Count unordered earlier pairs by half the ordered product, keeping the diagonal for an upper bound. The axes and diagonals cost $`O(1)`$. Replacing board chords by $`J_x/h`$ costs $`O(1/(nh)+1/n^2)`$ per direction, hence $`O(1)`$ over $`O(h)`$ directions per height up to $`n`$. Therefore (M) gives

```math
A_z+B_z^{\rm high}\le \tfrac12\sum_{u,x,y}P(n^{\beta_{xy}})+O(1)
\le(\alpha_v-\gamma)\log n+O(1).
```

This gives the required $`7\gamma/8`$ margin for large $`n`$.

### From a finite enclosure to (M)

On each chart let bounded quadratics $`a+b s+c s^2`$, $`s=(t-l)/(r-l)`$, majorize $`\sum_{x,y}\beta_{xy}G(t)`$ on bins $`(l,r)`$ partitioning the chart up to finitely many points. Use uniform bounds on coefficients, bin count and exceptional point count. It suffices that the sum over all charts and bins of

```math
(r-l)(a+b/2+c/3)
```

is at most $`2Q(\alpha_v-\gamma)`$. Refine to common bins and divide each bin into $`n`$ equal subintervals. In each $`[a,b]`$ assign masses $`4(b-a)/7`$ and $`3(b-a)/7`$ to $`(3a+b)/4`$ and $`(a+5b)/6`$. Direct expansion gives the normalized moments $`1,1/2,1/3`$ in the subinterval coordinate, so the weighted sum for each quadratic is exactly the displayed expression after summing over its bin. For any interval only subintervals touching an endpoint can contribute a discrepancy, hence the error is $`O(1/n)`$. Isolated exceptions also cost $`O(1/n)`$. The comparison just proved transfers the bound to $`g_n`$, yielding (M).

For the [corrected design](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/PROOF.md) take the rational $`p_0=314159265358979/10^{14}`$ used in the [direct](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/driver.py) and [shared](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/shared.py) calculations and put $`Q_0=p_0^2/6`$. In Part F we use the verifier's extra coefficient margin to take
```math
K=10^9,\qquad Q=Q_1=\frac{164493406}{10^8},\qquad
\gamma=\frac1{2\cdot10^9}.
```
Only three initial terms need be evaluated. For $`k\ge1`$ put
```math
P(k)=21k^4+35k^2+4,\qquad
R(k)=\frac1k+\frac1{2k^2}+\frac{105k^2+154}{30kP(k)} .
```
Clearing denominators gives
```math
k^{-2}-R(k)+R(k+1)=\frac{120}{k^2(k+1)^2 P(k)P(k+1)}>0 .
```
The last summand in $`R(k)`$ is at most $`1/(6k^3)`$ by $`k^2(105k^2+154)\le5P(k)`$, so $`R(K+1)<1/K`$. Hence
```math
S_K\ge S_3+R(4)-R(K+1)>
\frac{1172509}{712800}-\frac1K
=Q_1+\frac{1649}{891000000000}.
```
No estimate of $`\pi`$ enters the argument.

## C. Counting in integer ticks

Write $`I_r=[-r,r)`$ and $`\|t\|`$ for distance to the nearest integer. A uniformly shifted grid $`A+j/M`$ modulo one, with $`j`$ uniform modulo $`M`$ and $`A`$ fixed, hits $`I_t`$ with probability exactly $`2t`$ when $`0 < t<1/2`$ and $`2Mt`$ is integral. This is unchanged on replacing $`j`$ by $`cj`$ for a unit $`c`$ modulo $`M`$. Call this the single test (A1).

For integers $`N,r,s>0`$ and $`w`$ let
```math
D_N(r,s;w)=\frac N{4rs}\#\{(x,y)\in\mathbb Z^2\cap(I_r\times I_s):x-y\equiv w\pmod N\}.
```
Fix the coordinate in the shorter interval and count in the other. Each count differs from its interval length divided by $`N`$ by at most one. Thus
```math
|D_N-1|\le \frac{N}{2\max(r,s)},\qquad
D_N>0\ \Longrightarrow\ \|w/N\|\le(r+s)/N. \qquad\text{(W1)}
```
The value is exactly one if either length is divisible by $`N`$. Splitting congruence classes gives, for every positive integer $`p`$,
```math
\frac1p\sum_{j=0}^{p-1}D_{pN}(r,s;w+jN)=D_N(r,s;w). \qquad\text{(C)}
```
In particular, for $`G=B_0 M`$, shifting $`w`$ by $`B_0cj`$ and averaging modulo $`M`$ gives one for a unit $`c`$ if $`B_0\mid 2r`$. Also, if $`w`$ changes by $`e`$ ticks modulo $`N`$, moving $`x`$ by $`e`$ or $`y`$ by $`-e`$ injects every old pair into the new count provided the corresponding radius increases by at least $`|e|`$ and the other does not shrink. Only the ratio of the new area to the old is lost in normalization.

**Two tests.** Let $`M\mid N`$, $`a\ne0`$, $`b>0`$, $`\gcd(a,b)=1`$. Use the two phases $`aj/M+A,bj/M+B`$ modulo one and half-widths $`0 < t,u<1/2`$. Suppose $`NbA,NaB,r=Nbt,s=N|a|u`$ are integers. Put $`w=N(bA-aB)`$ and $`H=|a|bN/M`$. Then
```math
\frac{\Pr_j(\text{both pass})}{4tu}
\le D_N(r,s;w)+\frac{2+2(r+s+H)/N}{2Mtu}. \qquad\text{(B)}
```

For each passing $`0\le j < M`$ let $`m,l`$ be the unique integers placing the residuals in the two half-open windows. For every $`0\le h < H`$ assign the integer pair
```math
X=Nb(aj/M+A-m)+h,\quad Y=Na(bj/M+B-l)+h .
```
It has difference $`w`$ modulo $`N`$ and lies in $`I_{r+H}\times I_{s+H}`$ even if $`a<0`$ and the second unshifted coordinate equals $`s`$. Equal images imply $`b\Delta m=a\Delta l`$, hence $`(\Delta m,\Delta l)=(az,bz)`$ for an integer $`z`$. Now $`\Delta h=(Nab/M)(Mz-\Delta j)`$ is a multiple of $`H`$, forcing $`\Delta h=\Delta j=z=0`$. Of the enlarged pairs at most
```math
2H(1+2(s+H)/N)+2H(1+2r/N)
```
are outside the old rectangle, by fixing a new first coordinate or a new second coordinate with old first coordinate. Divide by $`4MHtu`$ and use $`rs=NMHtu`$ to get (B). The upper bound uses the original radii, so all later averages can use (C) directly.

## D. A finite filter

### D1. A single common slope field

For each board choose distinct odd primes $`n^{a_c}\le p_c\ll_q n^{a_c}`$. For each label choose an unused prime from the first $`q`$ successive doubling intervals above $`\lceil n^{a_c}\rceil`$, which is possible by Bertrand's postulate. Independently for each label draw a uniform anisotropic homogeneous binary quadratic form $`Q_c`$ over $`\mathbb F_{p_c}`$. Anisotropic means nonzero on every nonzero vector. Existence and the proportion of such forms are proved in D4. Use

```math
B_0=2(q+1)^3+1,\quad r_c=c^2/B_0,\quad
n^{12} < M<2n^{12}\ \text{prime},\quad G=B_0 M.
```

The prime exists for large $`n`$ by the same doubling argument as for the $`p_c`$. The large exponent leaves room in several elementary bounds. It has no bearing on the limiting coefficient. For $`p=p_c`$ and $`X\in\mathbb F_M`$ define the additive map

```math
\phi_p(X)=\frac{p}{M}[p^{-1}X]_M \pmod p,
```

where brackets mean a representative in $`0,\ldots,M-1`$. Its reduction modulo one is $`[X]_M/M`$ for **every** label. Its value divided by $`p`$ runs over an equally spaced grid modulo one as $`X`$ varies. This compatibility lets us work one label at a time.

For role $`x`$ with $`p=p_{C_x}`$ choose

```math
t_x=\lceil M n^{-w_x}/p\rceil/M,\qquad R_x=p t_x .
```

Then $`R_x\sim n^{-w_x}`$ uniformly in the finite list, $`1/R_x\le p`$, $`1/t_x\ll n^{e_*}`$ and $`G R_x\in\mathbb Z`$. Eventually $`R_x<1/2`$. For rational $`w_x=a/b`$, the ceiling is the least positive integer $`j`$ with $`(pj)^b n^a\ge M^b`$. This specifies rational windows without numerical evaluation of real powers.

Draw independently, also independently of the forms,

* $`U`$ uniform on $`\{0,1/G,\ldots,(G-1)/G\}`$,
* $`J_c`$ uniform modulo $`p_c`$ for each label,
* $`V\in\mathbb F_M^2`$ and $`\Theta\in\mathbb F_M`$ uniform.

At integer site $`z`$ of label $`c`$ and role $`x`$, use the residual

```math
A_c(z)=U+J_c+\phi_{p_c}(z\cdot V-c\Theta)-r_c-Q_c(z)\pmod {p_c}.
```

The site passes if the residual lies in $`I_{R_x}=[-R_x,R_x)`$ modulo $`p_c`$. Its multiplier is $`D_z=\mathbf1_{\rm pass}/(2t_x)`$. The draw $`U+J_c`$ covers the $`Gp_c`$ ticks of $`[0,p_c)`$ once each, so exactly $`2GR_x`$ of them pass for any forms, slopes and phase. Thus $`\mathbb E D_z=1`$. All residuals can be computed in integer ticks modulo $`Gp_c`$.

### D2. Recenter at the pivot

For a fixed passing pivot $`z`$ of role $`v`$, write $`c_0=C_v`$. Under its mass-weighted law $`\mathbb E_z Y=\mathbb E(D_zY)`$ use the following **independent** draws.

* Keep $`V,\Theta`$ and all forms with their original laws.
* Take $`s_v`$ uniform on $`I_{R_v}\cap G^{-1}\mathbb Z`$.
* Set $`\xi_{c_0}=0`$. For $`c\ne c_0`$ draw $`\xi_c`$ uniformly modulo $`p_c`$.

At every displacement $`d`$ and every label $`c`$, the residual is now

```math
s_v+\xi_c+r_{c_0}-r_c+
\phi_{p_c}\big(d\cdot V+(c_0-c)\Theta\big)
-\big(Q_c(z+d)-Q_c(z)\big)\pmod {p_c}. \qquad\text{(F)}
```

**Proof.** For fixed forms, $`V,\Theta`$ and $`s_v`$, the pivot equation specifies $`U+J_{c_0}`$ uniquely modulo $`p_{c_0}`$, hence both its fractional and integer parts. For every $`c`$,

```math
\xi_c=U+J_c+\phi_{p_c}(z\cdot V-c_0\Theta)-r_{c_0}-Q_c(z)-s_v
\pmod {p_c}
```

is integral, by the common fractional part of the lifts. It is zero for $`c=c_0`$ and a translation of the independent integer $`J_c`$ otherwise. This is a bijection of finite sets. Subtraction gives (F). In particular no new filter is chosen to fit the pivot.

Freeze everything in (F) except $`V`$. For a direction $`D`$ of height at most $`n`$, $`D\cdot V`$ is uniform in $`\mathbb F_M`$ and two distinct unoriented primitive directions have independent such values. Indeed their determinant is a nonzero integer of absolute value at most $`2n^2 < M`$. A common composite grid could spoil this conclusion even for $`(1,0)`$ and $`(1,3)`$ when its order is divisible by three. The field test is why we use separate integer intercepts.

### D3. The two line tests

All vector norms and vector distances in Part D use the maximum of the absolute coordinates. A [table-specific option](TABLE_ONLY.md) replaces the last count of this subsection and changes the exponents in A together. The proof here applies under (W).

**One variance estimate.** Fix a primitive direction $`D`$ of height $`h`$, a role $`x`$ and $`P_x=p_{C_x}/R_x=1/t_x`$. Freeze all draws except $`V`$ in (F). Take any subset of the offsets $`jaD`$, $`0<|j|\le N`$, with $`a`$ a positive integer and $`aNh\le n`$. Apply the role test there. Each pass has probability $`2/P_x`$ by (A1). The argument also works for tests $`jU+A_j\in I_{2t_x}`$ modulo one, where $`U`$ is uniform on the $`M`$-grid, $`Gp_{C_x} A_j`$ is integral, and each pass has probability $`4/P_x`$. For any fixed weights $`0\le u_j\le1`$ let $`Z`$ sum the weights of passes. Then
```math
\mathrm{Var}_V\,Z\ll NL/P_x. \qquad\text{(V)}
```
Indeed orient a pair as $`gi,gb`$ in units of $`aD`$, reversing $`D`$ if needed, where $`g>0`$, $`0<|i|\le b`$, $`i\ne b`$, $`\gcd(i,b)=1`$. With common variable $`[agD\cdot V/p_{C_x}]_M/M`$ the normalized tests have coefficients $`i,b`$ (use $`gU`$ with the matching sign in the second version). All fixed shifts have denominator dividing $`Gp_{C_x}`$. By (B) with tick modulus $`Gp_{C_x}`$ and (W1) the covariance divided by the product of the individual means is at most $`P_x/(2b)+O(n^3/M)\ll P_x/b`$. This is an upper bound only, which suffices with nonnegative weights. For the indicators it gives covariance at most $`O(1/(bP_x))`$. At each $`b`$ there are $`O(b)`$ choices of $`i`$ and at most $`N/b`$ of $`g`$. Summing and adding the individual variances proves (V). Both the stride and the subset must be fixed before drawing $`V`$.

**Low lines.** Use stride one and $`N=\lfloor n/h\rfloor`$. Multiplying the weights by $`O(P_x/n)`$ gives variance $`O(NLP_x/n^2)`$ for the filtered mass of a role, with mean its original mass. Sum over the fixed role list by Cauchy–Schwarz. For all low lines and both subsets (all sites except the pivot, and earlier sites), the expected sum of squared errors is $`O(n^{e_*-1+\kappa}L)`$ since there are $`O(h)`$ directions per height.

Except with probability $`O(n^{e_*-1+\kappa+2s}L)`$ these squares sum to at most $`n^{-2s}/4`$. The pivot mass change is $`O(n^{e_*-1})=o(n^{-s})`$, so it survives the low tests. Earlier original loads are $`O(1/h)`$ and their squares sum to $`O(L)`$. Thus the sum of half-squares increases by $`O(n^{-s}\sqrt L+n^{-2s})`$. For unordered distinct pairs add at most the original diagonal correction $`O(\sum_{h\le n^\kappa}h(n/h)n^{-2})=O(n^{\kappa-1})`$. The total increase is $`o(1)`$.

**High lines.** In the pivot role put $`p=p_{C_v}`$, $`Y=1/R_v`$, $`P=pY`$, $`m=\lceil n^{1-\theta}/P\rceil`$. Classify all sites on this line by step index modulo $`p`$. Suppose **any** class has more than $`m`$ passes in this role. Subtract one such site from the others. There are at least $`m`$ distinct signed offsets $`jpD`$, $`0<|j|\le N=\lfloor n/(hp)\rfloor`$, and $`h\le n/(pm)`$ by the span of this class. In (F) all common terms cancel and the quadratic is unchanged modulo $`p`$. Dividing by $`p`$ gives the necessary tests
```math
j[D\cdot V]_M/M\in I_{2t_v}\pmod 1 .
```
These tests on the **full signed range** do not depend on the chosen base site or class. The expected count of offsets passing the necessary tests is $`O(n/(hpP))=o(m)`$ since $`h>n^\kappa`$. By (V) with $`N=\lfloor n/(hp)\rfloor`$ and Chebyshev the total failure probability here is
```math
\ll \sum_{h\le n/(pm)} h\frac{nL}{hpPm^2}
\ll \frac{n^2 L}{p^2 P m^3}
\ll n^{3\theta-1} Y^2 L
\ll n^{3\theta-1+e_*}L. \qquad\text{(R)}
```
The last step uses $`2w_v\le e_*`$. This application of the same variance bound permits us to count only four distinct residues below.

Otherwise marking the pivot requires more than $`4m`$ passes in its role, with at most $`m`$ per class. Choosing successively outside the classes already used gives at least $`(3m)(2m)m`$ ordered triples whose residues and the pivot residue are distinct. Count **all** such triples among original passes, without conditioning on class sizes.

#### A count only for distinct residues

In a segment containing the pivot, of length at most $`N\le n`$ in primitive steps, extend the pivot test to every position. The expected number of these triples given pivot passage is
```math
O(N^3/P^3+N^2/P^2). \qquad\text{(4)}
```
Write the three signed displacements as $`g r`$ where $`g>0`$, $`r\in\mathbb Z^3`$ is primitive and $`B=\|r\|_\infty\le H=N/g`$. Then $`p\nmid g`$ and the $`r_j`$ are nonzero and distinct modulo $`p`$. Write $`r^{[2]}=(r_j^2)_j`$.

In (F) absorb the linear coefficient $`\ell`$ of $`Q_{C_v}(z+tD)`$ into
$`u=[gD\cdot V/p]_M/M-g\ell/p`$ modulo one. Put $`\sigma=g^2 Q_{C_v}(D)`$ modulo $`p`$. For each form $`u`$ ranges over a translated $`M`$-grid. The residue $`\sigma`$ is uniform nonzero by anisotropy and scalar invariance. Represent $`u`$ in $`[0,1)`$ and write $`pu=t+\alpha`$ with $`t`$ integral, $`0\le\alpha<1`$. Subtracting the pivot residual gives an integer vector $`s'`$ with
```math
\|s'-\alpha r\|_\infty\le 2/Y,\qquad s'+tr\equiv \sigma r^{[2]}\pmod p .
```

The normal $`l=r\times s'`$ has norm at most $`4B/Y`$. It satisfies $`l\cdot r=0`$, $`l\cdot r^{[2]}\equiv0\bmod p`$. **Every component is nonzero modulo $`p`$**, since it equals up to sign $`\sigma r_i r_j(r_j-r_i)`$ there.

For fixed $`(r,l)`$ the possibilities for $`s'`$ differ by integer multiples of $`r`$ and there are $`O(1)`$ in this tube. For each, $`t,\sigma`$ are unique if they exist by independence of $`r,r^{[2]}`$ modulo $`p`$. The allowed interval in $`u`$ has length at most $`4/(pBY)`$ by a maximal component of $`r`$. Its conditional probability for each such form is $`O(1/(pBY)+1/M)=O(1/(pBY))`$. The specified $`\sigma`$ costs another $`1/(p-1)`$, so each pair costs $`O(1/(p^2 BY))`$. This uses no independence of the translation from the form.

Write $`l=d l_0`$ with $`l_0`$ primitive of height $`h`$. Here $`p\nmid d`$. The constraints restrict $`r\bmod p`$ to at most two projective directions. Indeed for $`l_0=(a,b,c)`$ modulo $`p`$ eliminate the third entry of $`r`$ using $`c\ne0`$. Multiplying the quadratic by $`c`$ gives
```math
a(a+c)r_1^2+2ab r_1 r_2 + b(b+c)r_2^2=0 .
```
The middle coefficient is nonzero, and $`r_2`$ is a unit. Thus $`r_1/r_2`$ has at most two choices.

In each residue direction project the integer plane by dropping a coordinate of $`l_0`$ of magnitude $`h`$, that is, drop this coordinate from each $`r`$. The projection is injective on the plane. For two nonparallel vectors the cross product is a nonzero integer multiple of $`l_0`$. The multiplier is divisible by $`p`$ because the residues are proportional and $`l_0`$ is primitive. The projected determinant therefore has magnitude at least $`ph`$. Taking the larger projected coordinate as denominator in either chart gives slopes in $`[-1,1]`$ separated by at least $`ph/H^2`$, with at most two primitive vectors per slope, one for each sign. This gives $`O(1+H^2/(ph))`$ vectors per normal over the whole box.

Since $`dh\le4B/Y`$, charge at most $`O(1/(p^2Y^2dh))`$ per pair. With $`K=4H/Y`$ and $`O(h^2)`$ primitive normals per height the total at fixed $`g`$ is
```math
\ll \frac{1}{p^2Y^2}
\sum_{d\le K}\frac1d\sum_{h\le K/d}(h+H^2/p)
\ll \frac{K^2+H^2K/p}{p^2Y^2}
\ll H^2/P^2+H^3/P^3 ,
```
using $`Y\ge1`$. Sum over $`g`$ to obtain (4).

Finally take $`N\le n/h`$ at line height $`h`$. Divide (4) by $`6m^3`$ and sum over high directions. Writing $`P_{\rm dist}`$ for the resulting failure probability gives
```math
P_{\rm dist}\ll n^{3\theta}\sum_{n^\kappa < h\le n}(h^{-2}+P/(nh))
\ll n^{3\theta}(n^{-\kappa}+n^{e_*-1}L).
```
Together with (R) and the low tests this gives the claimed $`O(n^{-r_0})`$.

### D4. Conditional pair means on the high lines

For the calculation of the mean, parameterize each earlier pair relative to the pivot as $`iW,bW`$ with $`W`$ a **nonzero integer vector**, $`b>0`$, $`0<|i|\le b`$, $`i\ne b`$, $`\gcd(i,b)=1`$. Orient toward the farther point and fix a sign in a tie. This is unique because the common divisor of the two signed distances along the primitive direction is included in $`W`$. The high-line restriction still concerns the primitive direction. Now put $`k=b-i`$ and denote the two roles by $`x,y`$ in this order. Write $`\vartheta=[\Theta]_M/M`$ and use
```math
m=kc_0-bC_x+iC_y,\qquad r=kr_{c_0}-br_{C_x}+ir_{C_y},\qquad
\mathcal D_{ib}(z')=D_G(GbR_x,G|i|R_y;Gz').
```

Here $`Gz'`$ is integral for every argument used. For each pair we estimate the conditional mean of the product of its two pass multipliers. The accompanying original weights are $`O(n^{-2})`$ and at fixed $`i,b`$ their sum is $`O(b^{-2})`$, since $`\|W\|_\infty\le n/b`$. Thus the total original weight is $`O(L)`$, and a uniform additive mesh error of $`O(n^4/M)`$ in each conditional mean costs only $`O(Ln^4/M)`$.

**Distinct predecessor labels.** Denote the primes by $`p_x,p_y`$. If $`m=0`$ the two sites cannot both pass for large $`n`$. Indeed reducing $`b`$ times the first residual minus $`i`$ times the second modulo one gives $`m\vartheta+r+ks_v`$. If $`m=0`$, then $`b(C_x-c_0)=i(C_y-c_0)`$ forces three distinct labels. Coprimality gives $`b\le q`$. Then $`r=b(C_x-c_0)(C_y-C_x)/B_0`$ has $`0<|r|<1/2`$, whereas both widths and the pivot residual tend to zero.

If $`m\ne0`$, fix $`s_v,\xi`$ and the forms. As functions of $`(W\cdot V,\Theta)`$, the two normalized phases are shifted grids with matrix over $`\mathbb F_M`$
```math
\begin{pmatrix}
i/p_x & (c_0-C_x)/p_x
\\ b/p_y & (c_0-C_y)/p_y
\end{pmatrix}.
```
Its determinant is $`-m/(p_xp_y)`$, nonzero since $`0<|m|\ll_q n < M`$. Thus the product of the two normalized pass multipliers has mean **exactly one**, including the exceptional indices $`p_x\mid i`$ or $`p_y\mid b`$. Summing the weights of these exceptions costs $`O((1+L)(1/p_x+1/p_y))`$ in expectation by counting nonzero multiples of $`p_x`$ and $`p_y`$.

For all other indices freeze $`\Theta`$ too. With
$`u=[(W\cdot V)/(p_xp_y)]_M/M`$, the normalized phases are $`ip_y u+A,bp_x u+A'`$ for fixed shifts. The coefficients are coprime. The combination $`bp_x A-ip_y A'`$ equals $`m\vartheta+r+ks_v`$ modulo one by (F). Use (B) with modulus $`G`$, coefficients $`ip_y,bp_x`$ and widths $`t_x,t_y`$. The shifts satisfy $`Gp_x A,Gp_y A'\in\mathbb Z`$, so the scaled offsets in (B) are integers. The conditional mean is at most
```math
\mathcal D_{ib}(m\vartheta+r+ks_v)+O(n^4/M). \qquad\text{(1)}
```
Indeed the coefficients are $`O(n^2)`$ and both inverse normalized widths are $`O(n)`$.

**Shared predecessor label $`c`$.** Put $`p=p_c`$, $`T=\max(1/R_x,1/R_y)`$,
```math
H=s_v+\xi_c+r_{c_0}-r_c+\phi_p((c_0-c)\Theta),\qquad
\sigma=Q_c(W)\pmod p.
```
If $`\ell`$ is the linear coefficient of $`Q_c(z+tW)`$ in $`t`$, set
$`u=[(W\cdot V)/p]_M/M-\ell/p`$. This is a translated mesh. By (F) the normalized phases are
$`iu+(H-i^2\sigma)/p,bu+(H-b^2\sigma)/p`$.
Absorb the translation into the two shifts in (B), where it cancels from the difference. With modulus $`Gp`$ and widths $`t_x,t_y`$ the conditional mean is at most $`F(\sigma)+O(n^3/M)`$ with
```math
F(\sigma)=D_{Gp}(GbR_x,G|i|R_y;G(kH+ibk\sigma))
\le 1+pT/(2b).
```
The error may depend on the entire form. We bound it **before** replacing the main term by a function of $`\sigma`$.

Charge $`W\equiv0\bmod p`$ or $`p\mid ibk`$ first. For the first condition the number of nonzero vectors per pair is $`O((n/(bp))^2)`$. For $`p\mid b`$ put $`b=pj`$. For $`p\mid i`$ or $`p\mid k`$ one has $`b\ge p/2`$ and at most $`O(b/p)`$ numerators per denominator. Thus the main terms on these exceptions cost at most a constant times
```math
p^{-2}\sum_{b\le n}\frac{1+pT/b}{b}
+\sum_{j\le n/p}\frac{1+T/j}{pj}
+p^{-1}\sum_{p/2\le b\le n}\frac{1+pT/b}{b}
=O((L+T)/p)=O(1)
```
since $`T\le p`$.

If $`c=c_0`$ and $`bR_x+|i|R_y+kR_v<1`$, both the exact product and $`F`$ vanish on the remaining indices. Here $`H=s_v`$, and $`ibk\sigma`$ is a nonzero residue by anisotropy. Passing both tests would put $`ks_v+ibk\sigma`$ within $`bR_x+|i|R_y`$ of $`p\mathbb Z`$ by subtraction. The support condition (W1) requires the same for $`F>0`$. The strict inequality precludes both. Make this deletion **before** using (C) to average over all residues. On the rest (C) gives
```math
\overline F=\frac1p\sum_{\sigma\bmod p}F(\sigma)
=\mathcal D_{ib}(kH)=\mathcal D_{ib}(m\vartheta+r+ks_v).
```
If $`c\ne c_0`$, (C) with modulus $`G=B_0M`$ gives mean one in $`\vartheta`$, since $`m=k(c_0-c)\ne0\bmod M`$ and $`MbR_x`$ is integral. For $`c=c_0`$ put $`A=\max(bR_x,|i|R_y)`$. If $`A\ge1/3`$, (W1) bounds the overlap by $`5/2`$. Otherwise $`kR_v\ge1/3`$. Nonzero overlap requires $`\|ks_v\|_{\mathbb R/\mathbb Z}\le2A`$. The $`O(kR_v)`$ intervals of length $`4A/k`$ covering this event have grid probability $`O(A+k/G)=O(A)`$ since $`A\gg1/n`$. The overlap is $`O(1/A)`$ by (W1). Thus the phase mean is always $`O(1)`$.

#### Average only the excess over all forms

For an odd prime $`p`$, at fixed $`A\ne0,B`$ the polynomial $`At^2+Bt`$ takes at most $`(p+1)/2`$ values by pairing $`t`$ with $`-B/A-t`$. Hence at least $`(p-1)/2`$ choices of $`C`$ make $`Ax^2+Bxy+Cy^2`$ anisotropic. Write $`\mathcal A`$ for this event under uniform independent coefficients. Its probability is at least $`(p-1)^2/(2p^2)\ge2/9`$. Conditioned on $`\mathcal A`$, evaluation at a nonzero vector is uniform nonzero by scaling, as used in D3.

Fix the phases, $`i,b`$ and roles. For this estimate alone take the form with all coefficients uniform and independent. Evaluation at a nonzero vector is uniform, and two evaluations at independent vectors are independent. In their basis the values are the first and last coefficients, and substitution by a basis change permutes the forms.

Write $`H_0=n/b`$ and use weights $`0\le w_W\ll n^{-2}`$ on $`\|W\|_\infty\le H_0`$, excluding zero residues. Set
```math
f(\sigma)=\mathbf1_{\sigma\ne0}F(\sigma),\quad
\nu=\frac1p\sum_{\sigma\bmod p} f(\sigma)\le\overline F,\quad
S=\sum_W w_W f(Q_c(W)),\quad K=1+pT/(2b).
```
The sum agrees with the desired one on $`\mathcal A`$. For each $`W`$ the sum of $`f(Q_c(W'))`$ over parallel residue partners $`W'\equiv aW`$, $`a\ne0`$, is $`O(H_0K+H_0^2\nu/p)`$ for every form. If $`H_0 < p`$, one coordinate determines $`a`$ with at most three choices left for the other coordinate. Otherwise each $`a`$ has $`O(H_0^2/p^2)`$ representatives and $`\sum_{a\ne0}f(a^2Q_c(W))\le2p\nu`$, including when $`Q_c(W)=0`$ because $`f(0)=0`$.

Only parallel pairs contribute to the variance. Bound by the product terms, multiply the preceding sum by $`f(Q_c(W))`$, and average. As there are $`O(H_0^2)`$ vectors this gives
```math
\mathrm{Var}\,S\ll n^{-4} H_0^2\nu(H_0K+H_0^2\nu/p)
=b^{-4}(\nu^2/p+K\nu/H_0).
```
Since $`\mathbb ES=\nu\sum w_W`$, under the actual draw
```math
\mathbb E\left[\left(S-\overline F\sum w_W\right)_+\mid\mathcal A\right]
\le\tfrac92\,\mathbb E|S-\mathbb ES|\le\tfrac92\sqrt{\mathrm{Var}\,S}.
```
This conditions only the error. The phase mean of $`\nu`$ and hence that of $`\sqrt\nu`$ are bounded. Thus the expected positive excess is $`O(b^{-2}(p^{-1/2}+\sqrt{K/H_0}))`$. Whenever a high line occurs, $`K/H_0=b/n+pT/(2n)\ll n^{-\kappa}+n^{e_*-1}`$. Summing over at most $`2b`$ indices per $`b`$ costs $`o(1)`$ in total. We have recovered the same phase comparison as (1), without requiring independence across index pairs.

### D5. Phase shifts by taking differences

Fix the pivot and the three roles. Write $`\|t\|`$ for distance to the nearest integer and $`\rho=\max(R_x,R_y)\sim n^{-d}`$, $`\lambda=\lambda_{v;xy}`$ and
```math
P_j=(c_0-C_j)\vartheta+r_{c_0}-r_{C_j}+s_v\quad(j=x,y),\qquad
H_{ib}=\mathcal D_{ib}(bP_x-iP_y).
```
Here $`P_x,P_y`$ denote phases local to D5. The argument is $`m\vartheta+r+ks_v`$ from D4. Set
```math
J=n^\lambda L^{-32},\qquad A=\lceil n^\lambda L^8\rceil,\qquad B_*=n^\lambda L^{32}.
```

Let $`D_0`$ be the largest integer with $`Q_s=D_0!\le L`$. Then $`D_0\to\infty`$. Put $`E=2Q_s A`$. Under the pivot law, except with probability $`O(L^{-2})`$, the following properties hold together, for every fixed role triple.

* For $`b\le J`$ all remaining comparisons from D4 vanish.
* For **each** $`j\bmod M`$ there are integers $`u,v'`$ with
```math
Q_s\mid u,v',\qquad |u|,|v'|\le E,\qquad
\|uP_x-v'P_y+j/M\|\le E\rho . \qquad\text{(D)}
```

#### Small coefficients

For three equal labels, $`bR_x+|i|R_y+kR_v\le2J(\rho+R_v)<1`$ since $`\lambda\le\min(d,w_v)`$ by (W). This is the strict deletion in D4. Otherwise $`m\ne0`$ after resonance exclusion. A nonzero comparison needs
```math
\|m\vartheta+r+ks_v\|\le2J\rho .
```
All nonzero frequencies below are units modulo $`M`$. At fixed $`s_v`$ a window of radius $`z`$ in their phase has probability at most $`2z+2/M`$.

* For $`C_x=C_y\ne c_0`$ only $`k`$ matters. Sum over $`O(J)`$ values for a cost $`O(J^2\rho+J/M)`$.
* For $`C_x\ne C_y`$ and $`\lambda=d/3`$, sum over $`O(J^2)`$ pairs for $`O(J^3\rho+J^2/M)`$.
* Otherwise multiply by $`B_0`$ to remove $`r`$. Then $`\|B_0m\vartheta\|\le2B_0J(\rho+R_v)`$. Sum over $`O_q(J)`$ frequencies for $`O_q(J^2(\rho+R_v)+J/M)`$ since $`2\lambda=\min(d,w_v)`$.

All costs are $`O(L^{-2})`$ or smaller.

#### More than half of the shifts suffice

Set $`\delta=A\rho`$. If $`\delta\ge1/2`$, zero shifts work. For three equal labels the two phases both equal $`s_v`$. When $`\delta<1/2`$ this case has $`\lambda=w_v < d\le2w_v`$ by (W). Outside $`|s_v| < R_v/L^2`$, of probability $`O(L^{-2})`$ by tick counting, we have $`A|s_v|\gg L^6`$ and $`Q_s|s_v|\le E\rho`$. Take $`v'=0`$ and $`u`$ equal to $`Q_s`$ times a nearest integer to $`-j/(MQ_s s_v)`$ for $`0\le j < M`$. This proves (D).

For the remaining cases use **all** $`A^2`$ candidates $`0\le a,b < A`$. Take $`j`$ uniform modulo $`M`$, independent of the phases, and count
```math
Z(j)=\#\{(a,b):Q_s(aP_x-bP_y)+j/M\in I_\delta\bmod 1\}.
```
At fixed phases the mean is exactly $`2\delta A^2`$ by (A1), since $`M\delta`$ is integral. If $`S=\{j:Z(j)>0\}`$ covers more than half the residues, $`S`$ and $`S-j`$ intersect for every $`j`$. Subtract a witness for $`t`$ from a witness for $`t+j`$. The differences of indices multiplied by $`Q_s`$ give (D), with error at most $`2\delta`$. Consequently
```math
\Pr_{\rm phases}(2|S|\le M)
\le 2\Pr_{\rm phases,j}(Z(j)=0)
\le 2\,\mathrm{Var}(Z)/(\mathbb EZ)^2 .
```

The frequency of a candidate is $`a(c_0-C_x)-b(c_0-C_y)`$. At fixed $`s_v`$, two different frequencies yield independent indicators. Indeed the rows acting on $`(j,\Theta)`$ are $`(1,Q_s\,\mathrm{frequency})`$ and the nonzero determinant has magnitude $`O_q(Q_s A) < M`$. Both shifted windows have exactly the prescribed count. Their conditional means are constant, so only equal frequencies contribute to the variance.

If $`\lambda=d/2`$ there are at most $`A`$ equal-frequency partners per candidate, since at least one coefficient is nonzero. Each joint probability is at most $`2\delta`$, so relative variance is at most $`1/(2A\delta)=O(L^{-16})`$.

If $`\lambda < d/2`$ we have $`C_x\ne C_y`$. An equal-frequency nonzero difference $`(a',b')`$ is determined by $`k'=a'-b'\ne0`$, since $`a'(c_0-C_x)=b'(c_0-C_y)`$. Joint success requires
```math
\|Q_s(k's_v+r')\|\le2\delta
```
for a fixed $`r'`$ independent of the draws. In the pivot window there are $`O(1+Q_s|k'|R_v)`$ intervals of length at most $`4\delta/(Q_s|k'|)`$. Counting ticks and using $`Q_s A\ll G\delta`$ bounds the probability by $`O(\delta(1+1/(|k'|R_v)))`$. For either candidate alone the conditional probability over $`j`$ is still $`2\delta`$. Multiply these bounds. Summing the diagonal and then $`0<|k'|<2A`$ for each candidate gives
```math
\frac{\mathrm{Var}\,Z}{(\mathbb EZ)^2}
\ll\frac1{A^2\delta}+\frac1A+\frac{\log(2A)}{A^2R_v}
=O(L^{-15}),
```
since $`3\lambda\ge d`$ and $`2\lambda\ge w_v`$ here. This proves (D) without summing a failure probability over the $`M`$ shifts.

#### One comparison per displacement

Over $`J < b < B_*`$ the remaining comparison terms in D4 have bounded phase means. Their expected cost is $`O(\log L)`$ by summing $`O(1/b)`$ over this range. For larger $`b`$ fix $`W\ne0`$ and put $`B=\lfloor n/\|W\|_\infty\rfloor`$. We have
```math
\sum_{0<\|W\|_\infty\le n} B^2/n^2\le8\sum_{h\le n}1/h .
```
Terms with $`0<|i| < B/L`$ therefore cost $`O(1)`$ in expectation, by counting at most $`2B^2/L`$ pairs per $`W`$. These costs are taken before restricting to good outcomes.

It remains to treat $`B_*\le b\le B,\ B/L\le|i|\le b,\ i\ne b`$. Restore omitted comparisons on this range for an upper bound, having already charged actual exceptions. At fixed $`W`$ the height is fixed. The two sites depend separately on $`i`$ and $`b`$. By the polygonal hypothesis the possible pairs split into boundedly many disjoint domains of constant weight. Each is a rectangle intersected with the displayed inequalities, with signs separated, before imposing coprimality. The only primitive tie $`i=-b`$ has $`b=1`$, outside this range. All these sites obey the required cutoff since the primitive height is at most $`\|W\|_\infty\le n/b`$.

For any such domain write $`\Omega`$ for its integer pairs. We prove, uniformly in the domain,
```math
\sum_{(b,i)\in\Omega,\ (b,i)=1} H_{ib}
\le \#\{(b,i)\in\Omega:(b,i)=1\}+o(B^2). \qquad\text{(Shift)}
```

For a shift $`j/M`$, use (D) once for the entire domain. Translate each primitive pair to $`(b',i')=(b+u,i+v')`$. The images are distinct, lie within distance $`E`$ of $`\Omega`$, and satisfy $`\gcd(b',i',Q_s)=1`$. Write $`w'=G(b'P_x-i'P_y+j/M)`$. By the injection in C,
```math
H_{ib}\le (1+3EL/B)^2
D_G\big(G(b'+2E)R_x,G(|i'|+2E)R_y;w'\big).
```
Indeed the new radii grow by at least $`GER_x,GER_y`$, and the coordinate corresponding to $`\rho`$ absorbs the entire displacement modulo $`G`$. The area ratio is bounded as stated because $`b,|i|\ge B/L`$ and $`EL/B\le EL/B_*=O(L^{-22})`$.

Enlarge the right side sum to **all** integer pairs within distance $`E`$ of $`\Omega`$ satisfying $`\gcd(b',i',Q_s)=1`$. The new domain is independent of $`j`$. Average over $`0\le j < M`$. Each kernel averages to one by (C) since $`MR_x,MR_y`$ and the new coefficients are integers. This is a deterministic average for each good outcome.

Outside $`\Omega`$ the enlargement adds $`O(B(E+1))`$ points. Indeed the points lie in the strips of width $`O(E+1)`$ along boundedly many edges of length $`O(B)`$, each coverable by $`O(B/(E+1)+1)`$ squares of that side length. The same estimate covers segments, points and endpoint choices. Inside, every nonprimitive pair still allowed has a common divisor $`j>D_0`$, so the number added is
```math
\ll\sum_{D_0 < j\le 2B}(B/j)^2\ll B^2/D_0.
```
Including the normalization error gives $`O(B^2(D_0^{-1}+EL/B))=o(B^2)`$ as required.

Multiplying the error by $`O(n^{-2})`$ and summing over $`W`$ costs $`O((D_0^{-1}+EL/B_*)L)=o(L)`$ on the good event. The original weighted primitive counts on the right of (Shift) are part of $`B_z^{\rm high}`$.

### D6. Output of the filter

For each high direction let $`X_D`$ be its earlier-pair mass before marking, and $`Y_D`$ its earlier-pair mass after **only the local high test on this line, applied to all roles**, counting zero if the pivot is marked there. The sum of the $`Y_D`$ bounds the final high risk, taken as zero when the pivot is deleted. As each high line keeps mass $`O(n^{-\theta})`$, $`0\le Y_D\le C_1 n^{-2\theta}`$. Under (F) with everything except $`V`$ fixed these variables are pairwise independent, being functions of their respective $`D\cdot V`$. Their conditional means sum to at most $`M_z=\sum_D\mathbb E_V X_D`$.

D4 and the remaining ranges in D5 cost $`O(\log L)`$ in expected nonnegative errors. The large-range error in D5 is deterministic on the good event and is only $`o(L)`$, uniformly in $`z`$. For large $`n`$ it fits inside $`\gamma L/16`$. Thus Markov at $`\gamma L/16`$ and the union bound for the two properties of D5 over the fixed list of roles give
```math
\Pr_z(M_z>B_z^{\rm high}+\gamma L/8)\ll_\gamma\log L/L .
```
D3 gives the line tests. This proves II of Part A.

## E. The local sweep

A line alarm freezes only the remaining sites on that line. To bound the loss at $`v`$, we can sum over lines **through $`v`$**, retaining the mass of each line in its own estimate. One fixed integer $`k`$ now suffices for any fixed target loss. The finite statement uses no coordinates.

### Finite inequality

Take $`N\ge2`$ ordered sites with a unique line through each pair. Retain only lines containing at least two sites. Write $`vw`$ for that line. Give site $`v`$ mass $`m_v>0`$. Put

```math
A_\ell=\sum_{i\in\ell}m_i,\qquad
R_v=\sum_{j\prec i\prec v,\ j\in iv}m_jm_i,\qquad
d_s=\max_v\#\{\ell\ni v:A_\ell>s\}.
```

Suppose $`A_\ell\le2-\epsilon`$, $`0<\epsilon\le1`$. Write $`d=d_{1/4}`$, $`m=\max_v m_v`$, $`R=\max_v R_v`$, and choose

```math
\eta=\epsilon/8,\quad K=4/\epsilon,\quad D=96K,\qquad
k\in\mathbb N_{>0},\quad 0 < u\le1/4,\quad m < b,\quad 3kb\le t\le\epsilon/16.
```

Compute

```math
\begin{aligned}
H&=\max_v\sum_{\ell\ni v}
  \left(\frac{A_\ell}{(1+\eta)A_\ell+t}\right)^k,
\\ U&=2u(R+2(d+3k))+m(d_u+3k)^2,
\\ a_v&=(1-b)(\log(b/m_v)-d\log K)-12Kk(1+d_t),\qquad
r=\max_v R_v/a_v .
\end{aligned}
```

Require all $`a_v>0`$. Then the maximum size $`F`$ of a subset meeting each line at most twice satisfies

```math
\boxed{\displaystyle
F\ge (1-\sigma)\sum_v m_v,\qquad
\sigma=e^{Dtk^2}(H+r^k)+N e^{Dk^2}(U/t)^k .}
\qquad\text{(E1)}
```

### Proof

Initially all sites are live with weights $`W_v=1`$. At a live site $`i`$ set $`p_i=m_iW_i`$ and consider $`X_i=0,1`$, with 1 denoting success. On a skip put $`p_i=X_i=0`$. Each line $`\ell`$ through the trial multiplies its product $`F_\ell`$ (initially one) and all its future live weights by

```math
\frac{1-c_\ell X_i}{1-c_\ell p_i},
\qquad c_\ell=
\begin{cases}
1 & \text{after a previous success on }\ell,
\\ 1/2 & \text{otherwise if }A_\ell>1/4,
\\ 0 & \text{otherwise}.
\end{cases}
```

On this trial add $`p_i/F_\ell`$ to $`S_\ell`$ on each incident line, using the pre-trial product. Add $`p_i`$ to $`Q_{vw}`$ for each pair of future live sites with $`i\notin vw`$ and $`c_{iv}c_{iw}>0`$. All sums start at zero and use pre-trial data. After the updates freeze any future live site $`v`$ meeting any of these tests.

* Its weight is zero or $`m_v W_v\ge b`$ (retirement in the latter case).
* Some incident line has $`S_\ell>(1+\eta)A_\ell+2t`$.
* Some incident pair has $`Q_{vw}>2t`$.

Keep each frozen weight $`Z_v`$ unchanged. At a trial freeze the site's own weight just before branching. Throughout, $`Z_v`$ means the frozen weight if fixed, and the current live weight otherwise. The local average of the two successors means weights $`1-p_i,p_i`$. We will take one of these successors deterministically. Every $`p_i < b`$. A second success kills the remaining live sites on its line.

Write $`F_\ell(i)`$ for the pre-trial product at a live trial $`i`$. On a skip all omitted-line factors below are zero, without evaluating a quotient. An alarm on a line freezes all remaining sites on it, and an alarm on a pair freezes its two endpoints. Consequently a triggered sum receives no further increments.

For $`A_\ell>1/4`$ we have $`F_\ell(2-S_\ell)=2-\#\text{successes on }\ell`$ by direct substitution. Otherwise $`F_\ell=1`$ through the first success, after which failures decrease $`1/F_\ell`$ by the increments of $`S_\ell`$. Thus before a trial $`1/2\le F_\ell\le K`$ on incident lines. Indeed the previous $`S_\ell`$ is below or at its alarm threshold, and the next increment is at most $`2b`$. Even including this increment, $`S_\ell\le(1+\eta)A_\ell+3t\le2-\epsilon/2`$, at most $`1/2`$ when $`A_\ell\le1/4`$. The product bounds therefore persist on unsaturated lines. Once saturated, the line has no future live sites. It follows that

```math
Q_{vw}\le3t,\qquad
\sum_{i\in\ell}p_i\le K((1+\eta)A_\ell+3t)\le2K. \qquad\text{(E2)}
```

**One score.** Count the successes so far and add $`m_v Z_v`$ over all sites never yet tried, including skipped sites even after their turn. Call the result $`G`$. Its local average is unchanged. Each future multiplier has average one, a freeze preserves the site's value, and at the trial itself the removed amount $`p_i`$ is the average of $`X_i`$. At a skip there is no change. We now subtract penalties to cover all positive terms left on skipped sites.

For a root $`v`$ and an alarm or retirement condition $`\mathcal E`$, prescribe a finite family of ordered lists of $`k`$ blocks. A continuation depends only on the list prefix. Within a list the appended sites are distinct, different from the root, and contribute one of $`p_i,X_i,p_i/F_\ell(i)`$, the last with a specified incident line omitted. All three contributions are zero on skips. Assume two bounds at **every** prefix of length less than $`k`$.

* The sum of the possible next block products, replacing each contribution by $`m_i`$, is at most $`M`$.
* On $`\mathcal E`$ the sum using the final realized contributions is at least $`a>0`$.

Here $`M,a`$ are local to this estimate. Backward summation bounds the corresponding sums of full list products by $`M^k`$ above and $`a^k`$ below on the event, respectively. Different orders and witness choices are counted with multiplicity.

For each complete list maintain a product $`\Phi`$. The root factor is $`Z_v`$. Each appended site starts with factor $`m_i`$ and follows the same live updates as its weight, except for the specified omission if any. A freeze preventing its trial sets this factor to zero. At a live trial its pre-trial factor is $`p_i`$ or $`p_i/F_\ell(i)`$ by construction. Retain it permanently except that a site requiring $`X_i`$ takes the value $`X_i`$ instead. Thus no division by a trial probability is needed.

On each live trial count the $`s`$ future live factors, including the root if applicable, receiving a positive-coefficient update. If $`s\ge2`$, multiply $`\Phi`$ also by $`(1-p_i)^s`$, retaining this discount thereafter. The local average of $`\Phi`$ never increases. With no replacement by $`X_i`$ this follows from the single multiplier identity for $`s=1`$, and from the pathwise bound $`(1-p_i)^{-s}`$ for $`s\ge2`$. With that replacement only success contributes, and on success every multiplier is at most one. Killing a factor can only help.

Since $`p_i < b<1/2`$, each negative log discount is at most $`4p_i\binom{s}{2}`$. For any two factors both receiving the update, trials off their common line are charged to the corresponding pair sum. Trials on their line require that neither omits it. By (E2) the total negative log discount is bounded by any common upper bound $`J`$ for the sum over factor pairs $`x,y`$ in one list, including the root, of
```math
4\left(3t+{\bf1}_{\text{neither omits }xy}\sum_{i\in xy}p_i\right).
```
Thus use the penalty
```math
P_{v,\mathcal E}=\frac{m_v e^J}{a^k}\sum_{\rm lists}\Phi . \qquad\text{(E3)}
```
Its initial value is at most $`m_v e^J(M/a)^k`$. At the end it covers $`m_v Z_v`$ on $`\mathcal E`$, since each retained discount product is at least $`e^{-J}`$. The bounds below specify the families and the constants independent of the outcomes.

**Line.** For an alarm on $`\ell\ni v`$ append one site on $`\ell`$ omitting $`\ell`$. Excluding the root and used sites costs at most $`2kb\le t`$. Take $`a=(1+\eta)A_\ell+t`$, $`M=A_\ell`$. All pairs omit their shared line at one or both ends, so $`J\le Dtk^2`$. For this root, the line penalties initially sum to at most $`m_v e^{Dtk^2}H`$.

**Pair.** Fix $`w\ne v`$. At each of $`v,w`$ designate the lines of load above $`1/4`$ and the lines to used block sites. Append a fresh $`i`$ before both centers, off $`vw`$, with factor $`p_i`$. For each undesignated center line through $`i`$ append one earlier site $`j`$ on it with factor $`X_j`$, allowing all choices. These witnesses are fresh and distinct by intersection at $`i`$. Each fresh trial counted in $`Q_{vw}`$ has the required witnesses. On its alarm take $`a=t`$, losing at most $`3kb`$.

For center $`z`$ put $`B_{zi}=1`$ on designated lines and otherwise take the mass before $`i`$ on $`zi`$. In the next two sums restrict $`i`$ to the indicated trial candidates before both centers and off $`vw`$. Then $`B_{zi}\le1`$ and $`\sum_i m_i B_{zi}\le R+2(d+3k)`$. In $`\sum_i m_i B_{vi}B_{wi}`$, an undesignated line of load at most $`u`$ at either center costs at most $`u`$ times the other sum. The rest use at most $`d_u+3k`$ lines per center, each pair with at most one eligible intersection. Thus $`M=U`$. By (E2) at most $`3k+1`$ factors give $`J\le Dk^2`$. Sum over $`w`$.

**Retirement.** The at most $`d`$ lines of load above $`1/4`$ contribute at most $`d\log K`$ to $`\log Z_v`$. Elsewhere each increase needs an earlier success and costs at most $`p_i/(1-b)`$. Hence on retirement

```math
I_v=\sum_{j\prec i\prec v,\ j\in iv}X_jp_i
\ \ge\ (1-b)(\log(b/m_v)-d\log K).
```

Forbid each used site including $`v`$ and all lines of load above $`t`$ through such sites. Each forbidden line or singleton removes at most $`6K`$ from $`I_v`$. The terms with $`i`$ there cost at most $`2K`$ by (E2) since a tried $`i`$ has at most one earlier success on $`iv`$. At most two successful $`j`$ there each cost at most $`2K`$ on $`jv`$. Thus appending any remaining pair gives $`a=a_v`$, $`M=R_v`$ since at most $`2k(1+d_t)`$ sets are forbidden. Every pair in the list spans a line of load at most $`t`$, including block partners whose line contains $`v`$. By (E2) each such line has total trial probabilities at most $`5Kt`$. With $`2k+1`$ factors this gives $`J\le Dtk^2`$.

Now use $`G-\sum_{v,\mathcal E}P_{v,\mathcal E}`$. Initially it is at least $`(1-\sigma)\sum_v m_v`$. Its local average never decreases, so at each comparison choose a successor with score at least the current score. At the end every positive skipped contribution is covered by at least one penalty, since a positive freeze preventing a trial requires an incident line alarm, a pair alarm or retirement. The final score is at most the number of successes, which form a legal set. This proves (E1). The number of lists need not be small for this existence proof.

### Grid specialization

Assume (S) of Part A, writing $`L=\log n`$. Here $`C\ge1`$, $`0<\epsilon\le1`$ and we need only $`\chi>0`$ for the height error. With zero or one site the conclusion is immediate for large $`n`$. Put $`\delta=\min(\chi,\alpha_*/8)`$ and

```math
u=2Cn^{-\delta},\qquad b=n^{-\epsilon/2},\qquad t=\frac{\eta}{4Dk}.
```

The geometric input for the sweep reduces to counting lines through a site. Here $`N\le n^2`$ and
```math
d_s\ll s^{-2}\qquad(u\le s\le 2). \qquad\text{(I)}
```
For the grid, $`A_\ell>s`$ forces height below $`2C/s`$ because $`Cn^{-\chi}\le u/2`$. The number of integer directions in this box is $`O(s^{-2})`$, proving (I). The same count controls the sum below.

Uniformly for $`6/\delta\le k\le c L^{1/3}`$ with sufficiently small fixed $`c>0`$, the requirements hold for large $`n`$. Indeed $`u\le t`$, $`3kb\le t\le\epsilon/16`$ and $`m < b`$ eventually. Since $`R_v\ge0`$ we have $`\alpha_v\ge 2\epsilon`$. Hence $`a_v\ge(\alpha_v-3\epsilon/2)L`$ by $`\log(b/m_v)\ge(\alpha_v-\epsilon/2)L-\log C`$ and $`k(1+d_t)=O(k^3)`$. Thus $`r\le1-\epsilon/2`$ and $`U=O(Ln^{-\delta})`$.

For each site the sum of fourth powers of incident loads $`A>u`$ is bounded by
$`8(2C)^4\sum_{h\le n}h^{-3}=O(1)`$ since $`A\le2C/h`$ there. Put $`l=\lfloor k/4\rfloor\ge k/8`$ and $`x=t/((1+\eta)A)`$. Then
```math
(1+x)^k\ge(1+x)^{4l}\ge(1+lx)^4,\qquad lt\ge\eta/(32D).
```
So a line with $`A>u`$ contributes $`O(A^4(1+\eta)^{-k})`$ to $`H`$. There are at most $`n^2`$ other lines through the site if we retain only lines determined by a pair. Consequently
```math
H\ll (1+\eta)^{-k}+n^2(u/t)^k.
```

Both $`e^{Dk}U/t`$ and $`e^{Dt k}u/t`$ are at most $`n^{-\delta/2}`$ eventually. Since $`\log(1+\eta)\ge\eta/2`$, (E1) gives $`\sigma=O(e^{-\eta k/4}+1/n)`$. Fixing $`k`$ large first suffices for any prescribed positive loss. Alternatively $`k=\lfloor cL^{1/3}\rfloor`$ gives $`\exp(-\Omega(L^{1/3}))`$ for the sweep alone.

## F. Application to the corrected table

Use the five arrays $`G,T,U,S,W`$ of the corrected candidate, divided by $`10^{12}`$. On the square in coordinates $`X=160x,Y=160y`$ take the density from the cell entry of $`G`$ and interpolate the clock fields on the two triangles of each cell cut by the southwest-to-northeast diagonal.

* First process $`T<0.978`$ by increasing $`U`$. The role is the count of thresholds no greater than $`|X-Y|`$ among $`12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76`$.
* Next process the rest by increasing $`S`$, with roles $`18,19,20`$ separated by $`T=1.052,1.12`$. At equality use the higher role. Use lexicographic ties.
* The first sixteen roles form four consecutive groups of four. The remaining five are singletons. Label these nine groups from 1 to 9. Use $`w_i`$ from the width list and $`a_c`$ from the first width of the group. The maximum exponent sum is $`0.872520289284`$. Direct comparison of the widths verifies (W).

Erase the one-dimensional boundaries of cells, triangles and role regions by setting their density to zero. Keep constant-threshold pieces of positive area with their prescribed role. This leaves the mass unchanged and cannot increase any chord at a surviving pivot. The affine rules supply the polygonal bounds of Part A. For each pivot, clock ties on any nonconstant piece can have positive chord length only along that level line. There are uniformly boundedly many such directions.

For line loads use integer changes in slope at the four projected cell corners. In cell coordinates take primitive direction $`(b,h)`$, $`b\ge |h|>0`$, and project by $`bY-hX`$. Relative to the minimum projection of a cell, the chord in parameter length is proportional to the overlap of intervals of lengths $`b`$ and $`k=|h|`$. For offset $`t`$ the overlap is

```math
(t)_+-(t-b)_+-(t-k)_++(t-b-k)_+ .
```

Multiply by the integer cell entry divided by $`160\cdot10^{12}bk`$. The normalization follows by intersecting the restrictions on the line parameter in the two coordinates. The sum is piecewise linear with integer knots. Two prefix sums of the signed corner contributions give its values at every knot. Edges erased as above only decrease this upper envelope. For $`b\ge6`$ the parameter interval has length at most $`1/b`$.

| Check | Exact value or upper bound |
|---|---|
| Mass | $`4039731200025609/2560000000000000`$ |
| Excess over $`1.57802`$ | $`25609/2560000000000000`$ |
| Axis maximum | $`39992290621767/20000000000000`$ |
| Maximum over 20 non-axis directions up to symmetry, $`b\le5`$ | $`319938318399637/160000000000000`$ |
| Tail $`b\ge6`$ | $`219915393769/150000000000`$ |
| Common exponent for both line tests and the sweep height estimate | $`31869927679/2000000000000`$ |

### From role chords to quadratics

Here the letters refer to the table arithmetic. In particular $`M`$ is the density scale. Let $`M=10^{12}`$, $`F=6M`$, $`K=F+60000`$, and let $`W_i=Mw_i`$ be the positive integer widths in decreasing order. Fix a pivot $`v`$, put $`u=W_v`$, and write $`C_i`$ for the modulus group of role $`i`$. For $`t=\min(W_i,W_j)`$ define $`D_{ij}=F\lambda_{v;ij}`$ by

```math
D_{ij}=
\begin{cases}
\max(3t,6\min(t,u)) & C_i=C_j=C_v,
\\ 3t & C_i=C_j\ne C_v,
\\ \max(2t,3\min(t,u)) & C_i\ne C_j .
\end{cases}
```

Thus $`B_{ij}=K-D_{ij}`$ is the integer matrix used by the verifier, and the angular quadratic form uses $`A=B/F`$. We have $`0 < D_{ij}\le6W_0 < F/2`$.

**A finite sum of squares.** For each pivot use 42 subsets. They are the 21 nonempty prefixes of the full width list and the 21 nonempty within-group prefixes in total. For the full list form the sequence $`b_i=\max(2W_i,3\min(W_i,u))`$. For each group form the sequence $`D_{ii}-b_i`$ restricted to that group. On each list assign to a prefix the last value in that prefix minus the following value, using zero after the last index. Denote the resulting integer weights by $`\Delta_k`$ and the prefix indicators by $`u_{ki}`$.

The data checks are
```math
\Delta_k\ge0,\qquad D_{ij}=\sum_{k=1}^{42}\Delta_k u_{ki}u_{kj}.
```
These are integer tests on the supplied widths. For reproducibility, for each of the 21 pivots build the arrays by the preceding instructions and compare both sides for each ordered pair in $`\{0,\ldots,20\}^2`$. All $`9261`$ comparisons pass in [check_ntl_lean.py](check_ntl_lean.py). For the shared price step only pivots $`18,19,20`$ are needed. Changing the order of finite summation now gives
```math
x^\top D x=\sum_{k=1}^{42}\Delta_k\left(\sum_i u_{ki}x_i\right)^2\ge0.
```

#### Direct comparison with one weighted chord

Let $`Q(x)=x^\top Bx`$. Take a nonzero $`h\ge0`$, set $`H=\sum_i h_i`$, $`f=Bh`$, $`q=Q(h)>0`$ and $`y=HJ-(\sum_i J_i)h`$. Since $`\sum_i y_i=0`$, we have $`Q(y)=-y^\top Dy`$. Expanding both sides gives

```math
H^2\big((f^\top J)^2-qQ(J)\big)
=(f^\top y)^2+q\,y^\top D y\ge0 .
```

Therefore $`qQ(J)\le(f^\top J)^2`$. This polynomial identity and the prefix sums suffice for every real $`J`$. The equality at $`J=h`$ also shows why the choice of reference can matter for sharpness.

#### Two integer tests suffice for the rounded prices

Now let $`J\ge0`$ be the chord vector, supported on the active set $`E`$, and set $`R=2^{24}`$. With $`L`$ a positive integer and $`p_i`$ nonnegative integers for $`i\in E`$, require just

```math
L^2\le Fq,\qquad Lp_i\ge R f_i\quad(i\in E).
```

Write $`p_i=0`$ off $`E`$. Nonnegativity allows summation against $`J_i`$ followed by squaring. Thus

```math
R^2qQ(J)\le R^2(f^\top J)^2\le L^2(p^\top J)^2\le Fq(p^\top J)^2.
```

Dividing by $`FqR^2`$ gives $`J^\top A J\le(p^\top J/R)^2`$. Any integers passing the tests work. The choices made in `source/fullcheck/price.cpp` are $`L=\lfloor\sqrt{Fq}\rfloor`$ and $`p_i=\lceil Rf_i/L\rceil`$. The mathematical implication uses only the two tests.

In that routine $`E`$ is determined by positive sums of the six nonnegative parent endpoint values **before** shifting the sums to construct $`h`$. Empty $`E`$ means the chord vanishes. For nonempty $`E`$, an unshifted reference is nonzero. If a shift is needed, the smallest common shift giving shifted grand total at most $`100000`$ leaves that total at least $`50000`$. Rounding down each of the 21 summands separately loses less than 21. Consequently $`h`$ remains nonzero, even though some active entries may become zero. Those roles still need the price test.

#### Interface to geometry

Let $`p_*=\min_{i\in E}p_i`$. If $`U`$ bounds the total chord on a child and $`L_i`$ bound the individual chords on its parent, then

```math
p^\top J\le p_* U+\sum_{i\in E}(p_i-p_*)L_i.
```

All terms are nonnegative. This is precisely the input to the residual interpolation and squaring step in [ENCLOSURES.md](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/ENCLOSURES.md) §5 after division by $`R`$. The geometric validity of the envelopes, containment, directed interpolation, arithmetic ranges and full tree coverage are separate obligations. The common late clock is still needed to reuse a total chord. The algebra alone does not supply that property for early pivots.

### Exact remaining input

For the purposes of Part B, fix the pivot inside its certified triangle. Each role bound is then affine in the local slope variable on a bin. The direct calculation multiplies nonnegative upper chords using the nonnegative entries of $`A`$. The shared calculation squares the preceding upper bound. Near the axes one can use a constant over a band. If necessary take the finite common refinement of the bins. A product with endpoint values $`(a_0,a_1)`$ and $`(b_0,b_1)`$ has bin mean
```math
(2a_0 b_0+a_0 b_1+a_1 b_0+2a_1 b_1)/6
```
by the degree-two rule of Part B. The same pivot barycentric weights are used on every bin. In the direct case their pair products sum to one, so the sum is bounded by the largest summed vertex-pair coefficient. In the shared case use the barycentric average of the squared vertex bounds by convexity. The matrix entries obey
```math
A_{ij}=\beta_{ij}+10^{-8}\ge(1+10^{-8})\beta_{ij},\qquad A_{ij}\le1.
```
For the last inequality the smallest width is $`50000`$ integer units and every $`D_{ij}\ge 2\min_i W_i>60000`$. Thus a bound by the square of the total nonnegative chord near an axis still bounds the **cushioned** quadratic. For direct, split and shared bins the same $`60000`$ increment is included in $`B`$.

The verifier's prefactor $`3/p_0^2`$ is $`1/(2Q_0)`$ from Part B. Assume complete coverage by valid enclosures for $`A`$ with resulting normalized bound at most $`\alpha_v`$ at every applicable pivot. Divide each resulting polynomial majorant by $`1+10^{-8}`$ to bound the discounted products in (M). The sum of bin means times lengths is then bounded by
```math
\frac{2Q_0\alpha_v}{1+10^{-8}}\le2Q_1(\alpha_v-\gamma),
\qquad
\alpha_v\left(1-\frac{Q_0}{(1+10^{-8})Q_1}\right)
\ge\frac18\left(1-\frac{Q_0}{(1+10^{-8})Q_1}\right)>\gamma .
```
All three line bounds above also leave this slack. The division uses the coefficient cushion in **every** branch. A certificate for the uncushioned coefficients alone does not justify this step.

The bin and exceptional-direction counts must be uniformly bounded. For a fixed finite table and subdivision this follows from finitely many affine pieces, bin endpoints, level lines and edge directions. The [archived proof and replay](https://github.com/agolkjaoi/no-three-in-line-lean/tree/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802) describe the geometric calculation. Its full correctness is not certified by the small checks here.

Given that input, Part A gives
```math
\liminf_{n\to\infty} F(n)/n\ge
\frac{4039731200025609}{2560000000000000}
=1.57802+\frac{25609}{2560000000000000}.
```
Hence $`F(n)\ge\lceil 1.57802 n\rceil`$ for all sufficiently large $`n`$. This supplies no effective starting size.
