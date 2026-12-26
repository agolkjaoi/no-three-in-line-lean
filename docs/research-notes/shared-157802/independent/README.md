# Cross-checks for the corrected 1.57802 input

[Main draft](../README.md) · [Derivation](../PROOF.md) · [Scope of the audit](../AUDIT.md) · [Filtering proof](../FILTER_LEMMA.md)

The checks use the [original replay archive](../ntl_157802_full_replay_20261225.zip) at commit [a815f70](https://github.com/agolkjaoi/no-three-in-line-lean/commit/a815f70c4ceaf2ed561749606714ecdf5acbcf37). Claude wrote a second chord evaluator after reading the first implementation. Claude also suggested the original near-axis estimate. Codex adapted the checks for this repository, matched the score to the draft, added exact parameter checks and ran the tests below. The work is AI-assisted and unrefereed.

## Reproduce the recorded runs

Run from **docs/research-notes/shared-157802**, the parent of this folder. Keep Python assertions enabled. Both scripts verify the archive's SHA-256 first.

~~~sh
z=ntl_157802_full_replay_20261225.zip
python3 -B -S independent/parameters.py "$z"
OMP_NUM_THREADS=4 WORKERS=4 OPENBLAS_NUM_THREADS=1 python3 -B independent/audit.py "$z" quick
~~~

The [parameter check](parameters.py) needs only Python 3.10+ and its standard library. It reads the pinned width array, checks the exponent inequalities and uses exact symmetric elimination on each 21-by-21 score matrix. All 21 pivot roles have one positive eigenvalue, with and without the coefficient cushion. It also enumerates the 268 ordered distinct-label cases in the zero-frequency calculation. The actual denominator 2001 excludes all exact resonances. The denominators 4 and 11 are controls. See the [parameter log](logs/parameters.txt).

The [second run](audit.py) needs Linux or WSL, NumPy, GNU C++17 with OpenMP and signed 128-bit integers, and temporary space for the unpacked archive and binaries. It compiles inside a fresh temporary directory. The last line should read **ALL QUICK CHECKS FINISHED**. See the [recorded run](logs/quick.txt). Timings, floating-point digits and random samples may vary by platform and library version.

| Command in place of quick | What it checks |
|---|---|
| table | Exact mass, axis loads and exponents. For other directions, scan half-integer offsets in floating point, then verify the top three candidates by rational clipping. The complete line-load check is in the [original verifier](../source/review/audit_table.py). |
| identities | Compare periodic interval intersections using fractions, including 159 average identities and 89 vanishing cases. |
| forest | Parse all four-way subdivision trees separately, checking root assignments, depth, terminal symbols and complete consumption of the data. |
| peaks | Re-evaluate selected pivots at 65,536 slope midpoints per chart and compare the old and corrected tables at the known violation. |
| chords 512 | Evaluate role-by-role chords at sampled slopes and barycentric positions, and compare to the published checker's envelopes. |
| leaves 400 11 | Use the published checker to recompute 400 sampled bounds and compare the second evaluator at points in those triangles. |
| rare | Repeat this comparison for every terminal using method H, f or u. |

The [second evaluator](risk.h) follows the triangle crossings of each line and clips linear clock inequalities along the resulting segments. By default it includes the same coefficient cushion of 1e-8 as the draft. The historical uncushioned score is printed separately at the first probe. At that probe the two values are 0.999838060674 and 0.999838070866. Neither is a global upper bound. A negative difference on a coarse mesh calls for finer quadrature or rigorous enclosures. The comparisons use floating point and supply consistency checks only.

The optional **scan** and **roots top** modes are longer exploratory tests. The latter uses a fixed list from the original audit. They are outside the recorded run. For a replay of every certified terminal, follow the [full replay instructions](../README.md#reproduce-the-checks). The full replay uses the published enclosure code. It does not establish the probability lemma or the correctness of that code.
