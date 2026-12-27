# Deleting short pairs and paying for shared quadratic forms

**Local Lean checkpoint, 27 December 2026.** This is a partial formalization of D4–D5 for the corrected 1.57802 input. The bundled implication is [GridLine.target_of_bundled](NTL157/PartnerTarget.lean). It uses [target_of_separated](NTL157/ShortTarget.lean) and then [target_of_shifts](NTL157/ShiftTarget.lean). Section 4 specifies what remains to be supplied. In particular, a conditional implication here does not prove the numerical lower bound on its own.

## 1. Delete before taking an average

Use the integer version of the common draw in [Label](NTL157/Label.lean). The base is $`B=2001`$, the large prime is $`M`$ and $`G=BM`$. The phase is $`\theta\in\mathbb Z/M`$ and the signed pivot tick $`z`$ is uniform on $`[-V,V)\cap\mathbb Z`$. Use the labels $`c,x,y\in\{1,\ldots,9\}`$ of the pivot and two predecessors, respectively. Thus the label is one plus the zero-based group index in [Table](NTL157/Table.lean).

The two displacements are $`iD,bD`$ with $`0 < b\le J`$, $`0<|i|\le b`$, $`i\ne b`$ and $`\gcd(b,i)=1`$. Let $`W`$ bound both predecessor radii **in ticks**, so the two scaled radii $`r,s`$ obey $`r+s\le2bW`$. Set

```math
k=b-i,\qquad m=b(c-x)-i(c-y),\qquad a=b(c^2-x^2)-i(c^2-y^2),
\qquad w=Ma+kz+Bm[\theta]_M.
```

This is exactly the phase difference used by the large-coefficient rule in [SHIFTS.md](SHIFTS.md), as proved in [ShortIndex](NTL157/ShortIndex.lean). The tests on the short cutoff are

* $`2001\cdot16J < M`$,
* $`18(W+V) < M`$ if $`x\ne y`$,
* $`2J(W+V) < G`$ if $`c=x=y`$.

### Direct support at the original sites

For a given slope $`\Lambda`$, project the passing residuals of the two sites to the base period. Their signed representatives $`v_1,v_2`$ have absolute values at most $`W`$. The first satisfies

```math
v_1\equiv z+M(c^2-x^2)+B\big(i[D\cdot\Lambda]_M+(c-x)[\theta]_M\big)\pmod G.
```

Use $`b,y`$ for the second. The projections remove the whole quadratic terms and the integer part of the intercept. Subtracting $`i`$ times the second congruence from $`b`$ times the first cancels the slope. Therefore a nonzero product of the two original masses implies

```math
|w-Gt|\le 2bW\quad\text{for some integer }t. \qquad\text{(1)}
```

[ShortResidual](NTL157/ShortResidual.lean) proves this at the actual pivot draw for aligned label sites. It requires no coprimality of the two slopes after inserting the label primes.

If $`x\ne y`$ and $`m=0`$, then $`b\mid c-y`$ and both $`c-x,c-y`$ are nonzero. Thus $`b\le8`$ and $`a=b(c-x)(x-y)`$ has absolute value between 1 and 512. It follows that $`|M(a-2001t)|\ge M`$ for every integer $`t`$. But (1) would give at most $`2b(W+V) < M`$. This [resonance exclusion](NTL157/ShortResonance.lean) holds **for every primitive denominator**, without $`b\le J`$. If $`x=y\ne c`$ then $`m=k(c-x)\ne0`$.

For $`c=x=y`$, use the full period $`pG`$ of that label instead. Suppose the projected quadratic values at the three positions agree with one anisotropic form $`Q`$ at $`Z,Z+iD,Z+bD`$ over the label field. The [quadratic identity](NTL157/ShortCommonForm.lean)

```math
i[Q(Z+bD)-Q(Z)]-b[Q(Z+iD)-Q(Z)]=ibkQ(D)
```

cancels the linear terms. For a surviving index, $`D\ne0\bmod p`$ and $`p\nmid ibk`$. Thus the offset lift $`\ell\equiv ibkQ(D)\pmod p`$ is nonzero modulo $`p`$. The stronger necessary condition is $`|kz+G\ell-pGt|\le2bW`$, impossible since $`2bW+|kz| < G`$. See [ShortCommonTick](NTL157/ShortCommonTick.lean) and [ShortCommon](NTL157/ShortCommon.lean). This argument excludes the raw product **before averaging over forms**. Averaging a fictitious zero lift into this branch could destroy the conclusion.

### One event for the nonzero frequencies

Mark a sample bad for the label triple if any of its short pairs has $`m\ne0`$ and

