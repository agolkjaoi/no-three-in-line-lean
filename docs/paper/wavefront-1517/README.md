# A square-root wavefront with coefficient 1.517

Assuming Theorem 1.1 of the unrefereed 481-phase manuscript, every sufficiently large $n\times n$ integer grid contains at least $\lceil 1.517n\rceil$ points with no three collinear. The geometric computation covers the entire square. [Analytic reduction](../481-phase/sections/01_overview.tex) · [Integer input and cover record](certificate.json)

All four parity types use the same rational $40\times40$ density $H$ and the order $T(x,y)=\sqrt{x}+\sqrt{y}$. The integral of $H$ is exactly $12136071/8000000=1.517008875$. Use the finite schedule of the earlier wavefront proof with $M=10^{36}$ subdivisions per side. The density cells align with this subdivision, and assigning them by the clock at their lower-left corners preserves the mass. The original square-root order and C enclosure are due to radon_spectrist. The preceding construction used conic_weaver's rescaling and a two-band modification. [Transfer proof and attribution](../wavefront/README.md) · [rStation paper 133 v3](https://rstation.ai/problems/no_three_in_line/papers/133/v3)

| Quantity | Verified value or upper bound |
| --- | --- |
| Maximum density $B$ | $13683/2500$ |
| Maximum capacity at direction heights 1 through 6 | $797707/400000$ |
| Capacity for any direction of height $h\ge7$ | $B/h$ |
| Continuum angular enclosure with upstream multiplier $L=30396357/10^8$ | $999919986/10^9$ |
| Finite angular risk with the manuscript's sieve constant $D=30397/50000$ | $<0.99994173$ |

The complete local run visited 1,347,083 boxes and accepted 1,010,121 leaves to maximum depth 12, using transpose symmetry. With $U=999919986/10^9$, the finite risk bound is $(D/2)U/L+64(D/2)B^2 M^{-1/4}$. Its exact value is $98940708100162165113819827/98946474609375000000000000$.

Designate all primitive directions of height at most 12. The hypotheses of Theorem 1.1 hold with $K=1.995$, $\lambda=0.8$, $\rho=0.05$, $r_*=0.99995$, $d=0.99997$, $\gamma=0.99999$, and $\xi=\zeta=0.000001$. In particular $1-d-2\xi-\zeta=0.000027$. The reduction supplies expected size $(1.517008875-o(1))n$, yielding the asserted integer bound. The analytic reduction and this application remain unrefereed.

## Reproduction

From the repository root, the following standard-library command verifies the density hash, mass, primitive-direction capacities, sieve constant and finite transfer using the recorded angular result.

```sh
python3 docs/paper/wavefront-1517/verify.py --bounds-only
```

To recompute the full angular cover on Linux or WSL, download the pinned upstream supplement. The verifier checks its SHA-256, keeps the fixed-point denominator of the original checker, compiles with OpenMP and undefined-behaviour checks, and tests a uniform field with corner risk above one before running the published density. [Original supplement](https://rstation.ai/api/v1/papers/no_three_in_line_133/versions/3/supplement)

```sh
curl --fail --location 'https://rstation.ai/api/v1/papers/no_three_in_line_133/versions/3/supplement' --output rstation-133-v3.zip
python3 docs/paper/wavefront-1517/verify.py --archive rstation-133-v3.zip
```
