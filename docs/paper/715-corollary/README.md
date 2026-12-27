# A rescaling of the 715-phase schedule gives a coefficient of 1.51206

**Corollary.** Under Theorem 1.1 of the November manuscript, every sufficiently large integer grid of side `n` contains at least `ceil(1.51206 n)` points with no three collinear. This unrefereed, AI-assisted corollary uses the angular certificate from the 715-phase supplement. [Analytic reduction, Theorem 1.1](../481-phase/sections/01_overview.tex) · [715-phase construction and replay](../715-phase/README.md)

## Proof

Keep the spatial masks, their order, the omitted orbit and the birth rate within each phase of the adopted schedule. Multiply every phase duration by $`s=100003/100000`$. At the corresponding deadline of each retained cell, all four cumulative fields are multiplied by $`s`$. Consequently the schedule mass and the upper bounds for terminal line capacities scale by $`s`$, and the upper bound for angular risk scales by $`s^2`$ because its integrand is quadratic in the chord lengths. The same monotone comparison with the published reference schedule continues to bound the fields after omission of the four typed cells. The sieve and the designated directions are those of the supplement. [Archived exact input and bounds](../715-phase/result.json)

The mass of the rescaled schedule is exactly $`30967031198126114543182599/20480000000000000000000000`$, which exceeds $`75603/50000=1.51206`$. The table rounds the upper bounds **upwards** for display. The checker compares exact fractions.

| Quantity | Strict upper bound | Required ceiling |
| --- | ---: | ---: |
| Designated line capacity | 1.994243 | 1.995 |
| Ordinary line capacity through height seven | 0.799306 | 0.8 |
| Tail capacity from height eight | 0.732342 | 0.8 |
| Angular risk at every retained deadline | 0.999999519 | 0.9999996 |

Take $`K=399/200`$, $`\lambda=4/5`$, $`\rho=1/8`$, $`r_*=0.9999996`$, $`d=0.9999998`$, $`\gamma=0.9999999`$ and $`\xi=\zeta=10^{-8}`$. These choices give the two strict capacity margins, $`r_* < d<\gamma<1`$ and $`1-d-2\xi-\zeta>0`$. All parameters and the rescaled schedule are fixed as $`n`$ increases. Theorem 1.1 therefore gives expected size $`(A-o(1))n`$ for the new mass $`A`$. The positive gap $`A-1.51206`$ gives the stated integral lower bound for all sufficiently large $`n`$. This argument uses the asymptotic conclusion of Theorem 1.1. [Manuscript PDF](../715-phase/analytic_reduction_481_en.pdf)

## Reproduce the arithmetic

From the repository root, with Python 3.10 or later and assertions enabled, run

```sh
python docs/paper/715-corollary/verify.py
```

The checker reads the original field, rank and angular ledger, checks them against the published hashes, reconstructs the retained mask from all 60,968 representative rows and recomputes the line capacities. It prints the exact mass and risk for the 242,172 retained typed cells. It reuses the archived angular bounds. The original geometric replay and its recorded byte comparisons are available separately. [Arithmetic checker](verify.py) · [Original geometric replay](../715-phase/replay_receipt.json)
