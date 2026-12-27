# A shorter four-point count for the corrected table

This optional route replaces the projected determinant count in [PROOF.md](PROOF.md), D3. All other parts, including the geometric input, stay the same. It uses a numerical property of this design beyond (W). The general argument in the main paper does not require that property.

## Choice of exponents

For the corrected widths the four nonsingleton values of $`10^{12}(a_c-\min_{C_x=c} w_x)`$ are
```math
51323337004,\quad57678265995,\quad54750144313,\quad28941455622.
```
All other gaps are zero. Thus $`a_c-w_x\le 1/16`$ throughout. Put
```math
\tau=1/128,\qquad
\kappa=12\tau,\qquad r_0=\theta=s=\chi=\tau.
```
Use these **instead of** the exponent choices in Part A. Keep $`\epsilon=\min(\tau,\gamma)/8`$. We use $`1-e_*\ge16\tau`$ and $`a_c-w_x\le8\tau`$. In particular all height cutoffs exceed $`n^\kappa`$, $`mP_x/n=O(n^{-\tau})`$, and $`Cn^{-\alpha_x}=o(n^{-s})`$. The low-line error probability is $`O(n^{-2\tau}L)`$ and the crowded-class probability (R) is $`O(n^{-13\tau}L)`$. Only the count for four distinct residues needs another argument.

## Fix one coordinate

Use D3 up through the probability $`O(1/(p^2 BY))`$ for fixed $`(r,l)`$, where $`B=\|r\|_\infty`$ is an **exact integer height**, $`l=r\times s'`$ has three nonzero components modulo $`p`$, and $`K=4B/Y`$ bounds its height. The following weaker substitute for (4) suffices for the expected number of triples,
```math
O\left(\frac{N^3}{P^3}(p/Y+L)\right). \qquad\text{(4')}
```

Permute coordinates in the relations so $`r_3=\pm B`$, $`l=(a,b,c)`$ and $`1\le |a|\le|b|=h`$. There are only a bounded number of choices of permutation and sign. With $`d'=\gcd(|a|,|b|)`$ use
```math
ar_1+br_2=-cr_3,\qquad
ar_1^2+br_2^2+cr_3^2\equiv0\pmod p.
```
The first relation fixes at most one residue of $`r_1`$ modulo $`h/d'`$ and determines $`r_2`$ for each $`r_1`$. Multiply the second by $`b`$ and substitute to obtain
```math
a(a+b)r_1^2+2ac r_3 r_1+c(c+b)r_3^2\equiv0\pmod p.
```
The linear coefficient is a unit, so there are at most two roots modulo $`p`$. Since $`p\nmid b`$, there are at most $`O(1+Bd'/(ph))`$ candidates in $`[-B,B]`$. It is safe to ignore primitivity at this counting step.

If $`K<1`$ there is no normal. Otherwise sum $`d'/h`$ over $`1\le|a|\le |b|\le K`$. For $`j=|b|/d'`$ there are $`O(j)`$ choices of $`a/d'`$, two signs of $`b`$, at most $`K/j`$ choices of $`d'`$, and weight $`1/j`$. The sum is $`O(KL)`$ since $`K\le4n`$. Including $`c`$ gives at most $`O(K^3+BK^2L/p)`$ pairs. Hence for each $`B,g`$ the expected count is at most a constant times
```math
\frac{K^3+BK^2L/p}{p^2 BY}
\ll \frac{B^2}{P^3}(p/Y+L).
```
Sum $`B^2`$ for $`1\le B\le N/g`$, then sum $`g^{-3}`$ to obtain (4').

On high lines divide by $`6m^3`$ and sum $`O(h)`$ directions at each height $`h>n^\kappa`$, taking $`N\le n/h`$. The resulting failure bound is
```math
O\big(n^{3\tau-\kappa}(p/Y+L)\big)
=O(n^{-\tau}+n^{-9\tau}L)
```
because $`p/Y=pR_v=O(n^{8\tau})`$. This completes the $`O(n^{-r_0})`$ estimate required by Part A. In particular the first term with exponent $`-\tau`$ carries **no logarithm**. The logarithm from the gcd sum only affects the second term. The choice also preserves $`K/H_0\ll n^{-\kappa}+n^{e_*-1}`$ in D4, the cap on $`Y_D`$ in D6 and the positive $`\chi`$ required in E.

The width differences and exponent inequalities are tested in [test_excess.py](test_excess.py). The supplied [check_ntl_lean.py](check_ntl_lean.py) also tests the fixed-coordinate congruence and a separate, more conservative choice of exponents. The above proof uses the actual width vector and the single denominator 128.
