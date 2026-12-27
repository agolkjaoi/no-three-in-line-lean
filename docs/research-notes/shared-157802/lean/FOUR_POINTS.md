# High lines through one passing pivot

This is the finite D3 argument for the corrected 1.57802 table. Start at [Four.rounded](NTL157/Rounded.lean) for the cutoff theorem and [Four.high_rate](NTL157/HighRate.lean) for the sharper rate. The main simplification is to compare two signed integer lifts with the same normal. This removes the split of the phase into integer and fractional parts. The fixed-coordinate count then uses only two arithmetic progressions.

## What the probability measures

Fix one passing site, its role, its signed residual tick, the phase and its coordinates modulo the label prime $`p`$. A single uniform anisotropic form $`Q`$ over $`\mathbb F_p`$ and a single uniform vector $`V\in\mathbb F_M^2`$ are drawn independently. Every direction uses this same pair. The primes are distinct, $`p>2`$. For notation local to this note let

```math
t=k/M=1/P,\qquad R=pt,\qquad U^{128}=n,\qquad
H=\lfloor U^{12}\rfloor,\qquad m=\lceil n/(UP)\rceil .
```

Here $`P`$ refers to this role alone and $`U`$ is a scale. The product of the primes and the random intercept in D1 have separate meanings.

At each integer height $`H < h\le n`$ supply at most $`8h`$ directions. Each [segment](NTL157/FourDraw.lean) has nonzero direction reductions $`D`$ modulo $`M`$ and $`D'`$ modulo $`p`$, and a finite set $`I`$ of signed offsets satisfying

```math
|j|\le N,\qquad |i-j|\le N\quad (i,j\in I),\qquad Nh\le n.
```

The event is that on some segment **more than $`4m`$ offsets pass the pivot role test**. In the design, use all sites of this role on the line through the pivot, including offset zero. The entire line matters, even sites scheduled after the pivot. Taking the full symmetric interval $`[-N,N]`$ can violate the span condition. For the true board segment the coordinate of the primitive direction with absolute value $`h`$ gives $`|i-j|h\le n-1`$. The shell of all signed vectors of maximum norm $`h`$ has $`(2h+1)^2-(2h-1)^2=8h`$ elements. Selecting primitive representatives can only reduce its size.

Assume $`n < M`$, $`8n\le k`$, $`8n^2\le M`$, $`4k\le M`$, $`0 < R\le1`$ and $`U\ge3`$. Suppose $`W,Z\ge0`$ satisfy

```math
pR\le WU^8,\qquad (P/p)^2\le ZU^{112}.
```

Write $`L_j=\lfloor\log_2 j\rfloor+2`$ for positive integers $`j`$. With $`C=1179648`$ the event has probability at most

```math
\frac{16C}{3}\left(\frac{W}{U}+\frac{L_{4n}}{U^9}\right)
+\frac{4096 Z L_n}{U^{13}}. \qquad\text{(1)}
```

Consequently a sufficient condition for probability at most $`\delta>0`$ is

```math
U\ge \big((16C/3)(W+1)+4096 Z\big)/\delta. \qquad\text{(2)}
```

This cutoff is for **one part of the deletion probability**. It gives no starting board size for the final no-three-in-line claim.

## The two certificates of a heavy segment

Let $`S`$ be the set of passing offsets. Classify its members modulo $`p`$. If every class has size at most $`m`$ and $`|S|>4m`$, there are at least $`6m^3`$ ordered triples of offsets with nonzero pairwise distinct residues. Indeed the three choices have at least $`3m,2m,m`$ options after removing the zero residue and each previously chosen class. With the pivot these are four distinct residues.

Otherwise anchor at one member of an oversized class. Subtract it from the others. The intercept shifts agree modulo the period since the two displacements agree modulo $`p`$. The differences give at least $`m`$ distinct nonzero multiples $`pj`$ with $`|j|\le K_0=\lfloor N/p\rfloor`$. Their projected slope tests hold with doubled radius $`2t`$. This includes a crowded class that does not contain the pivot. [RoleSlice](NTL157/RoleSlice.lean) and [HighRole](NTL157/HighRole.lean) prove this split for the actual cyclic-window formulas.

## Triple branch

### One signed lift

Write the ordered offsets uniquely as $`g r`$ with $`g>0`$ the gcd and $`r`$ a primitive integer vector of length three. Use the exact height $`B=\max_i |r_i|`$. The residues of $`r`$ are distinct and nonzero since $`g`$ is a unit modulo $`p`$. Also $`g\le N\le n < M`$. Put $`d=gD'`$ and write

```math
Q(z+j d)-Q(z)=L j+\sigma j^2,\qquad \sigma=Q(d)\ne0.
```

