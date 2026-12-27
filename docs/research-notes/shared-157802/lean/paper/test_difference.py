"""D5 with j on the M-grid and phase offsets on the G-grid. Finite examples."""
from itertools import product


def verify(M, A, Q, r, rv, c0, cx, cy):
    B0 = 2 * (3+1)**3 + 1
    G = B0*M
    # rho = r/M, Rv = rv/M. D, V are scaled by G.
    D, V = A*r*B0, rv*B0
    assert 2*D < G and max(c0, cx, cy) <= 3 and (cx, cy) != (c0, c0)
    candidates = list(product(range(A), repeat=2))
    freq = [a*(c0-cx)-b*(c0-cy) for a, b in candidates]
    assert Q*(max(freq)-min(freq)) < M
    if cx != cy:
        differences = {}
        for i, (a, b) in enumerate(candidates):
            for k, (x, y) in enumerate(candidates):
                if i != k and freq[i] == freq[k]:
                    step = a-x-b+y
                    assert step and differences.setdefault(step, (a-x, b-y)) == (a-x, b-y)

    good = bad = full = empty = variance = 0
    for s in sorted({-V, -V+1, -3, 0, 2, V-1}):
        assert -V <= s < V
        hits = [0]*len(candidates)
        for theta in range(M):
            X = B0*(c0-cx)*theta + M*(c0*c0-cx*cx) + s
            Y = B0*(c0-cy)*theta + M*(c0*c0-cy*cy) + s
            counts, witness = [0]*M, {}
            for i, (a, b) in enumerate(candidates):
                window = 0
                for j in range(M):
                    z = Q*(a*X-b*Y) + j*B0
                    if (z+D) % G < 2*D:
                        window |= 1 << j
                        counts[j] += 1
                        witness[j] = (a, b)
                assert window.bit_count() == 2*A*r
                hits[i] |= window << (theta*M)
            mu = 2*A*r*A*A  # M times E[Z].
            assert sum(counts) == mu
            empty += counts.count(0)
            variance += sum((M*z-mu)**2 for z in counts)
            if 2*len(witness) <= M:
                bad += 1
                continue
            good += 1
            full += int(len(witness) == M)
            for j in range(M):
                t = next(t for t in witness if (t+j) % M in witness)
                a, b = witness[t]
                x, y = witness[(t+j) % M]
                u, v = Q*(x-a), Q*(y-b)
                assert max(abs(u), abs(v)) < Q*A and u % Q == v % Q == 0
                z = (u*X-v*Y+j*B0) % G
                assert min(z, G-z) <= 2*D
        for i, rows in enumerate(hits):
            for k, cols in enumerate(hits):
                if freq[i] != freq[k]:
                    assert (rows & cols).bit_count() == (2*A*r)**2
    assert bad*M <= 2*empty and empty*mu**2 <= variance
    return good, bad, full, good*M


if __name__ == "__main__":
    totals = [0]*4
    for case in [(17, 2, 1, 1, 1), (23, 3, 2, 1, 2), (37, 4, 2, 1, 1),
                 (29, 3, 2, 2, 3), (53, 3, 1, 1, 1)]:
        for labels in [(1, 2, 2), (2, 1, 2), (2, 3, 1), (3, 1, 2)]:
            result = verify(*case, *labels)
            totals = [a+b for a, b in zip(totals, result)]
    good, bad, full, shifts = totals
    assert good > full > 0 and bad > 0
    print("D5 pivot phases:", good, "majorities including", full, "full covers,", bad,
          "non-majorities.")
    print("All", shifts, "shifts recovered from majority sets on the M-grid.")
