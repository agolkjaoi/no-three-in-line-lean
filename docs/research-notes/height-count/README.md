# How many points survive a higher direction cutoff?

[English note, 5 pages](height-bridge.pdf) · [LaTeX](height-bridge.tex) · [日本語](README_JA.md) · [Counting draft, Japanese](source/height_count_ja.pdf)

**Conditional research note, 23 December 2026.** This is an unrefereed, AI-assisted argument about typical configurations. It gives no new bound on the maximum number of points in the unrestricted no-three-in-line problem. Both proofs remain outside the Lean formalization.

A line with primitive integer direction $(a,b)$ has height $\max(|a|,|b|)$. First forbid triples only on lines of height at most $n^\alpha$. Choose a legal set $S$ of $k$ points uniformly, with $k/n\to c$. Now raise the cutoff to $n^\beta$ for a fixed $\beta>\alpha$. How many of the original points can we keep if we choose the deletions after seeing the entire set?

Under the counting hypothesis on page 2, the proposed answer is **$o(n)$ points in probability**. More precisely, for each fixed $b>0$, the chance of keeping at least $bn$ points is at most $n^{-\rho n}$ for some $\rho>0$ and all sufficiently large $n$. This allows exceptional configurations. Sampling with a different distribution or introducing new points could give different results.

For example, take $k=\lfloor1.6n\rfloor$ and raise the exponent from $0.30685$ to $0.30686$. The counting draft predicts more than $n^{1.2535n}$ configurations at **each** cutoff. Yet a uniform sample at the first cutoff would have probability at most $n^{-0.000002n}$ of containing even one $n$-point subset legal at the second. There is no practical estimate for how large $n$ must be.

## Where the assumption enters

- The [counting draft](source/height_count_ja.md) defines the projection energy $J(c)$ in (1.2). Its Theorem 1 proposes a count with logarithm $(c-\alpha J(c)+o(1))n\log n$ when $\alpha(1+J'_+(c))<1$. Its exchange arguments in Sections 3–8 still need independent review.
- The [English note](height-bridge.pdf) bounds the number of sets containing a large subset with few additional triples. Page 2 fixes a colouring before any occupancy is revealed. Page 3 handles the two disjoint ranges of heights in a single entropy estimate. Pages 4–5 use the projection formulas (V1) and (V3) from Section 2 of the counting draft.
- Only the conversion of this last count to a probability uses the lower bound in Theorem 1. The [Japanese argument](height_bridge_ja.md) also includes an elementary estimate for the average effect of deleting one point.

## Reproduce the finite checks

From this directory on Linux or WSL, use Python 3.10 or newer with assertions enabled. The second check also needs GNU C++17 with signed 128-bit integers and overflow checks.

~~~sh
python3 -B -S check_bridge.py
(cd source/checks && python3 -B -S check.py)
~~~

The [first check](check_bridge.py) tests rational arithmetic, the diagram, and finite identities on a $5\times5$ grid. Of the 44,378 six-point sets legal at height one, 19,700 meet the additional colour and triple conditions. The program uses two orders and two probability thresholds. The conditional probability checks use floating point. [Expected output](bridge.log)

The [second check](source/README.md) verifies the numerical examples in the counting draft using the included arrays and polynomial certificates. [Expected output](source/checks/check.log)

Both checks were rerun under WSL. Neither proves an asymptotic statement. The two notes have different equation numbers.

## Provenance and build

The maintainer supplied the Japanese counting draft and its numerical checks. The [source directory](source/) preserves that input. OpenAI Codex developed the conditional argument using an earlier entropy estimate from this project and prepared the English and Japanese notes, figure and finite tests. No independent review or priority claim is implied.

To typeset the English note, run these commands in a scratch directory containing [the figure script](figure.py) and [the LaTeX source](height-bridge.tex). The build uses ReportLab and pdfLaTeX with the New TX fonts.

~~~sh
python3 -B figure.py
pdflatex -no-shell-escape -halt-on-error height-bridge.tex
pdflatex -no-shell-escape -halt-on-error height-bridge.tex
~~~
