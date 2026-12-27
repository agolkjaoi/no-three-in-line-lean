# Difference sets and a deterministic sweep for the corrected 1.57802 design

**Local English research draft, 27 December 2026. AI-assisted and unrefereed.**

[PROOF.md](PROOF.md) contains the transfer argument in one file. Part A states the hypotheses. Part F identifies the exact external input and applies the theorem to the corrected table. For readers focused on this particular design, [TABLE_ONLY.md](TABLE_ONLY.md) gives an optional replacement for the last count in D3 and the associated exponents in A.

The coefficient is unchanged. With the angular enclosure hypothesis as stated in F, the conclusion is $F(n)\ge\lceil1.57802n\rceil$ for all sufficiently large $n$. This folder supplies neither an effective starting size nor a Lean proof. The small checks include exact table arithmetic and finite examples. They do not check the geometric subdivision or prove the asymptotic estimates.

## Review of the proposed reductions

The supplied Japanese note proposed six changes to the earlier counting proof. They fit together, with the qualifications below. The main gain is in the kinds of lemmas needed for a formal proof. The paper remains about the same length because it includes the transfer argument and its error estimates.

1. **D5, simultaneous phase shifts.** A set covering strictly more than half of a finite cyclic group has every residue as a difference. A single variance estimate now suffices in the mixed-label cases. We use the same square of candidates for both exponents. Keeping the largest factorial at most $\log n$ makes the coprimality error little-oh of $\log n$. A fixed factorial instead requires choosing it for a fixed margin. The three-dimensional lattice argument is gone.
2. **D4, quadratic forms.** The actual filter uses anisotropic forms. Calculate a variance under all forms with the value at zero reset to zero. Bound the positive excess before conditioning. This keeps the leading term unchanged. The earlier direct joint count is also valid. The new proof uses only independence of two basis evaluations and the one-vector law.
3. **D3, one high-line deletion rule.** A crowded class anywhere on the line forces a fixed list of differences to have many short residuals. The variance bound covers that event without guessing the class. The general count uses the whole box at each common divisor. The table-only count uses the measured width gap below $1/16$ and a common denominator of 128 for the exponents. This route also removes the projected determinant bound.
4. **C, integer windows.** The injection in the proposal proves a one-sided comparison. Counting the two extra boundary strips separately allows the old radii on the right. Neither two-sided covariance control nor continuous intersection lengths are needed. The endpoint of the negatively signed second interval matters.
5. **E, one-step score.** A branch with score at least the current value always exists. Multiplying each nonroot factor by its mass from the start avoids dividing by the trial probability. The proof uses neither a probability space of paths nor an enumeration of complete trial outcomes. The number of witness lists can still be large. This is an existence argument.
6. **B and F, geometry interface.** The two interior nodes have the required moments. A rational telescoping inequality reduces the explicit initial sum from the proposed eight terms to three. The gain from the verifier's coefficient increment requires all branches to cover the cushioned matrix. In particular, near the axes the square of the total chord works since each entry is at most one. All 9,261 coefficient identities were checked against the corrected widths. They certify a sum of squares for the role matrix only.

### Scope of the geometric input

At the pinned revision, see the [direct and split driver](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/driver.py), [shared calculation](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/shared.py) and [axis bounds](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/axis.cpp). We checked how the coefficient increment enters these branches. The archived evidence for covering 23,949 roots and 15,074,340 terminal regions remains separate. The validity of the envelopes, subdivision coverage, directed rounding and implementation arithmetic still matters for the application.

## Reproduce the small checks

Use Python 3.10 or later in this directory. No external packages are required.

```text
python -E -B -S run_checks.py
```

Compare with [CHECKS.txt](CHECKS.txt). The first nineteen suites were retained for regression coverage, including earlier approaches to the phase, kernel and trial arguments. The last six cover this revision and can also be run separately.

| Test | What it checks |
|---|---|
| [check_ntl_lean.py](check_ntl_lean.py) | Unchanged supplied Python script. Pass `candidate.npz` as its argument to include the mask identities. Its eight-term bound and conservative exponents are independent cross-checks. |
| [test_three.py](test_three.py) | Cleared polynomial identity, three-term sum, slack implication and two-node quadrature |
| [test_ticks.py](test_ticks.py) | Integer injections and boundary strips including negative coefficients, crowded classes and distinct triples |
| [test_difference.py](test_difference.py) | Actual $j/M$ shifts with $1/G$ offsets, frequency independence, strict majority and recovery of every shift in finite examples |
| [test_excess.py](test_excess.py) | Conditioning only the excess, zero resets, sums over parallel vectors, minimum discount and the table-only exponents |
| [test_score.py](test_score.py) | Exact rational comparisons on small trees, including positive skipped weights and discounts. Uses explicit local witness bounds and normalized factors equivalent to E3. |

The data file `candidate.npz` is an unchanged copy of the corrected input inside the [archived replay package](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip). Its SHA-256 is `eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049`. No network connection is required. The archived full verifier is a separate dependency for the angular certificate.
