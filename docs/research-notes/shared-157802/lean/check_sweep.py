"""Exact checks of the queue, balances and state-based discounts on tiny boards."""
from fractions import Fraction as F
from itertools import combinations, permutations, product
from math import prod
from collections import Counter


def run(points, m):
    t, b = F(1, 16), F(1, 32)  # epsilon = 1
    assert 0 < m < b
    sites = frozenset(range(len(points)))

    def line(i, j):
        x, y = points[i]
        u, v = points[j]
        return frozenset(z for z, (a, d) in enumerate(points)
                         if (u-x)*(d-y) == (v-y)*(a-x))

    link = {(x, y): line(x, y) for x, y in permutations(sites, 2)}
    lines = set(link.values()) | {frozenset([x]) for x in sites}
    incident = {x: [L for L in lines if x in L] for x in sites}
    A = {L: m*len(L) for L in lines}
    assert max(A.values()) <= 1
    bar = {L: F(9, 8)*A[L] + 2*t for L in lines}
    counts = Counter()

    # Test the entire support, and each long line with every possible root.
    lists = [(sites, {})]
    for L in lines:
        if len(L) >= 3:
            lists.extend((L, {x: L for x in L if x != v}) for v in L)

    def visit(live, out, w, mult, S, P, Q, atom):
        counts['states'] += 1
        assert not (live & out)
        assert all(0 < w[x] < b for x in live)
        for L in lines:
            j = len(out & L)
            assert j <= 2 and (j < 2 or not (live & L))
            assert 0 <= S[L] <= bar[L]+t and S[L] <= F(3, 2)
            assert 0 <= P[L] <= 4*S[L] and (A[L] > t or P[L] <= 20*t)
            assert S[L] == sum(atom.get((x, L), 0) for x in L)
            if j < 2:
                assert F(1, 2) <= mult[L] <= 4
            if A[L] > F(1, 4):
                assert mult[L]*(2-S[L]) == 2-j
                counts['heavy'] += 1
            else:
                assert S[L] <= F(1, 2)
                if j == 0:
                    assert mult[L] == 1
                if j == 1:
                    assert mult[L] >= 1 and mult[L]*(1-S[L]) <= 1
            if j == 2:
                assert mult[L] == 0
                counts['saturated'] += 1
        assert all(0 <= a <= 3*t for a in Q.values())
        gross = len(out) + sum(w.values())
        if not live:
            counts['leaves'] += 1
            for x in sites:
                if w[x] > 0:
                    assert (w[x] >= b or any(S[L] > bar[L] for L in incident[x])
                            or any(x in z and a > 2*t for z, a in Q.items()))
                    counts['retired'] += int(w[x] >= b)
            return gross

        i = min(live)
        p = w[i]
        rest = live - {i}
        c = {L: F(1) if L & out else F(int(A[L] > F(1, 4)), 2)
             for L in incident[i]}
        P1, S1, Q1, atom1 = P.copy(), S.copy(), Q.copy(), atom.copy()
        for L in incident[i]:
            assert S[L] <= bar[L] and (i, L) not in atom
            atom1[i, L] = p/mult[L]
            assert 0 < atom1[i, L] <= 2*b
            S1[L] += atom1[i, L]
            P1[L] += p
        for x, y in permutations(rest, 2):
            if i not in link[x, y] and c[link[i, x]] and c[link[i, y]]:
                Q1[x, y] = Q.get((x, y), 0) + p
                counts['off'] += 1
        for support, skip in lists:
            active = [x for x in rest & support if c[link[i, x]]
                      and link[i, x] != skip.get(x)]
            h = len(active)
            if h < 2:
                continue

            def cost(U, V):
                return 2*sum(V.get(z, 0) + (0 if link[z] in
                             (skip.get(z[0]), skip.get(z[1])) else U[link[z]])
                             for z in permutations(support, 2))

            counts['simultaneous'] += 1
            counts['omitting' if skip else 'ordinary'] += 1
            counts['on'] += sum(i in link[x, y] for x, y in combinations(active, 2))
            assert cost(P1, Q1) - cost(P, Q) >= 2*p*h*(h-1)
            assert (1-p)*(1+2*p) >= 1
            for X in (0, 1):
                assert (1-p)**h * prod((1-c[link[i, x]]*X)/(1-c[link[i, x]]*p)
                                        for x in active) <= 1

        values = []
        for X in (0, 1):
            ratio = {L: (1-a*X)/(1-a*p) for L, a in c.items()}
            mult1 = mult.copy()
            for L in ratio:
                mult1[L] *= ratio[L]
            w1 = w.copy()
            w1[i] = F(0)
            for x in rest:
                L = link[i, x]
                w1[x] *= ratio[L]
                if w1[x]:
                    assert w1[x]/mult1[L] == w[x]/mult[L]
            live1 = frozenset(x for x in rest if 0 < w1[x] < b
                              and all(S1[L] <= bar[L] for L in incident[x])
                              and all(x not in z or a <= 2*t for z, a in Q1.items()))
            counts['killed'] += sum(w1[x] == 0 for x in rest)
            values.append(visit(live1, out | {i} if X else out,
                                w1, mult1, S1, P1, Q1, atom1))
        assert (1-p)*values[0] + p*values[1] == gross
        return gross

    zeros = dict.fromkeys(lines, F(0))
    assert visit(sites, frozenset(), dict.fromkeys(sites, m),
                 dict.fromkeys(lines, F(1)), zeros, zeros, {}, {}) == m*len(sites)
    assert counts['states'] == 2*counts['leaves']-1
    return counts


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    grid = list(product(range(3), repeat=2))
    cases = [(grid, F(1, 128)), (grid, F(31, 1024)),
             ([(x, 0) for x in range(9)], F(15, 512))]
    total = Counter()
    for board, weight in cases:
        total.update(run(board, weight))
    assert all(total[k] > 0 for k in ('off', 'on', 'retired', 'heavy', 'saturated',
                                      'killed', 'omitting', 'ordinary'))
    print('Exact queue checks passed.', dict(sorted(total.items())))