For a fixed form, the variable $`u=[p^{-1}g(D\cdot V)]_M/M-[L]_p/p`$ is uniform on a translated $`M`$-grid modulo one. The translation can depend on the form. The signed pivot residual divided by the period has magnitude at most $`t`$. Subtract it from each of the three successful tests and multiply by $`p`$. Absorbing the wrap into an integer $`s_i`$ gives

```math
|pu r_i-s_i|\le2R,\qquad s_i\equiv\sigma r_i^2\pmod p.
```

The implication is one-way, so widening a half-open endpoint here is safe. [FromPass](NTL157/FromPass.lean) derives these inequalities from the original ticks. [RoleEvent](NTL157/RoleEvent.lean) counts the preimages under the slope projection. The change of variables is used for each expected triple separately.

Let $`\ell=r\times s`$. Each minor $`r_i s_j-r_j s_i`$ for $`i\ne j`$ has absolute value at most $`4BR`$ and residue $`\sigma r_i r_j(r_j-r_i)`$. Thus every component of $`\ell`$ is nonzero modulo $`p`$, and $`(r,\ell)`$ determines $`\sigma`$. If two lifts $`s,w`$ have the same normal, $`s-w`$ is parallel to $`r`$. Bézout and primitivity give $`s-w=b r`$ with $`b\in\mathbb Z`$. Comparing one coordinate modulo $`p`$ gives $`p\mid b`$. At a coordinate of absolute value $`B`$ this yields

```math
pB\,|u-u'-b/p|\le4R.
```

For fixed $`Q`$ all acceptable grid points for this normal therefore lie within $`4MR/(pB)`$ cyclic ticks of any one of them. There are at most $`1+8MR/(pB)\le9MR/(pB)`$ choices because $`B\le n\le k`$. No interval needs to avoid wrap-around. Conditional on anisotropy the nonzero value $`\sigma`$ has probability $`1/(p-1)\le2/p`$. Hence the probability for a fixed pair $`(r,\ell)`$ is at most $`18R/(p^2 B)`$. See [Primitive](NTL157/Primitive.lean), [Normal](NTL157/Normal.lean), [Tube](NTL157/Tube.lean) and [NormalPrice](NTL157/NormalPrice.lean).

### Count the possible pairs

Set $`K=\lfloor4BR\rfloor`$ and $`\mathcal H_K=\sum_{i=1}^K 1/i`$. A normal of height zero is impossible. Up to one of six permutations and two signs, $`r=(x,y,z_0)`$ has $`z_0=\pm B`$ and $`\ell=(a,b,c)`$ has $`1\le |a|\le |b|`$. Orthogonality over the integers and modulo $`p`$ gives

```math
ax+by+cz_0=0,\qquad ax^2+by^2+cz_0^2\equiv0\pmod p.
```

Eliminating $`y`$ yields

```math
a(a+b)x^2+2acz_0 x+c(c+b)z_0^2\equiv0\pmod p.
```

The linear coefficient is nonzero, so there are at most two roots even if $`a+b=0`$ in the field. In a root class the difference of two $`x`$ coordinates is divisible by both $`p`$ and $`|b|/\gcd(|a|,|b|)`$. These divisors are coprime, and $`x`$ determines $`y`$. This gives at most

```math
2+\frac{4B}{p}\frac{\gcd(|a|,|b|)}{|b|}
```

possibilities per normal and choice of coordinates. We need no primitivity restriction in this upper count. The sum of $`\gcd(|a|,|b|)/\max(|a|,|b|)`$ over signed nonzero pairs of size at most $`K`$ is at most $`8K\mathcal H_K`$. One way to see it is to group by the largest reduced coordinate $`j`$, count at most $`8j`$ reduced pairs and at most $`K/j`$ scales, each with weight $`1/j`$. Including the $`2K`$ choices of $`c`$ and the twelve charts gives the convenient upper bound

```math
1024\left(K^3+\frac{BK^2\mathcal H_K}{p}\right).
```

See [SliceCount](NTL157/SliceCount.lean), [Stride](NTL157/Stride.lean) and [NormalCount](NTL157/NormalCount.lean).

### Add the costs

Use a union bound over normals, allowing several for a single $`r`$. Multiply by $`18R/(p^2 B)`$, use $`K\le4BR\le4n`$ and $`\mathcal H_K\le 4L_{4n}`$. At fixed $`(g,B)`$ the expected count is at most

```math
C B^2 (pR+L_{4n})/P^3.
```

The sum of $`B^2`$ over $`gB\le N`$, $`g,B\ge1`$, is bounded by $`N^3\sum_{g\ge1}g^{-3}\le2N^3`$. Thus the expected number of ordered triples is at most $`2C N^3(pR+L_{4n})/P^3`$. The logarithm multiplies only the progression term. See [BinCost](NTL157/BinCost.lean), [OneBin](NTL157/OneBin.lean), [GroupCount](NTL157/GroupCount.lean), [FourMass](NTL157/FourMass.lean) and [WitnessSet](NTL157/WitnessSet.lean).

