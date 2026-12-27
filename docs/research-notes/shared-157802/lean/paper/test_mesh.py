"""Exact checks for MESH.md. Standard library only. No angular replay."""

from fractions import Fraction as F
from math import comb, gcd


def rational_cutoff():
    # Coefficients after multiplication by 30 k^5 (k+1)^5.
    poly = [0] * 11

    def add(c, a, b):
        for i in range(b + 1):
            poly[a+i] += c * comb(b, i)

    add(30, 3, 5)
    for j, c in [(1, 30), (2, 15), (3, 5), (5, -1)]:
        add(-c, 5-j, 5)
        add(c, 5, 5-j)
    assert poly == [1, 5, 5] + [0] * 8

    def R(k):
        return F(1, k) + F(1, 2*k**2) + F(1, 6*k**3) - F(1, 30*k**5)

    K = 10**15
    p0 = F(314159265358979, 10**14)
    lower = sum(F(1, k*k) for k in range(1, 80)) + R(80) - R(K+1)
    assert lower - p0**2/6 > F(1, 10**15)
    print("Polynomial identity and 79-term rational lower bound verified")


def primitive_lift():
    def value(j, h):
        # Both a jump and a singleton aligned with some of the slope meshes.
        return F(1 + (2*j >= h) + 7*(3*j == h), h*h)

    for X, K in [(1, 2), (2, 1), (7, 5), (23, 6)]:
        primitive = [(j, h) for h in range(1, X+1) for j in range(1, h)
                     if gcd(j, h) == 1]
        lifted = {(k*j, k*h) for j, h in primitive for k in range(1, K+1)}
        assert len(lifted) == len(primitive)*K
        S = sum(F(1, k*k) for k in range(1, K+1))
        total = sum(value(j, h) for h in range(1, K*X+1) for j in range(1, h))
        assert S * sum(value(*p) for p in primitive) == sum(
            value(*p) for p in lifted) <= total
    print("Primitive lifts checked at four cutoff pairs")


def bin_sums():
    cuts = [F(0), F(1, 9), F(1, 2), F(501, 1000), F(1)]
    for n in range(1, 101):
        for l, r in zip(cuts, cuts[1:]):
            radii = [(t-l)/(r-l) for j in range(1, n)
                     if l < (t := F(j, n)) < r]
            for d in range(3):
                error = sum(s**d for s in radii) - n*(r-l)/(d+1)
                assert abs(error) <= 1
    print("Constant, linear and quadratic sums checked on 400 open bins")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required.")
    rational_cutoff()
    primitive_lift()
    bin_sums()
