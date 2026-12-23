# A double filter for the no-three-in-line problem

[English paper, 14 pages](double-filter.pdf) · [LaTeX](double-filter.tex) · [日本語](README_JA.md) · [Replay record](evidence/replay.txt) · [52-layer base paper](../layered-15716/layered.pdf)

**Unrefereed, AI-generated research draft · 23 December 2026.** For every sufficiently large integer $n$, the draft proposes at least $n^{0.03312n}$ distinct subsets of the ordinary $n\times n$ grid with exactly $\lceil1.57163016n\rceil$ points and no three collinear. Point order is ignored. The proposed lower bound on $\liminf F(n)/n$ is the exact mass on page 1, where $F(n)$ denotes the maximum size of a legal set.

This is a computer-assisted argument conditional on the [ordinary160 angular input (A)](../layered-15716/README.md) and the mathematical arguments in the two papers. Neither result has been formalized in Lean. The argument gives no explicit starting grid size.

## What changes

| Construction | Mass (approx.) | Change |
|---|---:|---|
| [52 labels](../layered-15716/README.md) | 1.571607847172 | First filter and a compensated sweep |
| 112 labels | 1.571616646736 | Filter 4,592 more cells and increase the density in 7,794 later cells |
| 112 labels with two tests on the prefix | 1.571630161176 | Keep the first test shared, double the later increment and scale the density by 1.000003 |

The extra test selects fewer, heavier candidates in the part $A$ of the first layer with $x+y<66$ in cell units. For pivots outside that layer the saving on pairs from $A$ rises from 0.11525 to 0.1312666… . A pair with only one site in $A$ retains the original saving. These are coefficients in a risk estimate conditional on the pivot surviving.

For the probability argument, read Sections 3–9 together with Sections 2–10 of the [base paper](../layered-15716/layered.pdf). Section 3 centers each quadratic form at the pivot before conditioning. Sections 5 and 8 use the specific exponent inequalities $5a+4\theta<2$ and $2d+a+2\xi<1$. Sections 12–13 bound the entropy of the output using only the early part of the sweep.

## Reproduce the checks

Run from this directory on Linux or WSL with Python 3.10+ and GNU C++17 with OpenMP and signed 128-bit integers. Use Python without optimization. The first command retrieves the pinned ordinary160 files, verifies their hashes and prepares the same patched input used by the base paper. For offline preparation, append `--source /path/to/ordinary160` with the original `records/` directory present.

```sh
python3 -B -S ../layered-15716/prepare.py
python3 -B -S count.py
OMP_NUM_THREADS=6 python3 -B -S replay.py --full
```

- [count.py](count.py) checks coverage and the counting exponent using saved bounds. It runs [the 112-label comparisons](late/check.py) and [the double-filter comparisons](check_double.py) with integer or rational arithmetic.
- [replay.py](replay.py) builds the enclosure programs in a temporary directory with signed-overflow checks. The default invocation regenerates all extension tables. `--full` also replays the 52-label early and late angle tests. Both run [audit.py](audit.py), which recomputes the line loads and entropy sum by a second method using the same angular enclosures.
- The [38-cell patch replay](../layered-15716/evidence/patch.txt) is separate. Run `python3 -B -S ../layered-15716/base/verify.py --replay --threads 8` after preparation to repeat its 89,134 triangle evaluations. The [base guide](../layered-15716/README.md#reproduce-the-checks) links the upstream exhaustive instructions. We checked the 14,536,936 original triangle evaluations at transcript level only. These programs do not check the probability arguments.

## Reading the certificate

| Input or check | Interpretation |
|---|---|
| [mask.cpp](late/mask.cpp) | Assign the extra labels in [mask.dat](late/mask.dat) and compute earlier weights in [weight.dat](late/weight.dat). |
| [difference.cpp](late/difference.cpp) | Each of the 4,861 [rows](late/bounds.txt) gives zero-based cell indices, maximum clock in millionths, then a lower bound on $C_*$ and upper bounds on $\lVert Y_S\rVert^2$ and $\lVert J(D_+)\rVert^2$ in billionths. The minimum margin in (5) exceeds $1.8\times10^{-7}$. |
| [initial.cpp](initial.cpp) | Check the angular upper bound 0.2755 over the full prefix. No unresolved box remains at subdivision 32. |
| [prefix.cpp](prefix.cpp) | Each of the 58,780 [rows](prefix.dat) gives the lower-left corner in eighths of a cell and an angular upper bound in millionths. The entropy bound after trimming, before the asymptotic error, exceeds 0.03312167. |

The largest line load is below 1.99999975238088. The paper explains how the continuous enclosures and rounding enter the proof.

## Provenance

The maintainer supplied GPT-generated drafts and code for the two extensions. OpenAI Codex checked the calculations, adapted the code to the existing inputs, developed the specialized proof and wrote this English version. The [base manuscript](../layered-15716/README.md#attribution-and-scope) credits Alswek123 for the table and angular solver and Thomas Prellberg for the compensated sweep and local patch idea. No independent human review or priority is claimed.

To rebuild the paper, run `pdflatex -no-shell-escape double-filter.tex` twice. The figure is included. After preparing the data, `python3 figure.py` can regenerate it with ReportLab. The figure is illustrative and has no role in the verifier.