```math
|Bm[\theta]_M+kz-Mt|\le2JW\quad\text{for some integer }t. \qquad\text{(2)}
```

Reduction of (1) modulo $`M`$ gives (2) directly. This loses a fixed constant in the width and removes the offset $`Ma`$. Since $`|m|\le16J`$, the coefficient $`Bm`$ is invertible modulo $`M`$. For fixed $`z`$ and one affine rule with radius $`R`$, each signed residual in $`[-R,R]`$ determines at most one phase. Thus $`s`$ rules cover at most $`s(2R+1)`$ phases, even if their windows overlap. See [ShortCount](NTL157/ShortCount.lean).

The following cap $`C`$ on the number of bad phases is [proved for every tick](NTL157/ShortRate.lean).

| Labels | $`C`$ |
|---|---|
| $`c=x=y`$ | $`0`$ |
| $`x=y\ne c`$ | $`2J(4JW+1)`$ |
| $`x\ne y`$ | $`\min\{J(2J+1)(4JW+1),(32J+1)(4J(W+V)+1)\}`$ |

For the second row only $`1\le k\le2J`$ matters. In the last row the first bound enumerates $`(b,i)`$ in a rectangle. The second drops $`kz`$ by increasing the radius by $`2JV`$, leaving only the frequency in $`[-16J,16J]`$. Both hold simultaneously, so the smaller can always be used. With the fixed-loss cutoffs in [SHIFTS.md](SHIFTS.md), $`W/G=\rho`$, $`V/G=R_v`$ and $`J=\lfloor n^\lambda/L\rfloor`$, these give the required vanishing rates on paper. For example, the two leading costs in the last row are $`O(J^3\rho)`$ and $`O(J^2(\rho+R_v))`$.

[ShortDelete](NTL157/ShortDelete.lean) packages the complement as a condition called `Clear`. For every surviving short pair and every lifted period $`pG`$, it excludes support at $`w+G\ell`$. Only the all-equal case requires $`p\nmid\ell`$. This covers the kernel, the signed half-open tests and the direct site applications above. [ShortBatch](NTL157/ShortBatch.lean) charges a total of $`\sum C/M`$ for any list of triples at a pivot, using its signed window and a uniform phase factor. There is no sum over displacements in this charge.

## 2. A first moment for the shared-form excess

Fix a prime $`p>2`$ and any set $`I\subset[-H,H]^2\cap\mathbb Z^2`$ with $`H\ge1`$ and no zero residue vector. Give its points weights $`0\le w_j\le U`$. Here $`U`$ denotes an individual weight bound. Write $`0\le f\le K`$ on $`\mathbb F_p`$, $`g(0)=0`$, $`g(t)=f(t)`$ for $`t\ne0`$, $`\tau=\mathbb E f`$ and $`\nu=\mathbb E g`$. All field averages here are uniform. Take $`\epsilon\ge0`$ satisfying

```math
1\le p\epsilon^2,\qquad K\le H\epsilon^2. \qquad\text{(3)}
```

For a nonzero residue $`v`$ and **every** form $`Q`$ we claim

```math
\sum_{j\in I:\det(j,v)=0}g(Q(j))\le18H^2\epsilon^2(1+\nu). \qquad\text{(4)}
```

* For $`H < p`$, fixing the appropriate coordinate determines the other modulo $`p`$. There are at most $`2(2H+1)`$ representatives on the parallel class. This gives at most $`6HK`$. See [PartnerSmall](NTL157/PartnerSmall.lean).
* For $`H\ge p`$, a vector residue occurs at most $`(\lfloor 2H/p\rfloor+1)^2\le9(H/p)^2`$ times by [PartnerCount](NTL157/PartnerCount.lean). Write the residue as $`av`$. The sum of $`g(a^2 Q(v))`$ over the scalars is at most $`2p\nu`$. When $`Q(v)=0`$ this uses $`g(0)=0`$. Otherwise each value has at most two preimages. The result is at most $`18H^2\nu/p`$ by [PartnerLarge](NTL157/PartnerLarge.lean).

Now restrict $`Q`$ to the uniform anisotropic draw. The [conditional second moment](NTL157/Anisotropic.lean) bounds twice the square of the mean positive excess by nine times the weighted row bound times $`\nu\sum_j w_j`$. For completeness, before conditioning, values at independent vectors are independent and each nonzero vector has a uniform value. Only the parallel rows contribute to the variance. The anisotropic event has probability at least $`2/9`$, and on it $`g(Q(j))=f(Q(j))`$. Apply Cauchy–Schwarz to the positive part on that event, using $`\nu\le\tau`$. This pays the conditioning factor only in the error estimate. Combining (4) with $`|I|\le9H^2`$ gives [Partner.box_excess](NTL157/PartnerExcess.lean)

