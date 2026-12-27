# Shared moduli and two clocks for the no-three-in-line problem

[English paper (PDF)](shared-157802.pdf) · [Derivation and verification](PROOF.md) · [Full replay log](source/review/replay.log) · [Download the certificate and verifier](https://raw.githubusercontent.com/agolkjaoi/no-three-in-line-lean/main/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip) · [日本語](README_JA.md)

**AI-generated research draft · 25 December 2026 · Unrefereed.** Let $F(n)$ be the maximum number of points on an $n\times n$ integer grid with no three collinear. Conditional on the [shared-modulus probability lemma](FILTER_LEMMA.md) and the arguments it uses, the corrected table gives

$$
\liminf_{n\to\infty} F(n)/n \ge
\frac{4039731200025609}{2560000000000000}
=1.578020000010003515625.
$$

The strict excess over 1.57802 gives **at least $\lceil 1.57802n\rceil$ points for every sufficiently large $n$** under those assumptions. The finite geometric tests have been replayed in full. The probability argument, the enclosure proofs and their implementations still need independent review. We give no effective starting size or count of configurations.

**Lean update · 27 December 2026.** The [standalone project](lean/README.md) gives a separate proof of the transfer using a finite sweep. Its [final implication](lean/NTL157/NodeTarget.lean) gives the rounded 1.57802 conclusion assuming geometric cell certificates. This leaves the [actual cell witnesses and comparisons](lean/CELLS.md#6-reproduction-and-scope) open in Lean. The external replay below is unchanged. The formal target does not assert the longer decimal above.

## Reading guide

Start with the [English paper](shared-157802.pdf) for the argument in sequence. The following notes give direct links to each step and its supporting files.

| Question | Where to look |
|---|---|
| How do the table and the two clocks determine the bound? | [Construction, angular cost and replay](PROOF.md) |
| Why can several roles share one modulus? | [Filtering proof](FILTER_LEMMA.md) and [the earlier note with a worked example](source/theory/shared.md) |
| How does the sweep select a legal set? | [Sweep lemma and proof](source/theory/layered.tex#L253-L337), reproduced in Part III of the English paper |
| Why do the finite bounds cover a continuum of points and directions? | [Chord enclosures and rounding](ENCLOSURES.md) and [directions near the axes](AXIS_PROOF.md) |
| What was checked, and what remains open? | [Audit and dependencies](AUDIT.md), [counterexample to the original clock](ORIGINAL_WITNESS.md) and [second evaluator](independent/README.md) |

The [grouped layers](source/theory/cluster.md) and [separate layers](source/theory/layers.md) notes give the earlier arguments in English. Some of their exponent restrictions fail for this input. Use the [audit table](AUDIT.md#1-which-arguments-apply) to identify the replacements. The second evaluator checks samples in floating point. The full replay uses the original enclosure code.

## What changed

The design uses nine moduli across 21 roles. In the early part of the sweep, distance from the diagonal determines the role, while a separate clock determines when the point is processed. This lets nearby points exchange priority without changing their filter widths. The [earlier eight-layer note](../structural-1573/README.md) used a different construction.

The first table failed. A small square near $(137.999999,2.865)$ in cell coordinates has risk greater than 1.00016344, even without the numerical cushion. The [counterexample](ORIGINAL_WITNESS.md) includes a lower bound on a whole square. The fix advanced just two transpose-related values of the late clock by 0.00005. Density, mass, widths and the early clock stayed fixed.

| Check on the corrected input | Result |
|---|---:|
| Maximum primitive line load | 1.99961453108835 |
| Root triangles up to transposition | 23,949 |
| Terminal triangles recomputed | 15,074,340 |
| Unresolved or failed terminals | 0 |
| Largest accepted upper bound, rounded | 0.999999999975596 |

The verifier compares rational numbers. Refinement stops once an upper bound passes, so the last row measures the tightest recorded certificate margin. It does not estimate the actual maximum risk.

## Reproduce the checks

The [standalone ZIP](ntl_157802_full_replay_20261225.zip) includes both tables, all 120 subdivision files, individual replay logs, the checker and the original mathematical notes, several in Japanese. The English edition accompanies the unchanged ZIP. The repository also exposes [the exact checker sources](source/fullcheck/), [theory](source/theory/) and [the replay transcript](source/review/replay.log) for inspection. The wrapper checks that each mirrored source agrees byte for byte with the archive. English companion files are outside that manifest. No network access is needed after download.

From this directory, use Python 3.10 or newer. The default check uses only the standard library and validates the archive, tree structure, coverage and saved reports.

~~~sh
python3 -B -S replay.py records
~~~

For numerical checks, use Linux or WSL, NumPy, and GNU C++17 with OpenMP and signed 128-bit integers. Keep assertions enabled. The short run also checks the table, compares integer calculations, and recomputes the reported maximum leaf of each of the 120 files.

~~~sh
python3 -B replay.py quick
~~~

The full run recomputes every terminal bound with signed integer overflow checks. It keeps its own logs under the ignored work directory. This took about 7 h 19 min here with ten worker processes.

~~~sh
WORKERS=10 python3 -B replay.py full
~~~

Expect exit code zero and **AUDITED ALL SHARDS FOR RANGE 0 23949**. With the ZIP alone, extract it into an empty directory, verify the manifest with `sha256sum -c SHA256SUMS` and use `sh replay.sh quick` or `WORKERS=10 sh replay.sh full`. The files under original/ describe the failed input. The corrected input is extended/candidate.npz.

| Artifact | SHA-256 |
|---|---|
| Replay ZIP | `607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe` |
| Corrected NPZ | `eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049` |

## Rebuild the English paper

Run `python3 -B paper.py` here with NumPy, Pillow, ReportLab and pdfLaTeX (TeX Live with NewTX). The script uses the corrected table in the ZIP to draw the density and order, typesets the English Markdown and includes the sweep proof from `source/theory/layered.tex`. It writes `shared-157802.pdf`. Building the paper does not run the verifier.

## Attribution

This work builds on [Thomas Prellberg's compensated sweep](https://arxiv.org/abs/2612.12629v1) and the [correlated thinning draft](../layered-15716/layered.pdf). The [earlier design](../structural-1573/README.md#attribution) credits Alswek123's ordinary160 work. The maintainer supplied GPT's candidate, theoretical notes and partial verifier, and Claude's proposal for slopes near the axes. OpenAI Codex adapted the latter, found and enclosed the violation, repaired the clock, ran the full replay and prepared this update. The replay uses the same enclosure algorithm as the search.
