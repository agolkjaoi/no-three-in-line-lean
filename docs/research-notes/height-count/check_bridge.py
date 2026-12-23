"""Finite sanity checks for height_bridge_ja.md. Not an asymptotic proof."""
from collections import Counter
from fractions import Fraction as Q
from itertools import combinations
from math import exp, gcd, log

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")


def constants():
    # Use the bounds in Appendix A of the input note.
    p = Q('2.25873')
    a = Q('0.30686')
    delta = 1 - a * (1 + p)
    assert delta == Q('0.0000261122')
    assert Q('0.30686') * (1+p) < 1
    assert Q('1.6') - Q('0.30686') * Q('1.129120') > Q('1.2535')
    assert Q('0.00001') * 2 / Q('9.869604402') > Q('0.000002')
    assert min(delta / (1 + p), Q('0.30687') - a) > Q('0.000008')
    assert Q('0.000008') * 2 / Q('9.869604402') > Q('0.0000016')
    assert delta * Q('1.128959') > Q('0.00002947')
    print("Numerical implications of the input bounds: PASS")


def dependencies(n):
    """List all triples and for each ordered pair j<v all earlier witnesses."""
    low, high = [], []
    for j, v in combinations(range(n*n), 2):
        dx, dy = v % n - j % n, v // n - j // n
        g = gcd(dx, dy)
        h = max(abs(dx), abs(dy)) // g
        if h > 2:
            continue
        earlier = sum(1 << i for i in range(j)
                      if (i % n - j % n)*dy == (i // n - j // n)*dx)
        if earlier:
            for i in range(j):
                if earlier >> i & 1:
                    (low if h == 1 else high).append((1 << i) | (1 << j) | (1 << v))
    return low, high


def extension_mask(S, full, blocked):
    A = full ^ S
    for triple in blocked:
        missing = triple & ~S
        if missing and not (missing & (missing-1)):
            A &= ~missing
    return A


def finite():
    n, k = 5, 6
    m = n*n
    red = sum(1 << i for i in range(m) if i % 5 != 0)
    full = (1 << m) - 1
    low, high = dependencies(n)
    assert low and high and len(low+high) == len(set(low+high))
    example = sum(1 << (x+n*y) for x, y in
                  [(4, 1), (2, 2), (0, 3), (2, 0), (3, 2), (4, 4)])
    assert not any(example & t == t for t in low)
    pairs = [t for t in high if example & t == t]
    assert len(pairs) == 2 and not (pairs[0] & pairs[1])
    assert max((example & ~(1 << 12) & ~(1 << 13) & t).bit_count()
               for t in low + high) <= 2
    accepted = []
    total = 0
    for ids in combinations(range(m), k):
        S = sum(1 << i for i in ids)
        if any((S & tri) == tri for tri in low):
            continue
        total += 1
        if (red & S).bit_count() != 5:
            continue
        violations = sum(S & red & tri == tri for tri in high)
        if violations <= 1:
            accepted.append((S, violations))
    print(f"5x5, low-legal {total}, marked family {len(accepted)}")
    assert total == 44378 and len(accepted) == 19700
    assert {v for _, v in accepted} == {0, 1}
    for S, _ in accepted:
        for blocked in (low, low+high):
            if any(S & tri == tri for tri in blocked):
                continue
            A = extension_mask(S, full, blocked)
            changes = [extension_mask(S ^ (1 << i), full, blocked).bit_count() -
                       A.bit_count() for i in range(m) if S >> i & 1]
            assert min(changes) >= 0 and sum(changes) <= 2*m - k
    print("One-deletion bound: PASS")
    for order in [list(range(m)), sorted(range(m), key=lambda i: (7*i)%m)]:
        def permute(mask):
            return sum(1 << j for j, i in enumerate(order) if mask >> i & 1)
        R = permute(red)
        prior_masks = {}
        for tri in low+high:
            pt = permute(tri)
            i, j, v = [i for i in range(m) if pt >> i & 1]
            key = j, v, tri in high
            prior_masks[key] = prior_masks.get(key, 0) | (1 << i)
        edges = [(*key, val) for key, val in prior_masks.items()]
        family = [(permute(S), v) for S, v in accepted]
        counts = [Counter(S % (1 << i) for S, _ in family) for i in range(m+1)]
        for limit in [0.48, 1.0]:
            means = [0.0]*m
            pos = [0.0, 0.0]
            neg = cost = 0.0
            penalty = [log(n), log(2)]
            for S, violations in family:
                q = [counts[i+1][S % (1 << i) | (1 << i)] / counts[i][S % (1 << i)]
                     for i in range(m)]
                F = [int(x <= limit) for x in q]
                active = S & sum(F[i] << i for i in range(m))
                used = 0
                for i, x in enumerate(q):
                    cost += F[i]*x*log(max(1, n*x))
                logW = [0.0]*m
                for j, v, g, prior in edges:
                    allowed = R if g else full
                    if not (F[j] and allowed >> j & 1 and allowed >> v & 1
                            and prior & active & allowed):
                        continue
                    tau = 1-exp(-penalty[g])
                    logW[v] += tau*q[j] - penalty[g]*(S >> j & 1)
                    if F[v]:
                        pos[g] += tau*q[j]*q[v]
                        neg += penalty[g]*q[v]*(S >> j & 1)
                        if S >> j & 1 and S >> v & 1:
                            assert g
                            used += 1
                assert used <= violations
                for v, val in enumerate(logW):
                    means[v] += exp(val)/len(family)
            assert max(means) < 1+1e-9
            assert neg <= log(2)*sum(v for _, v in family) + 1e-7
            assert sum(pos) <= cost + neg + 3*n*len(family)
            assert log(len(family)) <= k*log(n) - cost/len(family) + 2*n
            assert min(pos) > 0
            print(f"order={order[1]}, cutoff={limit}, two bands: PASS")


if __name__ == '__main__':
    constants()
    finite()
