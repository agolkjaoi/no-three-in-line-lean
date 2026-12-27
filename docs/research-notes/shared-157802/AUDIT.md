# Audit and cross-checks of the 1.57802 draft

[Overview](README.md) · [Filtering proof](FILTER_LEMMA.md) · [Code and reproduction](independent/README.md) · [Japanese source](AUDIT_JA.md)

**25 December 2026.** This audit concerns the [corrected version at a815f70](https://github.com/agolkjaoi/no-three-in-line-lean/tree/a815f70c4ceaf2ed561749606714ecdf5acbcf37/docs/research-notes/shared-157802). Using Claude's audit, Codex compared the manuscript with the code, ran further checks and edited the report. The audit reported no counterexample that would warrant withdrawing the claim. Claude also helped develop the near-axis estimate and read the published verifier before writing the second implementation. Independent human review and Lean verification of this construction remain open.

**Update on 27 December.** The [conditional Lean theorem](lean/NTL157/NodeTarget.lean) derives the rounded bound 1.57802 from geometric certificates for the corrected table without assuming the probability lemma reviewed here. [Constructing those certificates](lean/CELLS.md#6-reproduction-and-scope) remains open in Lean.

## 1. Which arguments apply

The [filtering proof](FILTER_LEMMA.md) goes from the geometric hypotheses to the array of site masses used by the compensated sweep. The sweep itself uses the [Sweep lemma in layered.tex](source/theory/layered.tex#L253-L340). The [derivation](PROOF.md#2-input-and-order) specifies the density and both clocks.

The principal issue when reading the earlier proofs is the choice of $`\kappa`$. The earlier argument used $`a<\kappa<1-2a`$, where $`a`$ is the largest modulus exponent. Here $`a=0.436260144642`$ and $`1-2a=0.127479710716`$, so no such $`\kappa`$ exists.

| Earlier argument | How the present proof uses or replaces it |
|---|---|
| [Discretisation on the grid](source/theory/layered.tex#L65-L87) | Use the sum over primitive directions and the factor $`3/\pi^2`$. Apply the height cutoff separately for each pair of predecessor roles. |
| [Earlier criterion and choice of primes](source/theory/layered.tex#L88-L133) | Use the [new exponents and probability space, Sections 1–2](source/theory/shared.md#1-statement). Choose both the primes and the anisotropic forms at random. |
| [Variance in low directions](source/theory/layered.tex#L136-L148) | Use $`e_*`$ and take $`\kappa<1-e_*`$. |
| [Earlier bound for high directions](source/theory/layered.tex#L150-L156) and [earlier conditions for shared moduli](source/theory/cluster.md#2-construction-and-averages-over-high-directions) | The argument can no longer assume $`n^a/h`$ tends to zero. Use the [four-point estimate and removal of heavy lines, Sections 3–4](source/theory/shared.md#3-four-points-on-a-line). Truncate the risk computed before pruning, then estimate its variance. |
| [Primitive residue bound and conditional multiplier](source/theory/layered.tex#L158-L193) | Set $`T=n^{\max(w_x,w_y)}`$ and use the bound for $`g\le n^\xi`$ and $`b\le Tn^\xi`$. For $`b>Tn^\xi`$ use the [second moment over quadratic forms](source/theory/shared.md#5-switching-at-the-reciprocal-width). |
| [Triples with more than one modulus](source/theory/layered.tex#L199-L246) | Widths can differ even for a shared modulus. Use the [count for small coefficients with unequal widths and the two Parseval estimates](source/theory/cluster.md#3-triples-with-more-than-one-modulus). |
| [Triples with one modulus](source/theory/cluster.md#4-triples-with-one-modulus) | Use [the average over the pivot residual, (M9)](source/theory/layers.md#5-large-coefficients-and-averaging-over-the-pivot-interval). The proof omits the earlier global restriction on exponents and the older residue estimate (M6). |
| [Earlier pruning and sweep](source/theory/layered.tex#L248-L340) | Drop the pruning step that used $`\kappa-a`$ to choose $`\theta`$. Apply the sweep with $`\alpha_v=1-a_{C_v}-w_v`$ and $`\chi<\min(\theta,s,(1-e_*)/4)`$. |
| [Numerical work for the earlier 52-layer table](source/theory/layered.tex#L342) | The verifier checked the full domain directly for the corrected input. The earlier table plays no part in this calculation. |

## 2. Points clarified by the audit

- **Choice of primes.** The four-point estimate needs an upper bound on the probability that a random prime divides a given nonzero integer. Existence of a suitable prime alone is insufficient. Distinguish pairwise independence conditional on the primes from the fact that averaging over the primes preserves the mean reweighted mass at each site.
- **When to discard vanishing terms.** If the three sites use the same modulus, first discard the terms that cannot occur for a nonzero residue. Averaging the multiplier over all residues too early introduces a contribution from the impossible zero residue.
- **Phase shifts.** The common denominator of $`r_c=c^2/2001`$ rules out resonance and bounds the number of shifts in the count for small coefficients. Before applying the phase formula, relabel the identifiers that the code uses to test equality of moduli as $`1,\ldots,9`$.
- **Order of limits.** To deduce convergence in probability from the boundary cost $`O(1+(\xi+\zeta)\log n)`$, first take the upper limit as $`n\to\infty`$ with the auxiliary partition fixed. Then send $`\xi,\zeta\downarrow0`$.

## 3. Cross-checks with the published code

See the [standard-library parameter checks](independent/logs/parameters.txt) and the [quick run](independent/logs/quick.txt). Different tests cover different parts of the argument.

| Test | Result | Scope |
|---|---|---|
| Quadratic form for each pivot role | Exactly one positive eigenvalue for each of the 21 roles | Symmetric elimination over the rationals, both with and without the coefficient cushion |
| Filtering multipliers | 159 averaging identities and 89 cases of vanishing passed | Finite cases using rational arithmetic |
| Subdivision trees | 23,949 roots, 15,074,340 terminal triangles and no unresolved symbols | Structural check using a separate parser |
| Chords and their bounds | 512 triangles, 838,560 sampled directions, 21 roles per sample | Smallest difference between envelope and chord about $`-1.8\times10^{-16}`$, within the double-precision tolerance of $`10^{-9}`$ |
| Angular bounds | Below one for 400 random terminals and all 795 terminals using methods `H`, `f` or `u` | Recomputed with the published verifier and compared with samples from the second implementation |

The original audit reported a number of terminal evaluations equivalent to about 1.1% of the full set, counting repeated evaluations. The table reports only the checks reproduced here. The [full replay at publication](source/review/replay.log) used the original verifier. The second implementation samples slopes by the midpoint rule in double precision. Its samples cannot certify a bound over the whole domain.

### Why the values 0.99984 and 0.999999999975596 differ

The original audit set the coefficient cushion to zero. Its scan of 330,557 points reported a maximum displayed value of 0.999824. At a separately selected high-risk point $`(152.9999999,10.15)`$, the cross-check used 65,536 midpoint samples per chart. It gave 0.999838060674 without the cushion and 0.999838070866 with the published cushion of $`10^{-8}`$. The actual maximum risk cannot be inferred from these values.

The value 0.999999999975596 is the **largest accepted upper bound** across all terminal triangles. Subdivision stops once the upper bound falls below one, so even a region with a lower actual risk may have a recorded bound close to one.

## 4. Interpreting the discount experiments

The original audit used a denominator of 4 in a small model. Applying that denominator to the nine moduli in the published draft would introduce resonances. The [parameter checker](independent/parameters.py) enumerated the 268 ordered cases with pairwise distinct labels satisfying

```math
m=(b-i)C_v-bC_x+iC_y=0,\qquad 0<|i|\le b,\qquad (i,b)=1.
```

The constant term $`r`$ is integral in 126 cases for denominator 4 and in no cases for the published denominator 2001. For the latter the minimum distance to an integer is $`2/2001`$.

For example, let $`(C_v,C_x,C_y)=(1,2,4)`$, $`(i,b)=(1,3)`$, $`w_v=1.2d`$ and $`R_x=R_y=R=n^{-d}`$. Then $`r=6/2001`$. For both predecessors to pass we need

```math
\|r+2s_v\|_{\mathbb R/\mathbb Z}\le4R,\qquad |s_v|\le R^{1.2}.
```

At $`R=10^{-3}`$ every admissible residual satisfies the first inequality. At $`R\le10^{-4}`$ none does. This single case can substantially affect slope estimates over finite ranges. The audit therefore does not use those estimates as evidence for the asymptotic discount.

For comparison, a prime denominator greater than the number $`q`$ of moduli would also prevent integral resonance. When $`m=0`$ the numerator $`b(C_x-C_v)(C_y-C_x)`$ is a product of nonzero factors, each of absolute value at most $`q`$. The checker confirmed this property for denominator 11. The published draft keeps denominator 2001. This observation yields no claimed improvement to the coefficient and no effective grid size at which the bound starts to hold.
