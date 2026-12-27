"""Exact rational examples for CIRCLE.md. Requires only the standard library."""

from fractions import Fraction as Q
from math import ceil, floor, gcd


def kernel(t, u):
    """Closed-interval periodization, including possible endpoint ties."""
    assert t > 0
    return Q(floor(u + t) - ceil(u - t) + 1) / (2 * t)


def overlap(a, c, w):
    """Periodize the real density of a sum via lengths of intersections."""
    total = Q(0)
    for m in range(ceil(w - a - c), floor(w + a + c) + 1):
        x = w - m
        total += max(Q(0), min(a, x + c) - max(-a, x - c))
    return total / (4 * a * c)


def direct(first, second):
    """Integrate two affine tests by partition at every jump, without (A) or (B)."""
    cuts = {Q(0), Q(1)}
    for t, slope, shift in (first, second):
        assert slope != 0
        lo, hi = sorted((shift, shift + slope))
        for side in (t, -t):
            for m in range(ceil(lo - side), floor(hi - side) + 1):
                cuts.add((m + side - shift) / slope)
    cuts = sorted(cuts)
    total = Q(0)
    for x, y in zip(cuts, cuts[1:]):
        term = y - x
        for t, slope, shift in (first, second):
            term *= kernel(t, slope * ((x + y) / 2) + shift)
        total += term
    return total


def eq(x, y):
    if x != y:
        raise AssertionError((x, y))


def examples():
    cases = dict(A=0, B=0, C=0, different=0, shared=0, average=0, discard=0)
    widths = (Q(1, 12), Q(1, 4), Q(1, 2), Q(7, 6))
    shifts = (Q(0), Q(1, 4), Q(-7, 6), Q(2))
    for d in (1, 2, 3, 5, 8):
        for t in widths:
            for u in (*shifts, t * d, -t * d):
                eq(sum(kernel(t, (u + j) / d) for j in range(d)) / d,
                   kernel(d * t, u))
                assert abs(kernel(t, u) - 1) <= 1 / (2 * t)
                cases["A"] += 1
            for r in widths:
                for w in shifts:
                    eq(sum(overlap(t / d, r / d, (w + a) / d)
                           for a in range(d)) / d, overlap(t, r, w))
                    cases["C"] += 1

    pairs = [(i, b) for b in range(1, 7) for i in range(-b, b)
             if i and gcd(abs(i), b) == 1]
    for i, b in pairs:
        for t in widths:
            for r in widths:
                for A, B in zip(shifts, shifts[::-1]):
                    val = direct((t, i, A), (r, b, B))
                    eq(val, overlap(b * t, abs(i) * r, b * A - i * B))
                    assert abs(val - 1) <= 1 / (2 * max(b * t, abs(i) * r))
                    cases["B"] += 1

    # Integrate D dot V over a complete period of length px * py.
    # Integer shifts Qx and Qy can be unrelated.
    px, py = 3, 5
    W, tx, ty, Qx, Qy = Q(8, 13), Q(7, 11), Q(-3, 5), 2, 4
    for g in (1, 2, px, py, px * py):
        for i, b in pairs:
            if i % px == 0 or b % py == 0:
                continue
            if g >= px and b > 2:
                continue
            for x, y in ((Q(1, 4), Q(1, 15)), (Q(3, 8), Q(2, 7))):
                val = direct((x / px, g * i * py, (W - tx - Qx) / px),
                             (y / py, g * b * px, (W - ty - Qy) / py))
                eq(val, overlap(b * x, abs(i) * y,
                                (b - i) * W - b * tx + i * ty))
                cases["different"] += 1

    # Integrate the original two quadratic residuals before eliminating
    # the common slope. The variable of integration is uniform modulo one.
    for p in (3, 5, 7):
        for i, b in pairs:
            g, linear, k = 2, 3, b - i
            for x, y, rv in ((Q(1, 20), Q(1, 24), Q(1, 16)),
                             (Q(1, 4), Q(2, 7), Q(3, 10))):
                H = -rv + 2 * p
                total = Q(0)
                for form in range(p):
                    sigma = (g * g * form) % p

                    def test(j, width):
                        a = g * j
                        return width / p, a, (H - a * linear - a * a * form) / p

                    val = direct(test(i, x), test(b, y))
                    eq(val, overlap(b * x / p, abs(i) * y / p,
                                    (k * H + i * b * k * sigma) / p))
                    assert 0 <= val <= 1 + p / (2 * b * x)
                    total += val
                    cases["shared"] += 1
                    if i * b * k * sigma % p and b * x + abs(i) * y + k * rv < 1:
                        eq(val, 0)
                        cases["discard"] += 1
                if i * b * k % p:
                    eq(total / p, overlap(b * x, abs(i) * y, k * H))
                    cases["average"] += 1

    # Equality in (8) can allow an isolated endpoint solution. Here the
    # phase H is -1/4, the slope is 7/2, sigma is 3, and p is 5.
    for j in (1, 2):
        residual = Q(-1, 4) + j * Q(7, 2) - j * j * 3
        assert kernel(Q(1, 20), residual / 5) > 0
    assert all(cases.values())
    return cases


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so that all assertions are active.")
    print(examples())
