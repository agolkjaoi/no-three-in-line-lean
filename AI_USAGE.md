# AI use and attribution

**27 December 2026 · Partial Lean formalization.** OpenAI Codex developed the [1.57802 Lean reduction](docs/research-notes/shared-157802/lean/README.md), English notes, audit tooling and finite tests with AI assistance, drawing on the earlier draft and supplied reduction notes. The package retains the [supplied arithmetic script](docs/research-notes/shared-157802/lean/paper/check_ntl_lean.py) and the corrected design. The theorem assumes geometric cell certificates. The saved reports document Lean checks of the stated implications. They provide no independent human review or formal certification of the external replay.

**26 December 2026 · English edition.** OpenAI Codex translated the [filtering proof](docs/research-notes/shared-157802/FILTER_LEMMA.md), the [audit](docs/research-notes/shared-157802/AUDIT.md) and the supporting notes. It adapted the archived geometric arguments for English readers and assembled the English PDF. This editorial work supplies no independent human review.

**25 December 2026 · Shared moduli and two clocks.** The maintainer supplied a GPT-generated candidate, proof notes and partial verification code, together with Claude's proposal for bounding directions near the axes. OpenAI Codex adapted the near-axis estimates, found and bounded a violation in the original table, corrected two clock entries, ran the full replay and prepared the [public draft and verification package](docs/research-notes/shared-157802/README.md). The replay uses the same enclosure method as the search. This work has not received independent human review.

**25 December 2026 · Follow-up audit.** Claude supplied a review of the filter and sweep arguments, a second chord evaluator and sample comparisons. Claude had read the original code and previously suggested the near-axis estimate. OpenAI Codex consolidated the [filter argument](docs/research-notes/shared-157802/FILTER_LEMMA.md), edited the [audit findings](docs/research-notes/shared-157802/AUDIT.md), matched the evaluator to the draft's cushion, added exact parameter checks and ran the [published tests](docs/research-notes/shared-157802/independent/README.md). No independent human review is claimed.

**24 December 2026 · Eight layers.** The maintainer supplied an AI-assisted design, partial checks and a comparison with increasing coordinate sum. OpenAI Codex implemented an affine lower bound for the discount, recomputed the early and comparison bounds, ran the complete late cover and prepared the [public note and replay](docs/research-notes/structural-1573/README.md). The calculation uses Alswek123's clock and sector enclosure and builds on Thomas Prellberg's sweep. The analysis and code have not received independent human review.

**23 December 2026 · Double filter.** The maintainer supplied additional GPT-generated drafts and computation files for the 112-label construction, the second test on the prefix and the counting argument. OpenAI Codex adapted the checks to the shared data, reran the finite calculations, developed a shorter argument for these exponents and wrote the [English extension](docs/research-notes/double-filter/README.md). The second arithmetic implementation uses the same angular bounds. These checks do not constitute independent human review.

**23 December 2026.** The maintainer supplied a GPT-generated Japanese proof draft and checkers for the 1.571403580955275 construction. OpenAI Codex combined a previous 38-cell patch with a revised schedule, modified and ran the programs, checked derivations and wrote the [English paper and reproduction guide](docs/research-notes/layered-15716/README.md). The note credits Alswek123 for the upstream input and solver and Thomas Prellberg for the compensated sweep and local replay idea. The results have not received independent human review.

This research and formalization have involved substantial use of OpenAI ChatGPT/Codex and AI reviews supplied by the project maintainer.

AI systems contributed mathematical proposals and derivations, proof organization, numerical programs, exact-arithmetic checks, Lean definitions and proofs, build orchestration, documentation and review. Separate AI contexts reviewed portions of the work. These reviews are not independent human peer review and do not provide an additional formal guarantee.

The human maintainer selected the research direction, requested revisions and experiments, and directed the work as a hobby project. This statement does not attribute every mathematical or programming step to human authorship.

The English manuscripts added on 10 November 2026 were assembled and checked with ChatGPT/Codex from the preparation notes, followups and later 481-phase dossier. AI work included translation, new mathematical exposition and derivations, checker review, exact-arithmetic checking, full finite replay, packaging and PDF layout review.

The subsequent [481-phase Lean progress](docs/FORMALIZATION_481.md) includes proofs, build checks and documentation prepared with ChatGPT/Codex.

[Version 0.2](docs/paper/481-phase/) presents an ordinary mathematical, computer-assisted proof of the `1.501 n` lower bound for all sufficiently large integer grids. Its finite input was rebuilt and replayed across all 481 phases and 242,176 positive type/cells. The stochastic arguments are natural-language proofs in the manuscript; the finite replay checks the geometric input and does not certify those arguments automatically. Version 0.1 had a conditional numerical application, and that limitation should not be confused with the stated scope of Version 0.2.

No independent human peer review or complete formal verification of Version 0.2 is claimed. The separate 3,242-module Lean snapshot is unchanged, and it does not prove the final `Target`. Separate AI reviews and a fresh execution are recorded as those activities, not as independent human authorship or human peer review.

Lean compilation checks the formal statements with their actual hypotheses. It does not automatically establish that those statements express the intended mathematical problem, that unverified inputs satisfy their premises, or that all research-note claims are correct.

No named author, affiliation or personal contact information is supplied for the original project material. Existing third-party attributions are retained where applicable. Publication under a GitHub account would identify the hosting account; this statement is not a claim of anonymous hosting.
