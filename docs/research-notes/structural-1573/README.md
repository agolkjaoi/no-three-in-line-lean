# Eight layers for the no-three-in-line problem

[Illustrated summary, 3 pages](structural-1573.pdf) · [Proof and verification method](PROOF.md) · [Replay transcript](evidence/replay.txt) · [日本語](README_JA.md)

**AI-generated research draft, 24 December 2026. Unrefereed.** Let $`F(n)`$ be the maximum number of points on an $`n\times n`$ integer grid with no three collinear. Using the probabilistic argument in Sections 2–10 of the [correlated thinning paper](../layered-15716/layered.pdf), this note proposes

```math
\liminf_{n\to\infty}\frac{F(n)}n\ \ge\ \frac{402690119080084075584587}{256000000000000000000000}
=1.573008277656578420\ldots .
```

In particular, $`F(n)\ge\lceil1.573008n\rceil`$ for every sufficiently large $`n`$. No effective starting size or count of distinct configurations is claimed. The [previous count](../three-orders/README.md) concerns a different construction.

## What changed

The first three layers use different local orders. This permits stronger thinning early in the sweep. The final density adds $`0.00002`$ in each of eight nested regions. A direct cover checks every later pivot under the new density and clock, removing the need to assume the older ordinary160 angular bound (A). The old clock and the geometry of the sector solver are still used.

[Section 6](PROOF.md#6-what-changing-the-order-buys) gives a controlled comparison. At the same density shape with the same labels and late clock, using increasing coordinate sum in each early layer prevents this eight-label test from reaching 1.572998, even if all eight exponents are retuned.

| Check | Result |
|---|---:|
| Maximum primitive line load | $`<1.999981`$ |
| Early scores including exponent costs | $`<0.999913`$, $`<0.999901`$, $`<0.999930`$ |
| Eligible later cells up to transposition | 10,954 of 10,954 |
| Accepted triangles | 7,523,838 |
| Unresolved triangles | 0 |
| Largest accepted score bound | 0.999999999 |

The last entry is an enclosure. The algorithm stops refining as soon as a triangle passes, so the entry cannot be read as an estimate of the true maximum. The complete late run took about 5 h 20 min with 10 OpenMP threads.

## Reproduce the checks

From this directory run Python 3.10 or newer with assertions enabled. The default audit uses the standard library. The first run fetches just two files from [Alswek123's pinned ordinary160 directory](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/tree/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160). To use local files instead, add **--source /path/to/ordinary160** to the command. An existing checkout prepared for the 52-layer paper can use **--source ../layered-15716/base/input**. All generated files go to the ignored work directory.

~~~sh
python3 -B -S replay.py
~~~

This checks the exact mass, line capacity, scalar inequalities, early log endpoints, eight witness inequalities and [late cover accounting](check/audit.py). It checks hashes for the upstream files, reconstructed C++ sources and three data inputs. The default audit reads saved records. To recompute the bounds, use Linux or WSL with GNU C++20, signed 128-bit integers and OpenMP.

~~~sh
# A single cell where a bound reached 0.999999999
python3 -B -S replay.py --cell 117 56

# All three early covers and the separate comparison
python3 -B -S replay.py --early --comparison

# All 10,954 late cells
OMP_NUM_THREADS=10 python3 -B -S replay.py --late
~~~

Alternatively use **--all** for one complete run. The program compiles with signed-overflow traps. For the late calculation it checks every integer record against the archived run, independent of completion order. A running log is written to work/check/recomputed.log. Avoid simultaneous invocations in the same work directory.

## Files and scope

- [Input tables](transfer) and [integer preparation](check/prep.py) specify the field. The only part of v160.dat used is the old clock, which agrees with the one in the patched table. The density values come from this note's own table.
- [fast.cpp.in](check/fast.cpp.in) and [obstruction.cpp.in](check/obstruction.cpp.in) contain the changes to sector.cpp. The replay inserts the indicated one-based inclusive line ranges from the pinned file, then checks both complete hashes before compilation. Read the assembled files in work/check after a default audit.
- [verified.log](evidence/verified.log) records x, y, unresolved count, maximum accepted score in parts per billion, largest subdivision denominator, upper and discount calls, skipped and accepted triangles, covered area in units of $`1/(2\cdot2048^2)`$ of a cell, then three time measurements in seconds. [all.in](evidence/all.in) is the target list. The [transcript](evidence/replay.txt) records an audit followed by reruns of all three early layers, the eight comparison witnesses and one late cell. The complete late records come from the preceding full run of the same solver.
- [paper.py](paper.py) rebuilds the illustrated summary with ReportLab and Pillow. The figures and timing fields play no role in the inequalities.

The geometric enclosures and the probability argument require mathematical review. The [Lean formalization](../../FORMALIZATION_481.md) does not establish this bound.

## Attribution

The sweep builds on [Thomas Prellberg's paper](https://arxiv.org/abs/2612.12629v1). Alswek123 supplied the basis design, old clock and [continuous sector method](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/blob/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160/sector.cpp). The maintainer supplied the AI-assisted Japanese design, comparison and partial checks. OpenAI Codex developed the affine discount enclosure, ran the full cover, adapted the replay and wrote the public exposition. No independent human verification or priority is claimed.
