# Mathematical research notes

[Shared moduli and two clocks for the no-three-in-line problem](shared-157802/README.md) proposes at least $\lceil1.57802n\rceil$ points for all sufficiently large $n$, conditional on a probability lemma for sharing moduli. The AI-generated, unrefereed draft documents a failure of the original clock and a full replay of the corrected table. [English paper](shared-157802/shared-157802.pdf) · [Filtering proof](shared-157802/FILTER_LEMMA.md) · [Derivation](shared-157802/PROOF.md) · [Replay](shared-157802/README.md#reproduce-the-checks) · [日本語](shared-157802/README_JA.md) · [Cross-checks](shared-157802/independent/README.md) · [確率補題の統合稿](shared-157802/FILTER_LEMMA_JA.md)

[Lean reduction for 1.57802](shared-157802/lean/README.md) · [Exact hypothesis](shared-157802/lean/NTL157/NodeTarget.lean) · [Reproduction](shared-157802/lean/README.md#reproduction). The formal result requires the geometric certificates for the corrected design. Their full numerical evaluation is external.

[Eight layers for the no-three-in-line problem](structural-1573/README.md) proposes a liminf lower bound of 1.573008277656578420… using the correlated thinning reduction. This unrefereed AI-generated note checks the entire angular domain directly and isolates an obstruction for increasing coordinate sum. [Illustrated summary](structural-1573/structural-1573.pdf) · [Proof](structural-1573/PROOF.md) · [Replay](structural-1573/README.md#reproduce-the-checks) · [日本語](structural-1573/README_JA.md)

[Three local orders for the no-three-in-line problem](three-orders/README.md) changes the order within the first three layers of the 52-layer construction. This AI-generated, unrefereed draft gives conditional bounds of 1.572234023874828… for the liminf and $n^{0.05101n}$ for the number of legal sets of exactly $\lceil1.572234n\rceil$ points for sufficiently large $n$. [English paper](three-orders/three-orders.pdf) · [Reproduce the checks](three-orders/README.md#reproduce-the-checks) · [日本語](three-orders/README_JA.md)

[A double filter for the no-three-in-line problem](double-filter/README.md) extends the 52-layer construction below. The conditional claims are a liminf bound of 1.571630161176485… and at least $n^{0.03312n}$ unordered configurations at size $\lceil1.57163016n\rceil$ for all sufficiently large $n$. [English paper](double-filter/double-filter.pdf) · [Replay record](double-filter/evidence/replay.txt) · [日本語](double-filter/README_JA.md)

[Correlated thinning and a proposed bound of 1.5716](layered-15716/README.md) uses 52 candidate layers followed by a compensated sweep. The draft depends on an external angular bound and unformalized probability arguments. [English paper](layered-15716/layered.pdf) · [Replay record](layered-15716/evidence/replay.txt)

A 40 by 40 candidate for the asymptotic construction has exact mass 1.552030375. Its terminal capacities and eleven local angular bounds have been checked. Its whole-board angular cover is open. [Candidate and local verifier](warped-density-40/README.md)

The December finite-grid note gives coordinates, independent exchange certificates and sharp bounds for nine two-ring unions. [Read the note and run its verifier](finite-exchanges/README.md)

[How many points survive a higher direction cutoff?](height-count/README.md) A conditional counting argument about deletion from a uniformly sampled configuration. [English note](height-count/height-bridge.pdf) · [日本語](height-count/README_JA.md)

## Historical notes

These notes describe the proposed construction and the organization preceding the formalization. They supply background for the code. They include statements whose full formal proof or concrete-input instantiation remains unfinished.

Start with `preparation/PROOF_FOR_LEAN_JA.txt`, then the first and second followups. The individual geometry, stochastic and checker notes in `preparation/` give more detail.

All public copies have a status banner and local machine paths redacted. Their original/public hashes are recorded in `evidence/research-notes.json`. The Lean source files are preserved byte for byte and are the authoritative statements of what has been formalized.

The current publication scope is described by the root `README.md` and `STATUS.md`, not by older progress claims in these notes.
