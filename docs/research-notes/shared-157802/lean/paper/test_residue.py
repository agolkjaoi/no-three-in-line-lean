"""Exact small checks of the two high-line tests and the surviving triples.

Run python -B -S test_residue.py. The tests use integer counts and rationals.
They do not establish the asymptotic estimates.
"""

from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations, combinations_with_replacement, permutations, product
from math import gcd


def check_sieve(count):
    # One role on one line. Bucket names are interchangeable for this test.
    # Every size larger than m has the same effect as m+1 in the first test.
    for p, m in product((3, 5, 7, 11), range(1, 5)):
        for sizes in combinations_with_replacement(range(m + 2), p):
            light = [a for a in sizes if 0 < a <= m]
            second = sum(light) > 4*m
            final = [] if second else light
            assert sum(final) <= 4*m
            count["bucket patterns"] += 1
            if sum(light) == 4*m and max(sizes) > m:
                assert sum(final) == 4*m
                count["ties after first removal"] += 1
            if not second:
                continue
            for j in range(len(light)):
                # Each pivot in this bucket has the same set of choices.
                others = light[:j] + light[j+1:]
                triples = 6 * sum(a*b*c for a, b, c in combinations(others, 3))
                assert triples >= 6*m**3
                count["second-test pivot buckets"] += 1


def check_stride(count):
    # At offsets pj the quadratic difference vanishes modulo p.
    # J/M is the normalized half-width. The pivot shift uses half-ticks.
    M, N = 1009, 12
    offsets = [j for j in range(-N, N + 1) if j]
    for p, J in ((5, 41), (7, 29), (11, 19)):
        assert 2*p*J < M <= p*p*J
        for shift in (-2*J, -1, 0, 1, 2*J - 1):
            # Each bit records a slope in the common prime field.
            masks = []
            hits = [0]*M
            for j in offsets:
                mask = 0
                for x in range(M):
                    if (2*p*j*x + shift + 2*J) % (2*M) < 4*J:
                        mask |= 1 << x
                        hits[x] += 1
                assert mask.bit_count() == 2*J
                masks.append(mask)
            total = 0
            for i, a in zip(offsets, masks):
                for j, b in zip(offsets, masks):
                    # Covariance in units of 1/M^2. The first term is
                    # the overlap bound and the other two are mesh error.
                    g = gcd(i, j)
                    u, v = sorted((abs(i)//g, abs(j)//g))
                    cov = M*(a & b).bit_count() - (2*J)**2
                    assert v*abs(cov) <= 2*J*M + v*(M + 2*J*(u + v))
                    total += abs(cov)
                    count["stride pairs"] += 1
            variance = M*sum(k*k for k in hits) - sum(hits)**2
            harmonic = sum(Fraction(1, k) for k in range(1, N + 1))
            assert 0 <= variance <= total <= 32*J*M*N*harmonic


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return y*k-z*j, z*i-x*k, x*j-y*i


def check_witness(count):
    for p in (5, 7, 11):
        for r in permutations(range(1, p), 3):
            # g is a unit, so c = g^2 sigma visits every nonzero residue.
            seen = set()
            for c, t in product(range(1, p), range(p)):
                s = tuple((c*x*x - t*x) % p for x in r)
                assert s not in seen
                seen.add(s)
                normal = cross(r, s)
                assert all(a % p for a in normal)
                assert sum(a*x*x for a, x in zip(normal, r)) % p == 0
                count["unique witnesses"] += 1


def check_planes(count):
    B, K = 4, 5
    for p in (5, 7, 11):
        for normal in product(range(-K, K + 1), repeat=3):
            if normal[0] <= 0 or gcd(*normal) != 1 or any(a % p == 0 for a in normal):
                continue
            # On the plane, a vector with entries b,-a,0 in the chosen
            # positions gives the nonzero quadratic value ab(a+b).
            assert any(a*b*(a+b) % p for a, b in combinations(normal, 2))
            h = max(map(abs, normal))
            axis = next(j for j in range(3) if abs(normal[j]) == h)
            i, j = [k for k in range(3) if k != axis]
            slopes = defaultdict(dict)
            for x, y in product(range(1-2*B, 2*B), repeat=2):
                z, rem = divmod(-normal[i]*x - normal[j]*y, normal[axis])
                if rem or gcd(x, y, z) != 1 or not B <= max(abs(x), abs(y), abs(z)) < 2*B:
                    continue
                r = [x, y]
                r.insert(axis, z)
                if len({0, *(a % p for a in r)}) < 4:
                    continue
                if sum(a*t*t for a, t in zip(normal, r)) % p:
                    continue
                ray = tuple(t*pow(r[0], -1, p) % p for t in r)
                chart = abs(x) < abs(y)
                slope = Fraction(x, y) if chart else Fraction(y, x)
                bucket = slopes[ray, chart]
                if slope in bucket:
                    assert r == [-a for a in bucket[slope]]
                    count["opposite signs"] += 1
                bucket[slope] = r
            assert len({ray for ray, chart in slopes}) <= 2
            count["primitive planes"] += 1
            for bucket in slopes.values():
                order = sorted(bucket)
                for s, t in zip(order, order[1:]):
                    det = abs(cross(bucket[s], bucket[t])[axis])
                    assert det > 0 and det % (p*h) == 0
                    assert (t - s)*4*B*B >= p*h
                    count["adjacent slopes"] += 1


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions for the finite checks.")
    counts = Counter()
    for check in (check_sieve, check_stride, check_witness, check_planes):
        check(counts)
    assert len(counts) == 8 and min(counts.values()) > 0
    print("Residue tests", dict(counts))
