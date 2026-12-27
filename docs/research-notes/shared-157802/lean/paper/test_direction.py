"""Exact small checks of the D4 direction argument. Run python -B -S test_direction.py."""

from collections import Counter
from fractions import Fraction as F
from itertools import combinations, product
from math import gcd


def box(h):
    return [w for w in product(range(-h, h + 1), repeat=2) if w != (0, 0)]


def times(k, w):
    return k * w[0], k * w[1]


def check_reindex(n):
    """Compare unordered pairs, primitive directions, and unrestricted W=gD."""
    points = box(n)
    actual = Counter((u, v) for u, v in combinations(points, 2)
                     if u[0] * v[1] == u[1] * v[0])
    old, new = Counter(), Counter()
    for b in range(1, n + 1):
        for i in range(-b, b):
            if not i or gcd(i, b) != 1:
                continue
            for d in box(n // b):
                if i == -b and d < (0, 0):
                    continue
                new[tuple(sorted((times(i, d), times(b, d))))] += 1
                if gcd(*d) == 1:
                    for g in range(1, n // (b * max(map(abs, d))) + 1):
                        old[tuple(sorted((times(i*g, d), times(b*g, d))))] += 1
    assert actual == old == new
    for p in (3, 5, 7):
        assert sum(gcd(*w) % p == 0 for w in points) == (2*(n//p)+1)**2 - 1
    return len(actual)


def evaluate(q, w, p):
    a, b, c = q
    x, y = w
    return (a*x*x + b*x*y + c*y*y) % p


def forms(p):
    """Test all projective points, including (1,0), independently of the count."""
    directions = [(1, 0)] + [(t, 1) for t in range(p)]
    qs = [q for q in product(range(p), repeat=3)
          if all(evaluate(q, w, p) for w in directions)]
    assert 2 * len(qs) == p * (p-1)**2
    assert set(Counter((a, b) for a, b, c in qs).values()) == {(p-1)//2}
    squares = {t*t % p for t in range(1, p)}
    for u, v in [((1, 0), (0, 1)), ((1, 2), (1, 1))]:
        joint = Counter((evaluate(q, u, p), evaluate(q, v, p)) for q in qs)
        for a, c in product(range(1, p), repeat=2):
            assert 2 * joint[a, c] <= p+1
            assert 2 * joint[a, c] == (p-1 if a*c % p in squares else p+1)
        for f in ([int(x == 1) for x in range(p)], list(range(p))):
            total = sum(count*f[a]*f[c] for (a, c), count in joint.items())
            bias = sum(f[a] * (1 if a in squares else -1) for a in range(1, p))
            assert F(total, len(qs)) == F(sum(f), p-1)**2 - F(bias, p-1)**2 / p
    return qs


def check_variance(p, h, qs):
    """Use 0/1 weights after clearing n^2. Keep the two height regimes separate."""
    vectors = [(x, y) for x, y in box(h) if (x % p or y % p) and (2*x-y) % 5]
    rows = {}
    for x, y in vectors:
        slope = y * pow(x, -1, p) % p if x % p else None
        rows.setdefault(slope, []).append((x, y))
    for f in ([int(x == 1) for x in range(p)], [(x+1)**2 for x in range(p)]):
        nu = F(sum(f[1:]), p-1)
        cap = 9*h*max(f) if h < p else 18*h*h*nu/p
        totals = []
        for q in qs:
            sums = [sum(f[evaluate(q, w, p)] for w in row) for row in rows.values()]
            assert max(sums) <= cap
            totals.append(sum(sums))
        mean = len(vectors) * nu
        assert F(sum(totals), len(qs)) == mean
        variance = F(sum(s*s for s in totals), len(qs)) - mean**2
        assert variance <= cap * mean  # Nonparallel covariances are nonpositive.


if __name__ == "__main__":
    pairs = sum(check_reindex(n) for n in (3, 6, 9))
    count = cases = 0
    for p in (3, 5, 7, 11):
        qs = forms(p)
        count += len(qs)
        for h in (1, p-1, p, p+2):
            check_variance(p, h, qs)
            cases += 2
    print(f"Direction checks passed for {pairs} pairs, {count} forms and {cases} variance cases.")
