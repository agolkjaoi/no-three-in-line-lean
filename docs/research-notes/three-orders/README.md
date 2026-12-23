# Three local orders for the no-three-in-line problem

[English paper, 15 pages](three-orders.pdf) · [LaTeX](three-orders.tex) · [日本語](README_JA.md) · [Early and integral replay](evidence/angles-integral.txt) · [Later replay](evidence/late.txt) · [Line audit](evidence/capacity.txt)

**AI-generated, unrefereed research draft, 23 December 2026.** Write $F(n)$ for the greatest number of points in the $n\times n$ integer grid with no three collinear. Subject to the angular input and the probability arguments below, the draft gives

$$
\liminf_{n\to\infty}\frac{F(n)}n \ge
\frac{78918708737397328780067521481}{50195268350000000000000000000}
=1.572234023874828\ldots .
$$

The two designs give these proposed counts of **unordered** legal subsets for every sufficiently large integer $n$. There is no effective starting size.

| Design | Exact size of each set | Lower bound on the number of sets |
|---|---:|---:|
| Larger mass | $\lceil1.572234n\rceil$ | $n^{0.05101n}$ |
| Comparison | $\lceil1.572219n\rceil$ | $n^{0.05274n}$ |

## What changed

Both designs use the single correlated thinning of the [52-layer paper](../layered-15716/layered.pdf). They change the density correction and the order inside each of the first three layers. The second layer delays points near the ends of a diagonal. The third visits them earlier. Later pivots see the entire completed layers, so these local changes allow stronger thinning while preserving the later chord geometry. The larger design uses the savings to increase density in 9,880 cells.

[Section 6](three-orders.tex) compares with increasing coordinate sum. At a limiting second-layer pivot the old order has risk above 0.6878 for the larger design, exceeding its 0.68 threshold. The new order passes over the entire layer. The [double-filter paper](../double-filter/README.md) used a different modification of the same starting construction. Its extra test is not used here.

## Reproduce the checks

From this directory, use Python 3.10 or later with assertions enabled. For the full replay use Linux or WSL, GNU C++17 with signed 128-bit integers and OpenMP. The Python checks use the standard library.

~~~sh
python3 -B -S ../layered-15716/prepare.py
python3 -B -S replay.py
python3 -B -S capacity.py
OMP_NUM_THREADS=6 python3 -B -S replay.py --all
~~~

1. [Preparation](../layered-15716/prepare.py) downloads the pinned [ordinary160 input](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/tree/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160) on first use. For a local copy add `--source /path/to/ordinary160` to the first command. It checks the hashes, 32 sector summaries and the recorded [38-cell patch](../layered-15716/base/r2040000_500.patch). The replay verifies the hash of the resulting table before use.
2. [The default replay](replay.py) uses saved integer bounds. It checks the tabulated box partitions, masses, capacity, slack and counting exponents. This is a quick arithmetic check. [A second line calculation](capacity.py) independently integrates the final field column by column.
3. The full replay recompiles the C++ programs with signed overflow checks, regenerates all new enclosures and compares them with the saved outputs. For separate runs use `--angles --integral` and `--late` as in the two transcripts above. The first covers the early orders, old-order witnesses, overlap, increment and cubic integral. The second recomputes all 17 bands, the label table and the terminal subdivision. Some solvers use fixed thread counts. Parallel row order and the location of a tied maximum may vary.

| Quantity | Result |
|---|---:|
| Smallest band margin before label assignment, in millionths | 953 |
| Terminal boxes at depth 12 | 752 |
| Unresolved after depth 12 | 0 |
| Late cells checked up to transposition | 7,504 |
| Minimum local saving after the increment | $>7.69\times10^{-8}$ |
| Maximum primitive line load | $<1.999999502$ |
| Lower estimate for the larger design's count exponent, before asymptotic errors | $>0.05101535$ |

## Scope and attribution

The numerical certificate uses (A) from Section 11 of the [52-layer paper](../layered-15716/README.md) and its transfer to the patched table. The [earlier patch replay](../layered-15716/evidence/patch.txt) covers the 89,134 affected triangle tests. The new replay uses the existing records for those tests and the original 14,536,936 upstream evaluations. [Upstream reproduction instructions](../layered-15716/README.md#reproduce-the-checks)

Sections 2–10 of the 52-layer paper supply the probabilistic reduction. Sections 11–14 of this draft derive the counts. These arguments and the continuum interpretation of the finite checks have not been formalized. The existing Lean theorem does not cover these designs.

The maintainer supplied the GPT-generated Japanese draft and programs. OpenAI Codex prepared the English paper, adapted the replay to the shared data, checked the calculations and added the second line test. The basis table and clock are due to Alswek123. The sweep builds on [Thomas Prellberg's paper](https://arxiv.org/abs/2612.12629v1). No independent human review or priority is claimed.

To rebuild the PDF run `pdflatex -no-shell-escape three-orders.tex` twice. The figure is included. Regenerate it with [figure.py](figure.py) after preparation using NumPy and Matplotlib.