```math
\mathbb E_{Q\ {\rm anisotropic}}
\left(\sum_j w_j f(Q(j))-\tau\sum_j w_j\right)_+
\le 27 U H^2\epsilon(1+\tau). \qquad\text{(5)}
```

The coefficient 27 comes from $`27^2=(9/2)\cdot18\cdot9`$. The reset at zero is only an aid to the unconditional variance calculation. The threshold in (5) retains the ordinary field mean.

## 3. Back to one common draw

Let $`G=BM`$ with $`B>0`$ and $`r,s>0`$ with $`B\mid r`$. Define the phase argument $`u=kz+c'+Bm[\theta]_M`$. Put

```math
f(t)=D_{pG}(r,s;u+Gh+G\ell[t]_p),\qquad
K=1+\frac{pG}{2\max(r,s)},\qquad p\nmid\ell .
```

The kernel and its sign convention are given in [SHIFTS.md](SHIFTS.md). The offset $`h`$ may depend on the original intercept, the phase and the other external coordinates, with the current form still uniform. Discrepancy gives $`f\le K`$. Multiplication by $`\ell`$ permutes the residues. Splitting the kernel into the $`p`$ lifts gives $`\tau=D_G(r,s;u)`$ exactly, independent of $`h`$. [PartnerPhase](NTL157/PartnerPhase.lean) proves this identity and the analogous phase average.

Two alternatives give $`\mathbb E_{z,\theta}\tau\le11`$.

1. If $`M\nmid m`$, the phase average at every $`z`$ is exactly one. The residual modulus after splitting is $`B`$, which divides $`r`$.
2. If $`k\ne0`$, $`|k|\le r+s`$ and $`G\le r+s+|k|V`$, use the tick mean below. At three equal labels discard the strictly separated pairs from section 1 before applying this test.

To see the [tick bound](NTL157/PartnerTicks.lean), put $`R=r+s`$ and $`D=\min(G,|k|V)`$. Then $`G\le R+D`$, so $`R\tau\le R+G\le 2R+D`$ by discrepancy. Pay $`2R`$ at all $`2V`$ ticks and $`D`$ only where the kernel is positive. Such ticks satisfy $`|kz+c''-Gt|\le R`$ for some $`t`$, for a fixed offset $`c''`$ at each phase. There are at most $`9(VR/G+R/|k|)`$ by [OverlapTicks](NTL157/OverlapTicks.lean). Multiplying by $`D`$ gives at most $`18VR`$ since $`D\le G`$ and $`D\le |k|V`$. Thus $`\sum_z R\tau\le22VR`$ with no split between wide and narrow windows.

In the [original sample](NTL157/PartnerSite.lean), write $`E\simeq\mathbb Z/M\times F`$ and $`F\simeq A\times\{\text{anisotropic forms mod }p\}`$ for this group. Use (5) first at a fixed intercept, phase and $`A`$ coordinate. [PartnerDraw](NTL157/PartnerDraw.lean) allows the offset $`h`$ to depend on all those data. The threshold then depends on the intercept only through $`z`$, so [ShiftLaw](NTL157/ShiftLaw.lean) gives the stated uniform tick law. Averaging (5) costs at most $`324UH^2\epsilon`$. This estimate precedes restriction to good phases.

Different coefficient groups may use different form factorizations of $`F`$. Suppose there are at most $`Ab`$ groups at denominator $`1\le b\le N`$, with $`U(Hb)^2\le C_0`$. Then the [sum of all the positive excesses](NTL157/PartnerBundle.lean) has expectation at most

```math
D_{\rm form}=324 A C_0\epsilon (\lfloor\log_2 N\rfloor+2). \qquad\text{(6)}
```

This follows by summing $`324 C_0\epsilon/b^2`$ with the indicated multiplicity and using the [harmonic estimate](NTL157/PartnerSum.lean). There is no independence assumption between the summands.

## 4. The remaining grid test

Keep the baseline layout and mass assumptions of [SCALES.md](SCALES.md). At pivot $`x`$ denote the original high mean by $`R_x`$, the available room after the low debit by $`G_x`$, the long comparison by $`C_x`$, its deterministic budget by $`B_x`$ and its shift allowance by $`P_x`$. These are the quantities in section 1 of [SHIFTS.md](SHIFTS.md). Let $`S_x`$ be the short allowance $`\sum C/M`$ from section 1 above. Choose a common margin $`\delta>0`$ and require $`B_x+\delta\le G_x`$.

The new [bundled hypotheses](NTL157/PartnerTarget.lean) require a pointwise comparison on the event that all short tests are clear,

