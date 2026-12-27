"""Exact checks of the local reductions in SCALES.md, independent of Lean.

Use the standard library. The finite examples below do not simulate the
table, the angular verifier or the asymptotic board construction.
"""

from fractions import Fraction as F
from itertools import combinations
from math import ceil


MU = F(4039731200025609, 2560000000000000)
TOL = F(1, 500000000000)
GAMMA = F(1, 2 * 10**9)
EPS = GAMMA / 8


def fixed_scales():
    k = 10**15
    c, roles = 9, 21
    tau = TOL / 4
    t = EPS / (384 * k**2)
    b = t / (3 * k)
    assert k > 4096 and 0 < b <= EPS / 4
    assert 3 * k * b == t and 2 * b <= t <= EPS / 16
    assert 96 * (4 / EPS) * t * k**2 == 1
    # Bernoulli over blocks gives a factor at least two per block.
    # For the second rate use 1-z <= 1/(1+z). Replace exp(1) by 3.
    def bound(z, power):
        length = ceil(1 / z)
        assert 1 + length * z >= 2
        return F(1, 2 ** (power // length))

    assert 3 * 16 * (6 * c)**4 * bound(EPS / 8, k - 4) / t**4 < tau
    assert 3 * bound(EPS / 2, k) < tau
    a = 8 * (6 * c)**2
    d, e = ceil(a / F(1, 4)**2), ceil(a / t**2)
    assert d * F(1, 4)**2 >= a and e * t**2 >= a
    coeff = 2 * (1 + 2 * (d + 3*k)) + F((a + 1 + 3*k)**2, 2)
    for y in (F(1), F(13, 7), F(10**25)):
        g = ceil(a * y**4)
        price = 2 / y**2 * (y + 2*(d + 3*k)) + (g + 3*k)**2 / (2 * y**16)
        assert g / y**4 >= a and price <= coeff / y
    # Only scalar line costs at the conservative U cutoff.
    u = 10**60
    low = 132 * 512 * roles**2 * c**2 * 2048
    high = F(16 * 1179648, 3) * (2049 + 1) + 4096
    assert (low + high) / u <= TOL / 6
    assert F(2 + 2 * 1296 + 1, u) <= 2 * EPS
    assert F(4 * roles * c, u)**2 <= TOL / 6 * EPS**2
    assert 5 * GAMMA / 8 - 3 * GAMMA / 8 == 2 * EPS
    assert 7 * GAMMA / 8 - GAMMA / 8 > 5 * GAMMA / 8
    assert MU - 5*TOL - F(157802, 100000) == F(9, 2560000000000000)
    print("PASS fixed depth, two rates, three pair bounds and scalar costs")


def weighted():
    # Each list gives mass and conditional failure probability at n = 1
    # in the abstract inequality. The number of sites is arbitrary.
    t = TOL
    for terms in (
        [(MU-t, F(0)), (t/2, t/6)],
        [(MU-3*t/4, F(0)), (t/4, t/3)],
        [(MU, F(0)), (t*t/12, F(1))],
    ):
        base = sum(m for m, q in terms)
        charge = sum(m*q for m, q in terms)
        kept = sum(m for m, q in terms if q <= t/6)
        assert base >= MU-t/2 and charge == t*t/12
        assert (base-kept) * (t/6) <= charge and kept >= MU-t
    print("PASS weighted trimming at the budget boundary, including probability one")

def restrictions():
    # Two low and two high rays at one pivot. On a high ray average the
    # unmarked products over five slopes for each outer sample. Enumerate
    # every restriction of the support, without rescaling any weight.
    base = [F(i + 1, 24) for i in range(9)]
    low = ((0, 1, 2), (3, 4))
    high = ((5, 6), (7, 8))
    outer = range(6)
    slopes = range(5)

    def pairs(ray, mask, f):
        return sum((f(i)*f(j) for i, j in combinations(ray, 2)
                    if (mask >> i) & (mask >> j) & 1), F(0))

    def score(mask, u):
        debit = sum(pairs(ray, mask, base.__getitem__) for ray in low)
        def raw(v, i):
            return base[i] * 2 if (i*i + i*u + v) % 5 < 3 else F(0)
        mean = sum(pairs(ray, mask, lambda i: raw(v, i))
                   for ray in high for v in slopes) / len(slopes)
        return debit, mean

    full = (1 << len(base)) - 1
    reference = [score(full, u) for u in outer]
    cut = min(map(sum, reference))
    old = sum(sum(v) > cut for v in reference)
    assert 0 < old < len(outer)
    for mask in range(full + 1):
        tests = [score(mask, u) for u in outer]
        assert all(a <= c and b <= d for (a,b),(c,d) in zip(tests, reference))
        assert sum(a+b > cut for a,b in tests) <= old
    print("PASS 512 support restrictions, 6 outer samples and 5 slopes")


if __name__ == "__main__":
    fixed_scales()
    weighted()
    restrictions()
