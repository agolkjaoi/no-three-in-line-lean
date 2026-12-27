"""Exact examples for the block estimates, using only Python's standard library.

These are finite incidence systems. They test the accounting independently of
the Lean library and do not supply the large grid estimates.
"""
from fractions import Fraction as F
from itertools import combinations, product
from math import prod


def pair_example():
    # Two centers. Each trial has a distinct earlier hit toward each center.
    # Every pair outside the specified triples generates a two-point line.
    r = 13
    t, b, p, c = F(1, 16), F(1, 96), F(1, 100), F(1, 256)
    k = 2
    assert 3*k*b <= t and c < p < b
    v, w = 3*r, 3*r+1
    sites = frozenset(range(w+1))
    triples = [frozenset((base+x, 2*r+x, center))
               for base, center in ((0, v), (r, w)) for x in range(r)]
    assert all(len(L & H) <= 1 for L, H in combinations(triples, 2))
    links = {frozenset((x, y)): frozenset((x, y)) for x, y in combinations(sites, 2)}
    for L in triples:
        for z in combinations(L, 2):
            links[frozenset(z)] = L

    def line(x, y):
        return links[frozenset((x, y))]

    masses = {x: c if x in (v, w) else p for x in sites}
    lines = set(links.values())
    loads = {L: sum(masses[x] for x in L) for L in lines}
    assert max(loads.values()) < t
    incident = {x: [L for L in lines if x in L] for x in sites}
    Fprod = dict.fromkeys(lines, F(1))
    S = dict.fromkeys(lines, F(0))
    trials = dict.fromkeys(sites, F(0))
    Q = {}
    credit = masses.copy()
    out = set()
    live = set(sites)

    # Process the actual successful prefix and its misses. On these lines
    # c_L is 0 before the first success and 1 after the first success.
    while live:
        i = min(live)
        assert i < v
        X = int(i < 2*r)
        pi = credit[i]
        assert pi == p
        trials[i] = pi
        live.remove(i)
        active = {x for x in live if line(i, x) & out}
        for x, y in combinations(sorted(active), 2):
            if i not in line(x, y):
                Q[x, y] = Q.get((x, y), 0) + pi
        for L in incident[i]:
            a = F(bool(L & out))
            assert Fprod[L] > 0
            S[L] += pi/Fprod[L]
            ratio = (1-a*X)/(1-a*pi)
            Fprod[L] *= ratio
            for x in live & L:
                credit[x] *= ratio
        if X:
            out.add(i)
        credit[i] = F(0)
        assert all(0 < credit[x] < b for x in live)
        assert all(S[L] <= F(9, 8)*loads[L]+2*t for L in lines)
        live = {x for x in live if all(x not in z or q <= 2*t for z, q in Q.items())}

    assert Q == {(v, w): r*p} and (r-1)*p <= 2*t < Q[v, w] <= 3*t
    assert credit[v] == credit[w] == c/(1-p)**r
    assert all(len(out & L) <= 2 for L in lines)
    assert out == set(range(2*r))
    hits = {x: F(x in out) for x in sites}
    domain = {i for i in sites if i < min(v, w) and i not in line(v, w)}

    def options(i, x, T):
        L = line(i, x)
        if L & T or loads[L] > F(1, 4):
            return [None]
        return [j for j in L if j < i]

    def witnesses(i, x, T, f):
        return sum((1 if j is None else f[j]) for j in options(i, x, T))

    def branch(T, f, g):
        return sum(f[i]*witnesses(i, v, T, g)*witnesses(i, w, T, g)
                   for i in domain - T)

    def blocks(T):
        for i in domain - T:
            for a, z in product(options(i, v, T), options(i, w, T)):
                marks = [j for j in (a, z) if j is not None]
                assert len(marks) == len(set(marks))
                assert not (set(marks) & (T | {v, w, i}))
                yield i, marks

    assert branch(set(), trials, hits) == Q[v, w]
    # Include the empty prefix, all reachable proper prefixes and several
    # external exclusions to exercise one or two omitted witness choices.
    prefixes = [set()] + [{i, *marks} for i, marks in blocks(set())]
    assert len(prefixes) == r+1
    cases = prefixes + [{0}, {r}, {0, r}, set(range(3)) | set(range(r, r+3))]
    patterns = set()
    for T in cases:
        assert len(T) <= 3*k
        catalog = list(blocks(T))
        patterns.update(len(V) for _, V in catalog)
        for f, g in ((masses, masses), (trials, hits)):
            assert sum(f[i]*prod(g[j] for j in V) for i, V in catalog) == branch(T, f, g)
        pay = branch(T, trials, hits)
        assert Q[v, w] <= pay + sum(trials[x] for x in T)
        assert pay >= t
        R = r*p*p
        for s in (F(1, 8), F(1, 128)):
            degree = max(sum(loads[L] > s for L in incident[x]) for x in sites)
            price = 2*s*(R+2*(3*k)) + p*(degree+3*k)**2
            assert branch(T, masses, masses) <= price
    assert patterns == {0, 1, 2}
    print(f'Pair alarm Q={Q[v,w]}, threshold={2*t}, checked {len(cases)} prefixes/exclusions.')


def retirement_example():
    # A star of r triples through v. Each contains an earlier hit and a
    # subsequent miss. All unlisted links have just two sites. Every update
    # before the last miss keeps v live. Use powers to evaluate this path.
    k, K, r = 2, 4, 10000
    t, b, p = F(1, 16), F(1, 96), F(1, 100)
    m = b*(1-p)**r
    assert 0 < m < p < b and 3*k*b <= t
    assert 2*p+m < t  # no heavy links, even at threshold t
    assert m/(1-p)**(r-1) < b == m/(1-p)**r
    # All F equal one before their own miss. Only v receives positive
    # coefficient updates, so Q stays zero. No line receives S > 2p.
    assert 2*p < 2*t
    spent, risk = r*p, r*p*p
    assert spent == 100 and risk == 1
    # p <= -log(1-p) <= p/(1-p) bounds the transcendental threshold.
    exclusion = 12*K*k
    lower = (1-b)*r*p - exclusion
    upper = (1-b)*r*p/(1-p) - exclusion
    assert 0 < lower <= upper <= spent-exclusion
    for depth in range(k):
        # Exact counts of choices at any prefix of this length.
        assert (r-depth)*p >= upper
        assert (r-depth)*p*p <= risk
    print(f'Retirement at equality after {r} misses, positive level in [{lower}, {upper}].')


if __name__ == '__main__':
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    pair_example()
    retirement_example()