Divide by $`6m^3`$, sum over the directions and use $`\sum_{h>H}h^{-2}\le1/H`$. The resulting cost is at most

```math
\frac{8C(pR+L_{4n})n^3}{3P^3m^3H}.
```

Now $`m\ge n/(UP)`$ and $`H\ge U^{12}/2`$. This gives the first term in (1). [HeightSum](NTL157/HeightSum.lean) uses finite sums throughout.

## Crowded classes and the common draw

Test all $`2K_0`$ nonzero signed offsets in the doubled window. The mean is $`8K_0t`$. We have $`16K_0t\le m`$ from $`h>H\ge16U`$ and $`Nh\le n`$. A count of at least $`m`$ therefore implies deviation at least $`m/2`$. The doubled-window variance estimate gives probability at most $`256tL_n K_0/m^2`$. This auxiliary event is impossible unless $`m\le 2K_0`$, so only heights $`h\le 2n/(pm)`$ contribute. The factor two allows use of the full signed set after subtraction.

Summing $`8h`$ times the last probability with $`K_0\le n/(ph)`$ gives

```math
\frac{4096t L_n n^2}{p^2 m^3}
\le \frac{4096 L_n}{U^{125}}(P/p)^2
\le \frac{4096 Z L_n}{U^{13}} .
```

[CrowdTail](NTL157/CrowdTail.lean) and [CrowdSum](NTL157/CrowdSum.lean) give this estimate. [HighAlarm](NTL157/HighAlarm.lean) sums the two indicators pointwise before averaging, so no independence between directions is used. For (2), the elementary estimate $`U\le 2^{\lfloor U\rfloor}`$ gives $`L_{4n}\le 4+128U\le U^8`$ for $`U\ge3`$. Also $`L_n\le U^{12}`$. See [Absorb](NTL157/Absorb.lean).

For the deterministic load estimate suppose $`UP\le n`$ and the raw mass of any passing site of this role is at most $`b\le C_0 P/n`$, $`C_0\ge0`$. The upper ceiling bound gives $`4mb\le8C_0/U`$. This is [Four.ceiling_cap](NTL157/Rounded.lean). Add this allowance for each role in [Mark.cap](NTL157/Mark.lean). The random deletion estimate at a given pivot uses only its own role.

## Scale choices for the intended application

The following checks explain why the finite hypotheses suit the design. They are paper arguments. The 21-role exponent inequalities themselves are proved in [BinCost](NTL157/BinCost.lean) and [Table](NTL157/Table.lean).

For a role with exponents $`a,w`$ take $`n^a\le p\le C_p n^a`$, $`M>n^{12}`$ and $`k=\lceil M n^{-w}/p\rceil`$. Then

```math
pR\le C_p n^{a-w}+p^2/M,\qquad P/p\le n^w,\qquad P\le C_p n^{a+w}.
```

Here $`a-w\le8/128`$, $`2w\le112/128`$ and $`a+w\le112/128`$. Thus $`W=C_p+1`$ and $`Z=1`$ work eventually and $`UP\le n`$ eventually. Since $`w>0`$, the window shrinks. Also $`k\ge n^{12-a-w}/C_p`$, which gives the required mesh for large $`n`$.

Here is one explicit option for these scale checks. For the nine labels start the nine successive doubling intervals at $`\max(4,\lceil n^a\rceil)`$ separately for each label. Bertrand's postulate supplies at least nine choices, so we can avoid all previous primes. This harmless change at small values ensures $`5\le p\le2048 n^a`$ and $`p\ge n^a`$. Take $`U\ge3`$ and $`n^{12} < M<2n^{12}`$ prime. With $`D_0=20000000`$ the smallest width exponent is $`1/D_0`$. Bernoulli's inequality gives

```math
(1-1/(2D_0))^{D_0}\ge1/2\ge1/n .
```

Hence $`n^{-w}\le1-1/(2D_0)`$. Since $`p/M\le2048/n^{11}\le1/(2D_0)`$, the ceiling still gives $`R\le1`$ and then $`4k\le M`$. Also $`p^2/M<1`$, $`P\le2048 U^{112}`$, $`U^{15}\ge2048`$ and $`k=M/P\ge n^{11}/2048\ge8n`$. Thus $`W=2049`$, $`Z=1`$ work for this part already at $`U\ge3`$. These choices do not assert any effective cutoff for D4, D5 or E.

The [grid application](LINES.md) now supplies the incident segments from the board. It returns to the recentered draw using the role factorization, then combines both line tests into the single alarm of [Plane.Plan.Bounds](NTL157/Clip.lean). The [fixed-loss sweep](SCALES.md) is now formalized. Constructing the particular primes, windows and form data and bounding the [remaining mean error](SHIFTS.md) are open. This result uses the corrected table's extra width bound and makes no claim for arbitrary widths satisfying only the general assumptions.
