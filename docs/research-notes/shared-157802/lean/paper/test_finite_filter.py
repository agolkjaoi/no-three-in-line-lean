"""Exact finite pivot and direction checks for FINITE_FILTER.md.

All residuals below are integer ticks. The test sizes were chosen for
exhaustion of small laws. They are not board-size thresholds.
"""

from collections import Counter
from itertools import product
from math import gcd

M = 31
B = 2 * (2 + 1) ** 3 + 1
G = M * B
P = {1: 3, 2: 5}
A = {1: 2, 2: 1}  # half-width in normalized mesh steps
W = {c: B * A[c] * p for c, p in P.items()}
assert all(2*w < G for w in W.values())


def phi(p, x):
    return B * p * ((x * pow(p, -1, M)) % M)


def dot(x, y):
    return sum(a*b for a, b in zip(x, y))


def form(c, z):
    x, y = z
    return (x*x + y*y if c == 1 else x*x - 2*y*y) % P[c]


def signed(p, t):
    return (t + (G*p)//2) % (G*p) - (G*p)//2


def passed(c, t):
    return -W[c] <= signed(P[c], t) < W[c]


def residual(c, z, u, j, v, theta):
    return (u + G*j + phi(P[c], dot(z, v) - c*theta)
            - c*c*M - G*form(c, z))


def pivot():
    n_pass = 0
    for p in P.values():
        for x in range(M):
            assert phi(p, x) % G == B*x
            for y in range(M):
                assert (phi(p, x+y)-phi(p, x)-phi(p, y)) % (p*G) == 0
    for c0 in P:
        other = 3 - c0
        z = (2, 1)
        for v, theta in [((0, 0), 0), ((7, 4), 21), ((14, 30), 5)]:
            seen = set()
            for u, j0 in product(range(G), range(P[c0])):
                s = signed(P[c0], residual(c0, z, u, j0, v, theta))
                if not passed(c0, s):
                    continue
                for j1 in range(P[other]):
                    js = {c0: j0, other: j1}
                    off = (u + G*j1 + phi(P[other], dot(z, v)-c0*theta)
                           - c0*c0*M - G*form(other, z) - s)
                    assert off % G == 0
                    xi = {c0: 0, other: (off // G) % P[other]}
                    key = (s, xi[other])
                    assert key not in seen
                    seen.add(key)
                    n_pass += 1
                    for c in P:
                        for d in ((0, 0), (1, -1), (-2, 4)):
                            zz = (z[0]+d[0], z[1]+d[1])
                            t = residual(c, zz, u, js[c], v, theta)
                            centered = (s + G*xi[c] + (c0*c0-c*c)*M
                                        + phi(P[c], dot(d, v)+(c0-c)*theta)
                                        - G*(form(c, zz)-form(c, z)))
                            assert (centered - t) % (G*P[c]) == 0
            assert seen == set(product(range(-W[c0], W[c0]), range(P[other])))
    print("Pivot bijections for two labels. Passing intercept tuples", n_pass)


def slopes():
    def support(mod):
        return {(x, (x+3*y) % mod) for x, y in product(range(mod), repeat=2)}
    assert len(support(M)) == M*M
    assert len(support(3*M)) == 3*M*M
    count = 0
    for c in P:
        p = P[c]
        # Independent shifts including exact left and right endpoints.
        for r, g in product([0, 1, -1, W[c], -W[c]], [-5, -1, 2, 3]):
            assert sum(passed(c, r+phi(p, g*x)) for x in range(M)) == 2*A[c]
        for x, y in product(range(p), repeat=2):
            assert bool(form(c, (x, y))) == bool(x or y)
        for t in [-W[c], W[c]-1, W[c], -W[c]-1]:
            assert passed(c, t) == (-W[c] <= t < W[c])
        # Check the translated-grid necessity in the four-point bound.
        shifts = {(-g*ell*M*B) % (p*B) for g, ell in product([1, 2], range(p))}
        assert len(shifts) == p
        for ell, g, r in product(range(p), (1, p), (-2, 1, 3)):
            grid = {(phi(p, g*x)-g*ell*G) % (p*G) for x in range(M)}
            assert len(grid) == M
            assert len({z % (B*p) for z in grid}) == 1
            assert sum(passed(c, r*z-1) for z in grid) == 2*A[c]
            count += 1
    print("Translated meshes", count, "Direction pairs over F_31 and Z/93 checked")


def mixed():
    cases = special = 0
    for c0, cx, (i, b), g in product(
            [1, 2], [1, 2], [(-3, 5), (3, 5), (-5, 3), (-1, 1), (2, 3)], [1, 3, 5]):
        cy = 3-cx
        px, py = P[cx], P[cy]
        assert gcd(i, b) == 1
        k = b-i
        m = k*c0-b*cx+i*cy
        assert m*g % M
        tx = -W[c0] + M*(c0*c0-cx*cx) + G*(4*cx-i*i)
        ty = -W[c0] + M*(c0*c0-cy*cy) + G*(3*cy-b*b)
        nt = 0
        images = Counter()
        for d, phase in product(range(M), repeat=2):
            x = phi(px, g*i*d+(c0-cx)*phase)
            y = phi(py, g*b*d+(c0-cy)*phase)
            images[x, y] += 1
            nt += int(passed(cx, x+tx) and passed(cy, y+ty))
            assert (b*(tx+x)-i*(ty+y) -
                    (k*(-W[c0])+M*(k*c0*c0-b*cx*cx+i*cy*cy)+B*m*phase)) % G == 0
            u = (g*d*pow(px*py, -1, M)) % M
            assert (x-phi(px, (c0-cx)*phase)-B*px*py*i*u) % (G*px) == 0
            assert (y-phi(py, (c0-cy)*phase)-B*px*py*b*u) % (G*py) == 0
        assert len(images) == M*M and nt == 4*A[cx]*A[cy]
        special += int(i % px == 0 or b % py == 0)
        cases += 1
    assert special > 0
    print("Mixed full laws", cases, "including divisibility exceptions", special)


def shared():
    triples = zeros = 0
    for c in P:
        p = P[c]
        for i, b in [(-1, 1), (1, 2), (-2, 3), (-1, 3)]:
            k = b-i
            for g, ell, value in product([1, 2, p], range(p), range(1, p)):
                sigma = (g*g*value) % p
                for s, slope in product([-W[c], 0, W[c]-1], range(M)):
                    def tick(a):
                        return s + phi(p, g*a*slope) - G*(ell*g*a + value*(g*a)**2)
                    x, y = tick(i), tick(b)
                    assert (b*x-i*y-k*s-i*b*k*sigma*G) % (G*p) == 0
                    if (g*i*b*k) % p and (b+abs(i)+k)*W[c] < G:
                        assert not (passed(c, x) and passed(c, y))
                        zeros += 1
                    triples += 1
    assert 0 < zeros < triples
    print("Shared residual pairs", triples, "strict exclusions", zeros)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required.")
    pivot()
    slopes()
    mixed()
    shared()
