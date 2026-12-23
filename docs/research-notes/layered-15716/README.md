# Correlated thinning for the no-three-in-line problem

[English paper, 16 pages](layered.pdf) · [LaTeX](layered.tex) · [日本語](README_JA.md) · [New checks](evidence/replay.txt) · [Patch check](evidence/patch.txt)

**Unrefereed, AI-generated research draft, 23 December 2026.** Let $F(n)$ be the maximum number of points in the ordinary $n$ by $n$ integer grid with no three collinear. The draft proposes

$$
\liminf_{n\to\infty} F(n)/n \ge
\frac{9860909703718526490723297607}{6274408543750000000000000000}
=1.5716078471716789\ldots .
$$

This would give at least $\lceil 1.5716n\rceil$ points for every sufficiently large $n$. There is no explicit starting size. The claim depends on the all-pivot angular bound (A) from [Alswek123's ordinary160 construction](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/tree/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160) and the probabilistic arguments in this paper. It has no Lean proof.

## What the filter does

The sweep can afford to start with fewer, heavier candidates in regions where early points face little risk. A single random affine function selects candidates in 52 layers. The tests are pairwise independent, yet some triples on a common line cannot survive together. Later points benefit from the missing pairs. Their risk must be estimated **conditional on the point itself surviving**.

[Sections 3–7](layered.pdf#page=3) address that conditional estimate. [Sections 8–10](layered.pdf#page=8) extend the compensated sweep to different weight thresholds at different sites. These are the mathematical arguments most in need of review. The finite calculations start on [page 11](layered.pdf#page=11).

## Reproduce the checks

Use a checkout of this directory on Linux or WSL with Python 3.10 or newer, the standard library, and g++ with OpenMP and signed 128-bit integers. Run without Python optimization. The directory must be writable.

```sh
python3 -B -S prepare.py
OMP_NUM_THREADS=4 python3 -B -S verify.py
python3 -B -S base/verify.py --replay --threads 8
```

1. [prepare.py](prepare.py) fetches the original table, 32 sector summaries and solver from revision `cd104994c78e1ee00438546f65556e89fe9f1cdb` of the linked repository. It verifies SHA-256 hashes, applies [38 cell changes](base/r2040000_500.patch), and checks the archived scores and arithmetic. To avoid network access, substitute `python3 -B -S prepare.py --source /path/to/ordinary160` with the original `records/` directory present.
2. [verify.py](verify.py) compiles [early.cpp](early.cpp) and [late.cpp](late.cpp) with signed-overflow checks. It verifies the three early layers, 17 later time bands and the terminal region, then runs [audit.py](audit.py). The audit independently reconstructs [the correction](delta.dat) from [the GPT-generated starting correction](original/delta.dat), checks line loads by a second method, enumerates the layer comparisons and checks the final dilation. Running `python3 -B -S audit.py` alone after preparation checks arithmetic only.
3. The last command generates a local variant of the pinned upstream solver using [make_local.py](base/make_local.py), compiles it with overflow traps and recomputes the 89,134 triangle tests affected by the patch. Its output is compared against [the saved transcript](base/r2040000_500.log) ignoring elapsed time. This step runs code from the pinned upstream revision. Inspect the source before execution if desired.

Each command should finish with `PASS`. The patch script also prints a separate scaling experiment for the basis alone. The present calculation uses $\gamma=25097652704/25097634175$ as on page 11. The final result is the **scaled mass** in the second command.

| Quantity | Result |
|---|---:|
| Basis patch, accepted leaves | 70,437 |
| Early unresolved boxes at subdivision 32 | 0 |
| Smallest integer margin across 17 bands | 3,146 |
| Terminal boxes at depth 11 | 56,988 |
| Unresolved after that depth | 0 |
| Mass before final dilation | 1.571604075321898… |
| Maximum line load after dilation | < 1.999994 |
| Weakest layer's risk slack after dilation | > 0.0000001 |

The original 14,536,936 upstream triangle evaluations were **not** rerun here. To recompute them, use the [upstream exhaustive replay instructions](https://github.com/Alswek123/no-three-in-line-ordered-sweeps/blob/cd104994c78e1ee00438546f65556e89fe9f1cdb/followup/sweeps/ordinary160/README.md#exhaustive-computation). Neither replay checks the probabilistic lemmas.

## Attribution and scope

- Alswek123 supplied the public basis table, clock, upper-bound method, solver and original sector records. The preparation step obtains those files from their source.
- Thomas Prellberg's [discrete wavefront paper](https://arxiv.org/abs/2612.12629v1) is the starting point for the sweep argument. His [prime-tail note](https://github.com/ThomasPrellberg/no-three-in-line-wavefront-certificate/tree/c6e3a84531843ae1889be87dad06ce40acc25dfb/prime-tail) suggested the local replay approach.
- The maintainer supplied a GPT-generated Japanese draft and checks with coefficient 1.571403580955275. OpenAI Codex developed the modifications, adapted the checkers, re-examined the arguments and produced the English manuscript in a user-directed session. This was an AI review. No independent human verification or priority is claimed.
- This note concerns the number of points. It makes no claim about the number of distinct configurations. The [earlier 1.55045 manuscript](../../paper/triangle-155045/README.md) and [rectangular-schedule Lean result](../../FORMALIZATION_481.md) remain separate.

To rebuild the paper, run `pdflatex -no-shell-escape layered.tex` twice with a full TeX Live installation.