```math
R_x\le C_x+F_x+\sum_j E_{xj}.
```

Here $`F_x`$ is a nonnegative remaining error on the original sample and $`E_{xj}`$ is the positive part in (5) for a group obeying the tests of section 3. There is no requirement to bound $`R_x`$ on an exceptional short phase. A sufficient weighted test is

```math
\sum_x b_x\left(
  \frac{\mathbb E F_x+D_{{\rm form},x}}{\delta}+S_x+P_x
\right)\le \frac{\mathrm{tol}^2}{12} n,\qquad
\mathrm{tol}=1/500000000000 .
```

Indeed, outside both kinds of phase failures, $`R_x>G_x`$ implies $`F_x+\sum_j E_{xj}>\delta`$. Pay the nonnegative errors divided by $`\delta`$ on the entire sample and add the two failure charges. [ShortTarget](NTL157/ShortTarget.lean) gives this step with an arbitrary first moment. [PartnerTarget](NTL157/PartnerTarget.lean) supplies (6) in that step.

### Fixed accuracy for this target

Use $`N=n`$, $`A=2\cdot21^2=882`$, $`C_0=81`$, $`\epsilon=10^{-46}`$ and $`\delta=\gamma\log n/16`$, with $`\gamma=1/(2\cdot10^9)`$. The intended bookkeeping uses at most $`2b`$ possible signed numerators per ordered role pair, one displacement box per coefficient and role pair, $`H=\lfloor n/b\rfloor`$ and $`U=(9/n)^2`$. In particular $`U(Hb)^2\le81`$. This is a choice for the fixed lower bound. It gives no useful practical board threshold.

For $`\log n\ge1`$, $`\lfloor\log_2 n\rfloor+2\le4\log n`$ since $`\log 2\ge1/2`$. Direct arithmetic in [PartnerPrice](NTL157/PartnerPrice.lean) gives $`D_{\rm form}/\delta\le\mathrm{tol}^2/432`$. If each of the two phase allowances is also at most $`\mathrm{tol}^2/432`$, these three costs together take at most $`\mathrm{tol}^2 n/16`$ since the original total mass is at most $`9n`$. [PartnerBudget](NTL157/PartnerBudget.lean) then needs only

```math
\sum_x b_x\frac{\mathbb E F_x}{\delta}\le \frac{\mathrm{tol}^2}{48}n .
```

The second test in (3) follows from existing layout data. Write $`Y=n^{1/128}`$ for the scale called `a.U` in Lean and assume $`Y\ge1`$, $`H>\lfloor Y^{12}\rfloor`$, $`Y^{12}\epsilon^2\ge2049`$. If the first scaled radius is $`r=b B p k_1`$, the layout ensures $`M/k_1\le2048Y^{112}`$. Thus

```math
K\le1+\frac{2048Y^{112}}{2b}
\le\frac{2049H}{Y^{12}}\le H\epsilon^2,
```

using $`Y^{124}\le n\le 2bH`$. See [PartnerScale](NTL157/PartnerScale.lean). The first test in (3) still needs $`p\ge10^{92}`$ for this choice. Each prescribed prime grows with $`n`$ on paper. Fixed accuracy avoids proving a rate of convergence for the **sum** of the conditional errors. These fixed-loss statements alone do not imply the stronger vanishing error quoted in the asymptotic manuscript.

### Status after the subsequent [pair reduction](EXCEPTIONS.md)

* Construct the uniform arithmetic data and the ordered grid for the actual table. Prove the geometric budgets, baseline mass, width growth and the tests for these data.
* The partition by signed coefficients and displacements is proved. [CanonicalShort](NTL157/CanonicalShort.lean) covers the intended short ranges, including the common-prime case.
* [ProxyTarget](NTL157/ProxyTarget.lean) handles the mesh and arithmetic allowances internally. [LIFTS.md](LIFTS.md) supplies the comparison for long shared groups with the all-site CRT polynomial and product draw. [RANGES.md](RANGES.md) proves the long-domain cover and the cost bound for the middle and thin ranges under the new hypotheses.
* The angular certificate remains external. No full replay or full Lean verification of the numerical lower bound is claimed.

## 5. Reproduction

See [README.md](README.md) for Lean commands. Run `python -E -B -S check_short.py` for [independent finite checks](check_short.py). The short test compares the full-period support with the modular event in four examples. One has 68 supported phases, 49,705 marked phases and an upper bound of 481,401. This illustrates the cost of reducing modulo $`M`$. The script also checks 268 resonant examples, 12,503 affine means with maximum $`3/2`$, and 16 boxes with 146 strictly positive excesses across the anisotropic draws. These examples check the formulas on small integers. General finite guarantees come from the Lean results above.
