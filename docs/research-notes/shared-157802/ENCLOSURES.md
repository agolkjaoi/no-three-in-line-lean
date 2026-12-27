# Enclosing the angular cost on whole triangles

[Overview and replay](README.md) · [Derivation](PROOF.md) · [Near-axis bound](AXIS_PROOF.md) · [Audit](AUDIT.md)

**Unrefereed mathematical appendix.** This appendix explains why the bounds used in the [angular verifier](source/fullcheck/) are intended to hold throughout each triangle of pivot positions. It describes the corrected table and the saved subdivision trees in the [replay archive](ntl_157802_full_replay_20261225.zip). The argument is separate from the [probability lemma](FILTER_LEMMA.md). The replay can check the numerical inequalities only to the extent that the enclosures and their implementation are sound.

## 1. What the verifier must cover

Use [the two clocks, roles and discounts](PROOF.md#2-input-and-order) of the draft. Positions $`z=(X,Y)`$ here are in cell coordinates, with the square of side 160. Let $`J_i(z,u)`$ be the integral of the density along $`z+r u`$, restricted to earlier sites of role $`i`$, divided by 160. The parameter $`r`$ runs over both signs. A direction and its reverse give the same integral, so the four charts in the draft can be written as two signed charts

```math
u_1(t)=(1,t),\qquad u_2(t)=(t,1),\qquad -1\le t\le1.
```

For each pivot role $`v`$ put $`A_{ij}=1+10^{-8}-\lambda_{v;ij}`$. The goal on the whole part of a triangle with role $`v`$ is

```math
H_v(z)=a_{C_v}+w_v+\frac{3}{\pi^2}
  \sum_{j=1}^2\int_{-1}^1 J(z,u_j(t))^\top A J(z,u_j(t))\,dt <1 .
```

The square of the speed in the line integral cancels the angular Jacobian. The signed parts of the same chord must be added **before** squaring so that their cross terms are included.

### Pivot triangles and possible roles

[patch.py](source/fullcheck/patch.py) enumerates positive-density cells $`(i,j)`$ with $`i\ge j`$, using both triangles of each cell off the main diagonal and one of the two on the diagonal. Transposition gives the rest by symmetry. Joining the three edge midpoints gives four children. The denominator $`D=100000\cdot2^{14}=1638400000`$ represents their coordinates exactly through depth 14.

In the interior of each root triangle the distance $`|X-Y|`$ stays between two consecutive integers. Consequently no early distance threshold crosses that interior. The extrema of the affine field $`\tau`$ on any subtriangle occur at its vertices. For each role interval $`[l,h)`$ the tests $`\min\tau < h`$ and $`\max\tau\ge l`$ include every possible role. For each such role extend its affine pivot clock to the whole triangle and use its own discount matrix and exponent charge. The verifier takes an upper bound for all these roles. The one-sided limits at partition edges are covered by the incident pieces. Grid sites on the fixed partition boundaries may be discarded as in the filtering argument.

The [table check](source/review/audit_table.py) verifies transposition symmetry, nonconstancy of the active clocks and the following special property. If any corner of a cell has $`\tau<0.978`$, then $`S=\tau`$ throughout the cell. Otherwise $`S\ge0.978`$ throughout the cell. Thus for a late pivot the total earlier chord can be bounded using only $`S(z')\le S(z)`$. On the part of the pivot triangle where $`v`$ is extrapolated, the total-chord routine rounds each pivot vertex threshold up to at least $`0.978`$ before interpolating. This only enlarges the permitted set and includes all early predecessors. The role-by-role computation still distinguishes all 21 roles. For an early pivot it uses the clock $`U`$ on the early stage alone. Ties for a fixed pivot contribute zero to the angular integral because the clocks are nonconstant on their triangles.

### The interpolation property

Let $`z_a`$, $`0\le a\le2`$, be the vertices of one pivot triangle and let $`z=\sum_a\alpha_a z_a`$ in barycentric coordinates. For a slope bin $`I=[t_0,t_1]`$ write $`t=(1-s)t_0+st_1`$, $`0\le s\le1`$. The essential output of [support.cpp](source/fullcheck/support.cpp) is a set of six nonnegative vectors $`L_{ae}`$, one for each vertex and slope endpoint, with

```math
J(z,u_j(t))\ \le\ \sum_{a=0}^2 \alpha_a\bigl((1-s)L_{a0}+sL_{a1}\bigr)
\qquad\text{(1)}
```

componentwise for all pivots under consideration and almost every slope. The same construction applies to a scalar total chord. Sampling the actual values at the six endpoints would not establish (1). Sections 2 and 3 derive the bounds before integrating them.

## 2. Whole cells and signed sums at grid vertices

A cell can be included as a whole if it precedes every relevant pivot and the role is constant on its interior. In total-chord mode the role test is unnecessary. For example, let $`m_0,M_0`$ be the minimum and maximum of the threshold at the three pivot vertices in units of $`1/(DM)`$, with $`M=10^{12}`$ the table scale. For the total chord, discard a cell if its minimum integer $`S`$ value is at least $`\lceil M_0/D\rceil`$. Include the whole cell if its maximum is at most $`\lfloor m_0/D\rfloor`$. All remaining cells go through the half-plane bounds in Section 3.

### The positive-part formula

In the first chart, for $`t\ne0`$, the cell chord length in cell units is

```math
\mathrm{sgn}(t)\sum_p \epsilon_p
       [p_x-X+(Y-p_y)/t]_+,\qquad [x]_+=\max(0,x).
\qquad\text{(2)}
```

The signs $`\epsilon_p`$ are $`(-,+,+,-)`$ in the order southwest, southeast, northwest, northeast. To obtain (2), intersect the interval of $`r`$ satisfying the horizontal cell bounds with the one satisfying the vertical bounds. For intervals $`[a,b],[c,d]`$ their intersection length is $`[b-c]_+-[a-c]_+-[b-d]_++[a-d]_+`$. Negative $`t`$ reverses the second interval's endpoints. Exchange coordinates for the other chart.

Multiply by the cell density and sum the signed coefficients at each shared vertex **within the same role**. In total-chord mode all roles can be combined. In particular, the four contributions at a vertex surrounded by cells of the same density cancel.

### Interpolation and the correction for division by slope

Write $`t=\sigma(k+s)/f`$, with $`\sigma=\pm1`$, $`k\ge1`$, $`0\le s\le1`$ and integer slope denominator $`f`$. Initially take endpoints in increasing order of $`|t|`$. Multiplying the expression inside the positive part by $`k+s`$ gives

```math
(p_x-X)(k+s)+\sigma f(Y-p_y).
```

This is affine in each of pivot and slope separately. For a positive coefficient, convexity bounds its positive part by the interpolation of the six endpoint positive parts. For a negative coefficient $`c`$, both $`0`$ and $`cx`$ bound $`c[x]_+`$ from above. Choose one of the two expressions for the entire bin and triangle. The midpoint in slope and either the centroid or the centre of the bounding rectangle guide this choice. Either choice is valid if used at all six endpoints.

After division by $`k+s`$, the upper endpoint receives weight $`s(k+1)/(k+s)`$, which exceeds $`s`$ by $`s(1-s)/(k+s)\le1/(4k)`$. Thus for upper endpoint data $`u_0,u_1`$ at a pivot vertex, adding

```math
\frac{[u_1-u_0]_+}{4k}
```

to **both** values restores an upper bound under ordinary linear interpolation. The initial weights are nonnegative, so this works with endpoint values already rounded upward. Reverse the endpoint order for negative slopes. Bins touching zero use the half-plane method instead of (2).

### Computing the signed sums

[hinge.h](source/fullcheck/hinge.h) computes these sums using differences between successive active sets. At any vertex at most four cells contribute. For a positive coefficient, activation at a fixed pivot vertex is a linear inequality in the integer slope endpoint. For a negative coefficient the common choice is a linear inequality in the bin index. Each changes only at a range boundary. Recording changes and taking prefix sums gives the same affine coefficients as explicit enumeration.

In total-chord mode, after any chart exchange, put $`X_a=D(z_a)_x`$ and $`Y_a=\sigma D(z_a)_y`$. At grid vertex $`(x,j)`$ and integer slope endpoint $`u\in[a,b]`$ the scaled positive-part argument is

```math
(Dx-X_i)u+fY_i-f\sigma Dj
```

for pivot vertex $`i`$. Bound the first two terms independently of $`j`$ between

```math
L=f\min_iY_i+\min(ap,bp),\quad p=Dx-\max_iX_i,
\qquad
H=f\max_iY_i+\max(aq,bq),\quad q=Dx-\min_iX_i.
```

Rows satisfying $`f\sigma Dj\le L`$ are active throughout. Those with $`f\sigma Dj\ge H`$ contribute zero. At equality in both tests the argument is zero. The code uses column prefix sums of the signed vertex weights and their first moments in $`j`$ to include the always-active rows. Only the intervening rows need individual tests. For a bin, the shared negative-coefficient decision is updated before evaluating the left endpoint. Positive-coefficient changes at the next endpoint then give the right endpoint. This preserves the common decision on the entire bin.


## 3. Clipping cells by clock and role boundaries

The [clipping routine](source/fullcheck/support.cpp) splits each remaining cell into triangles and intersects them with the half-planes for the relevant $`\tau`$ interval and the predecessor condition. For $`z'=z+r u_j(t)`$, each constraint becomes

```math
q(t)r\le c(z)
```

with $`q`$ affine in $`t`$ and $`c`$ affine in $`z`$, since the pivot threshold is also affine. A positive $`q`$ supplies an upper bound for $`r`$, and a negative $`q`$ supplies one for $`-r`$. Pick one valid face for each sign. The positive part of the sum of their two bounds is an upper bound on the length, even if another face cuts off more of the chord. The code uses floating point to propose faces, checks signs and admissibility with integers, and can always fall back to the two cell sides along the dominant coordinate.

### Bounds for a face

At one pivot vertex let $`d=c(z_a)`$ and let $`q_0,q_1`$ be the two endpoint values of the positive denominator $`|q(t)|`$ on the interval. For $`d>0`$, the function $`d/|q|`$ is convex, so use the secant. For $`d\le0`$ it is concave, so use the tangent at the midpoint. The tangent endpoints are

```math
\frac{4d q_1}{(q_0+q_1)^2},
\qquad
\frac{4d q_0}{(q_0+q_1)^2}.
```

A zero denominator at one endpoint is allowed only if $`d\le0`$ at **all** pivot vertices. The isolated parallel direction has measure zero. If $`q`$ vanishes identically, the face can be ignored for an upper bound, or the piece discarded if $`c`$ is strictly negative throughout. For each fixed slope the face bound before rounding is affine in $`c`$. Interpolating the vertex bounds therefore bounds every pivot. Summing the two faces and taking positive parts at the six endpoints preserves (1) by convexity.

The C++ routine rounds upper bounds for signed line parameters toward positive infinity in units of $`1/D`$. For the tangent it rounds the midpoint value $`2d/(q_0+q_1)`$ up first and may raise it to $`-1000`$. Both endpoint factors $`2q_j/(q_0+q_1)`$ are nonnegative, so this avoids squaring the denominator without reversing the bound. If necessary it falls back to the cell side. A whole interval can also use the uniform length bound 1 because the dominant coordinate travels through a single unit cell. The replacement applies uniformly over the whole interval and triangle.

### Reusing a pair of faces

If the same pair is admissible across consecutive bins, sign validity extends from the two extreme endpoints by affinity. The pair need not minimise the bound in the intervening bins. The code separates poles and tests for zero endpoints, then may group $`w=4,8,16,32,64`$ or $`128`$ bins. A floating-point relative-variation estimate only proposes the group size. A short remainder can be evaluated bin by bin.

Let $`L,H`$ be the signed upper endpoint values for the sum of the two faces, in integer units, at one pivot vertex on a group of $`w`$ bins. First restrict the affine upper bound to the finer endpoints and then take the positive part. At endpoint $`k`$ the result is

```math
\max\left(0,\left\lceil\frac{(w-k)L+kH}{w}\right\rceil\right),
\qquad 0\le k\le w .
```

Convexity gives the required interpolation inequality inside each fine bin. The implementation increments the numerator by $`H-L`$ and uses a shift for division after adding $`w-1`$. If the signed upper values are all nonpositive over a group, its contribution is zero.

### Restricting the slopes considered

Subtract the pivot triangle's bounding rectangle from the cell to enclose every possible displacement in a rectangle $`[a,b]\times[c,d]`$ after exchanging coordinates if necessary. A contributing slope must give a line $`(r,tr)`$ meeting this rectangle. Negating both intervals preserves the line and allows $`b>0`$ for a nondegenerate cell. For $`a>0`$, the range of $`t`$ is bounded below by $`c/b`$ when $`c\ge0`$ and $`c/a`$ otherwise, and above by $`d/b`$ when $`d\le0`$ and $`d/a`$ otherwise. If $`a=0`$, keep only the bounds with positive denominators. If the horizontal interval straddles zero, the routine may keep the entire chart. In all cases $`|t|\le1`$ implies $`|tr|\le\max(-a,b)`$. Integer floors and ceilings widen the range of eligible slope bins. A slope touching only an isolated boundary has no effect on the integral. For bins touching the axis, a displacement of at most $`160/f`$ in the transverse coordinate is necessary. The preliminary filter can use the coarser base denominator, which only widens that test.

**Related archived calculation.** The earlier `extended/kernel_ja.md` treats a single half-ray $`r\ge0`$ with integer radial endpoints $`l < h`$ in the chosen radial units. This separate pruning test explains the role of directed rounding in the archived implementation. The published triangle evaluator uses the rectangle and face tests above. In the half-ray calculation, the effective constraint for bin $`j`$ is $`q(j)r\le c`$ after selecting the appropriate slope endpoint, where $`q(j)`$ is affine in $`j`$. Process constant constraints first. For one additional constraint, the conditions for the rounded interval still to have positive length are

| Right-hand side | Outward rounding for an upper bound | Inward rounding for a lower bound |
|---|---|---|
| $`c>0`$ | $`q(j)l < c`$ | $`q(j)(l+1)\le c`$ |
| $`c=0`$ | $`q(j)\le0`$ | $`q(j)\le0`$ |
| $`c<0`$ | $`q(j)h < c`$ | $`q(j)(h-1)\le c`$ |

For instance, if $`c,q(j)>0`$, the outward upper endpoint is $`\lceil c/q(j)\rceil`$, and it exceeds $`l`$ precisely when $`q(j)l < c`$. For $`c<0`$, a nonempty interval needs $`q(j)<0`$, with outward lower endpoint $`\lfloor(-c)/(-q(j))\rfloor < h`$. The inward cases use the next integer inside the interval. Each condition is linear in $`j`$, so intersecting them gives a necessary range of bins. Outside it at least one constraint kills the rounded length by itself. Inside it, keep the final clipping step, since passing all individual tests need not make the intersection nonempty. The archived routine uses signed floor division and compares bounds after division to avoid large products.

## 4. Integrating the direct bound

For a symmetric matrix $`B`$ with nonnegative entries, (1) bounds $`J^\top B J`$ by the same expression evaluated on the interpolating vector. Integrating its products in $`s`$ gives the six symmetric coefficients

```math
K_{ab}=\sum_{\text{charts},I}\frac{|I|}{6}
\left(2L_{a0}^\top B L_{b0}+L_{a0}^\top B L_{b1}
+L_{a1}^\top B L_{b0}+2L_{a1}^\top B L_{b1}\right).
```

The integrated quadratic form is at most

```math
\sum_{a,b}\alpha_a\alpha_b K_{ab}\le\max_{a\le b} K_{ab},
```

since the products of the barycentric coordinates are nonnegative and sum to one. Positive definiteness is unnecessary. The same barycentric coordinates apply to every direction, so the maximum is taken **after** summing over all slope bins and charts.

The direct method takes $`B=A`$. A second method for late roles sets $`m=\min_{ij}A_{ij}=1+10^{-8}-w_0/2`$ on this table and uses

```math
J^\top A J=m\left(\sum_i J_i\right)^2+
J^\top(A-m\mathbf1\mathbf1^\top)J .
```

Both terms have nonnegative coefficients. Evaluate the first with the scalar total chord and the second with all 21 components. They may use different slope meshes. Add the resulting coefficients for each common pair $`(a,b)`$ before maximising. [driver.py](source/fullcheck/driver.py) applies $`3/\pi^2`$ to the integrated term and adds $`a_{C_v}+w_v`$ separately.


## 5. Sharing the 21-component calculation across late pivots

### A single weighted chord

Fix $`v\in\{18,19,20\}`$ and write $`\Lambda_{ij}=\lambda_{v;ij}`$. The [table routine](source/fullcheck/shared.py) checks the following facts using integers scaled by $`6M`$. In descending order of width exponents, put

```math
b_j=\max(w_j/3,\min(w_v,w_j)/2),\qquad d_j=\lambda_{v;jj}-b_j .
```

For $`i\le j`$ the discount is $`b_j+\mathbf1_{C_i=C_j}d_j`$. The $`b_j`$ are nonnegative and nonincreasing. The $`d_j`$ have the same properties within each modulus group. Let $`\Delta b_j`$ denote the difference from the next term and $`\Delta d_j`$ the difference from the next term in the same group, using zero after the last term in either sequence. Telescoping gives, for every real vector $`x`$,

```math
x^\top\Lambda x=
\sum_j\Delta b_j\left(\sum_{i\le j}x_i\right)^2+
\sum_j\Delta d_j\left(\sum_{i\le j,\ C_i=C_j}x_i\right)^2\ge0 .
```

In particular, $`A=(1+10^{-8})\mathbf1\mathbf1^\top-\Lambda`$ is nonpositive as a quadratic form on the hyperplane $`\mathbf1^\top x=0`$ and hence has at most one positive eigenvalue.

Take any nonzero $`h\ge0`$. Since $`A`$ has positive entries, $`h^\top Ah>0`$. If $`h^\top Ay=0`$, then $`y^\top Ay\le0`$, since otherwise the restriction to the span of $`h,y`$ would be positive definite. Apply this to $`y=J-h(h^\top AJ)/(h^\top Ah)`$ to obtain

```math
J^\top A J\le(c^\top J)^2,\qquad c=\frac{Ah}{\sqrt{h^\top Ah}}>0.
\qquad\text{(3)}
```

The difference between the right and left sides is $`-y^\top Ay`$. It vanishes if the role proportions match $`h`$. The choice of $`h`$ affects tightness only.

### A residual on the ancestor and a total chord on the child

For an ancestor triangle $`P`$ and a coarse bin $`I`$, let $`L_i(z,t)`$ be the upper envelope from (1) for role $`i`$. Define $`E`$ to contain the roles for which at least one of the six integer endpoint values is positive. Outside $`E`$ the contribution is zero throughout $`P\times I`$. An empty $`E`$ gives zero for the whole bin.

To choose $`h`$, [price.cpp](source/fullcheck/price.cpp) sums the six integers for each role, then shifts every sum right by the same number of bits. It uses the smallest shift bringing the shifted grand total down to at most $`100000`$. If a shift is necessary, that grand total is still at least $`50000`$ and the losses from separately truncating the 21 entries sum to less than 21. Thus $`h`$ remains nonzero. Define the active set $`E`$ **before** truncation.

Set $`F=6M`$, $`B=FA`$, $`R=2^{24}`$ and $`f=Bh`$. For active entries compute

```math
L_*=\left\lfloor\sqrt{F\sum_i f_i h_i}\right\rfloor,\qquad
R\widehat c_i=\left\lceil Rf_i/L_*\right\rceil .
```

The initial floating-point square root is adjusted using integer square comparisons until the floor is exact. Since $`L_*>0`$, rounding the denominator down and the quotient up ensures $`\widehat c_i\ge c_i`$.

For $`\eta=\min_{i\in E}\widehat c_i`$, a child triangle $`P'\subseteq P`$ and a fine bin $`I'\subseteq I`$, let $`U`$ bound the total chord on $`P'\times I'`$. Then

```math
c^\top J\le \eta U+R_P,\qquad
R_P=\sum_{i\in E}(\widehat c_i-\eta)L_i .
\qquad\text{(4)}
```

All coefficients in (4) are nonnegative. Only seven integers per coarse bin need to be stored, namely $`R\eta`$ and the six endpoint values of the residual in units of $`1/(R\cdot10^6)`$. All late roles use the same $`S`$ for $`U`$, but their prices and residuals are role-specific. Equation (4) bounds a linear form before squaring. It is an alternative to the decomposition with $`m`$ in Section 4, so no bin receives two discounts.

### Restriction and integration

For a depth difference $`\delta`$, the three child vertices have barycentric coordinates in the ancestor with common denominator $`g=2^\delta`$. [shared.py](source/fullcheck/shared.py) computes them by determinants, checking exact divisibility, nonnegativity and row sums equal to one after scaling back. If the mesh ratio is $`r`$, each fine slope endpoint has a position with denominator $`r`$ in the coarse bin. Store negative slopes in increasing signed order as well. Restrict the residual to the child vertices and then to the fine slope endpoints, rounding upward after each interpolation. Add the fine bound $`\eta U`$ and round the result up to units of $`10^{-6}`$.

For vertex $`a`$ of the child write $`p_a,q_a`$ for the resulting two values in a fine bin. Its squared affine interpolant integrates to $`|I'|(p_a^2+p_a q_a+q_a^2)/3`$. Convexity of the square bounds the interpolated square at any pivot by the barycentric average of the three vertex squares. Every late modulus group is a singleton, so $`a_{C_v}=w_v`$. With the factor of three cancelled, (3) and (4) give

```math
H_v(z)\le\sum_{a=0}^2\alpha_a U_a,\qquad
U_a=2w_v+\frac{1}{\pi^2}\sum_{\text{charts},I'}|I'|
    (p_a^2+p_aq_a+q_a^2).
\qquad\text{(5)}
```

The [near-axis substitution](AXIS_PROOF.md) can replace a whole bin with a common constant bound at all three vertices. This preserves (5).

## 6. Passing a bound down the tree

Equation (5) is an affine upper bound on the entire relevant part of the triangle. If several pivot roles are possible, use the maximum over their upper bounds at **each vertex**. For a uniform bound from Section 4 assign the same value to all three vertices. For any one role the combined affine function is at least its own bound, since the barycentric weights are nonnegative.

A triangle can have $`\max_a U_a\ge1`$ and still certify some of its children. At an edge midpoint the affine function takes the exact mean of the two endpoint bounds. If all three restricted values on one child are strictly below one, the child passes without a new slope integral. A failed upper-bound test means further work is needed. It gives no lower bound on the risk.

The [schedule](source/fullcheck/schedule.py) can also share a residual across several generations by repeating the exact containment test of Section 5. This is distinct from passing down the final affine bound. The [replay](source/fullcheck/scan.py) reads the saved subdivision choices and recomputes the bound for each terminal, including any ancestor calculation needed for it.

## 7. Arithmetic and coverage checks

The bounds below apply to this table, the prescribed meshes and the triangles generated by this verifier.

- **Slope partitions.** A uniform mesh of denominator $`n`$ has $`4n`$ bins across the two signed charts. Here $`n`$ is the base mesh parameter. The nonuniform mesh uses $`|t|`$ boundaries $`0,1/32,1/8,1/2,1`$, with denominators $`8n,4n,2n,n`$. Across charts and signs the band counts are $`n,3n/2,3n,2n`$, totalling $`15n/2`$. The corresponding integer integration weights in units of $`1/(8n)`$ are $`1,2,4,8`$. The largest allowed denominator is $`65536`$.
- **Face calculations.** The integer clock values at grid vertices have absolute value below $`10^{15}`$. With coordinates scaled by $`D`$, the half-plane right sides have absolute value below $`3\cdot10^{27}`$, and the directional coefficients after multiplication by the slope denominator are below $`2.63\cdot10^{20}`$ in magnitude. The midpoint-first tangent calculation keeps intermediate products below $`10^{35}`$. The magnitude of the two-face endpoint sum is bounded by $`4000D`$, and multiplication by 128 gives at most $`8.39\cdot10^{14}`$. The slope range calculation uses numerators at most $`160D(65536+1)`$ in magnitude and divides only by positive denominators.
- **Vertex sums.** Each signed vertex weight has magnitude at most $`48M`$. A column has at most 161 vertices, so a column first moment has magnitude at most $`161\cdot48M\cdot160`$. The sum of absolute weights is at most $`161^2\cdot48M`$. These quantities fit in signed 64 bits. Activation tests stay below $`2.1\cdot10^{17}`$ in magnitude. The global first moments and subsequent weighted sums use signed 128-bit integers.
- **Direct integrals.** After multiplying lengths by densities and summing, the code divides by the coordinate and density scales and by 160, rounding the normalised chord upward in units of $`10^{-6}`$. A component above $`10^8`$ in these units rejects the calculation at that precision. A return value of 1000 signals failure. The direct accumulation in one call is bounded by

```math
6(4\cdot65536)(21\cdot10^8)^2(6M+60000)<4.17\cdot10^{37}<2^{127}.
```

- **Shared integrals.** In Section 5 each $`f_i`$ is at most $`(F+60000)10^5`$, the radicand is below $`3.61\cdot10^{35}`$ and the code checks $`R\widehat c_i\le2R`$. The stored residual endpoints are at most $`21\cdot2R\cdot10^8`$. With $`g,r\le16`$ the two separately rounded interpolation steps keep the signed 64-bit intermediate values below $`1.13\cdot10^{18}`$. The signed 128-bit accumulation in one call is at most

```math
3\cdot262144\cdot(44\cdot10^8+1)^2<1.6\cdot10^{25}.
```

- **Final comparison.** Python uses arbitrary-precision integers and fractions when combining the weighted bands. [driver.py](source/fullcheck/driver.py) verifies $`\pi>3.14159265358979`$ with Machin's formula and alternating arctangent series. Using this lower bound in the denominator increases the upper bound. Acceptance requires a strict rational comparison with one.
- **Coverage.** The [separate tree parser](source/review/validate_forest.py) checks the file headers, root assignments, depth limit, four children per split and complete consumption of each shard. In the [recorded replay](source/review/replay.log), $`23949`$ roots and $`5016797`$ splits give $`23949+3\cdot5016797=15074340`$ terminals across 120 shards. No terminal remained unresolved. The [full replay instructions](README.md#reproduce-the-checks) and [sample cross-checks](independent/README.md) describe different tests. Parsing the tree or matching samples cannot by itself prove the enclosure inequalities.

### Sources in the archive

The mathematical arguments above draw on the Japanese notes under `original/notes/` in the replay archive. Sections 1–4 use `ntl_curve_157802_ja.md`, Section 3 of `ntl_fast_157802_ja.md`, `bulk35/bulk_ja.md`, `faces35/face35_ja.md` and `extended/kernel_ja.md`. Sections 5–6 use `rankfast/rank21_ja.md`, Section 3 of `ntl_shared_157802_ja.md` and Sections 2–3 of `ntl_planes_157802_ja.md`. The historical timing estimates and search results concern earlier stages. The numerical claims in this appendix refer to the corrected replay.
