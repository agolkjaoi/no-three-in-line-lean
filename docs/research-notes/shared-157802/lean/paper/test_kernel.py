"""Exact rational checks for FINITE_KERNEL.md. Run python -B -S test_kernel.py."""

from collections import Counter
from fractions import Fraction as Q
from functools import lru_cache
from itertools import product
from math import ceil, floor, gcd


def lifts(t, x):
    """Integers m with -t <= x-m < t."""
    return range(floor(x - t) + 1, floor(x + t) + 1)


def kernel(t, x):
    return len(lifts(t, x)) / (2 * t)


def length(a, c, w):
    return max(Q(0), min(a, w + c) - max(-a, w - c))


@lru_cache(maxsize=4096)
def overlap(a, c, w):
    terms = range(ceil(w - a - c), floor(w + a + c) + 1)
    return sum((length(a, c, w - z) for z in terms), Q(0)) / (4 * a * c)


def translations(count):
    """Use a single partition for different widths, shifts and signs."""
    cases = [(Q(1, 8), Q(1, 3), Q(2, 7), 1),
             (Q(1, 9), Q(7, 5), Q(-1, 9), -1),
             (Q(4, 3), Q(1, 8), Q(0), -1),
             (Q(1, 2), Q(9, 4), Q(1, 2), 1),
             (Q(1, 8), Q(1, 8), Q(-1, 4), -1)]
    cuts = {Q(-1), Q(1)}
    for a, c, w, sign in cases:
        for z in range(ceil(w - a - c), floor(w + a + c) + 1):
            for end in (z - a, z + a):
                v = (end - w) / (sign * c)
                if -1 < v < 1:
                    cuts.add(v)
    cuts = sorted(cuts)
    rule = [((x + y) / 2, (y - x) / 2) for x, y in zip(cuts, cuts[1:])]
    assert sum(weight for _, weight in rule) == 1
    for a, c, w, sign in cases:
        total = sum(weight * kernel(a, w + sign * c * v) for v, weight in rule)
        assert total == overlap(a, c, w)
        count["T"] += 1


def rescaling(count):
    widths = (Q(1, 12), Q(1, 4), Q(1, 2), Q(7, 6))
    for p, a, c in product((1, 2, 3, 6), widths, widths):
        for w in (Q(-4, 5), Q(0), a, -a, a + c, c - a):
            assert sum(kernel(a / p, (w + j) / p) for j in range(p)) / p == kernel(a, w)
            value = overlap(a, c, w)
            assert sum(overlap(a / p, c / p, (w + j) / p)
                       for j in range(p)) / p == value
            assert value == overlap(c, a, -w)
            assert abs(value - 1) <= 1 / (2 * max(a, c))
            count["A+C"] += 1
    for a, c, m, R in product(widths[:2], widths, (-6, -1, 3, 4), (1, 6, 11)):
        n = R // gcd(m, R)
        for w in (-a, a):
            grid = [w + Q(m * j, R) for j in range(R)]
            assert sum(kernel(a, x) for x in grid) / R == kernel(n * a, n * w)
            assert sum(overlap(a, c, x) for x in grid) / R == overlap(n*a, n*c, n*w)
            count["A1"] += 1


def mesh_pairs(count):
    """Check discrepancies separately for each integer z, including ties."""
    pairs = [(i, b) for i in range(-4, 5) for b in range(1, 4)
             if i != 0 and gcd(i, b) == 1]
    widths = [(Q(1, 8), Q(1, 8)), (Q(1, 6), Q(2, 7)),
              (Q(1, 2), Q(5, 4)), (Q(7, 6), Q(1, 4))]
    for (i, b), (t, u), R in product(pairs, widths, (1, 6, 17)):
        a, c = b * t, abs(i) * u
        for A, B in ((-t, -u), (t, u), (-t, u), (Q(-3, 7), Q(5, 9))):
            w = b * A - i * B
            classes = Counter()
            for j in range(R):
                x, y = A + Q(i * j, R), B + Q(b * j, R)
                for m, ell in product(lifts(t, x), lifts(u, y)):
                    assert -t <= x - m < t and -u <= y - ell < u
                    classes[b * m - i * ell] += 1
            zs = range(ceil(w - a - c), floor(w + a + c) + 1)
            assert all(z in zs for z in classes)
            for z in zs:
                size = length(a, c, w - z)
                assert abs(classes[z] - size * R / (abs(i) * b)) <= 1
                if not size and classes[z]:
                    assert i < 0 and classes[z] == 1
                    count["singletons"] += 1
            value = sum(classes.values()) / (4 * R * t * u)
            assert abs(value - overlap(a, c, w)) <= (1 + 2*a + 2*c) / (4 * R * t * u)
            if (i, b, t, u, A, B) == (-1, 1, Q(1, 8), Q(1, 8), -t, -u):
                assert value == Q(16, R) and overlap(a, c, w) == 0
            count["B"] += 1


def progression(count):
    for W, h, d, M in product((Q(1, 11), Q(1, 2), Q(4, 3)),
                               (Q(1, 32), Q(2, 7), Q(3, 2)),
                               (-3, 1, 2), (1, 5, 12)):
        X = abs(d) * M * h / 2
        error = (1 + 2*W + 2*X) / (2 * W * M)
        for w in (W, -W, Q(-1, 5)):
            xs = [w + j * d * h for j in range(M)]
            for values in ([kernel(W, x) for x in xs],
                           [overlap(W, Q(1, 7), x) for x in xs]):
                assert abs(sum(values) / M - 1) <= 1 / (2 * max(W, X)) + error
                count["Q"] += 1
                for start in range(M + 1):
                    for stop in range(start, M + 1):
                        partial = sum(values[start:stop], Q(0)) / M
                        assert partial <= Q(stop - start, M) + 1 / (2*X) + error
                        count["Q1"] += 1


def phase_products(count):
    """Check products before centering and after subtracting one per factor."""
    frequencies = [(6, 4, 3, 2), (-6, -4, 3, 2), (-4, 6, 2, 1),
                   (1, -1, 2, 1), (-2, -2, 1, 2), (3, 3, 2, 2)]
    widths = [(Q(1, 9), Q(1, 7)), (Q(5, 4), Q(2, 5))]
    for (m, n, k, j), (W, T), (R, M, h) in product(
            frequencies, widths, ((6, 5, Q(1, 13)), (29, 13, Q(1, 32)))):
        repeated = (m, k) == (n, j)
        if repeated:
            T = W
        g = gcd(m, n)
        R0 = R // gcd(R, g)
        U, Y = abs(n) * W / g, abs(m) * T / g
        Z = max(U, Y)
        X = abs(m*j - n*k) * M * h / (2*g)
        bound = 1 / (2 * max(Z, X)) + (1 + 2*U + 2*Y) / (4 * R0 * W * T)
        if X:
            bound += (1 + 2*Z + 2*X) / (2 * Z * M)
        total = centered = Q(0)
        for a, b in product(range(R), range(M)):
            theta, s = Q(a, R), (b - Q(M, 2)) * h
            H = overlap(W, Q(1, 15), (m*theta + k*s - W) % 1)
            G = H if repeated else overlap(T, Q(1, 12), (n*theta + j*s + T) % 1)
            total += H * G
            centered += (H - 1) * (G - 1)
        assert abs(total / (R*M) - 1) <= bound
        assert abs(centered / (R*M)) <= bound + gcd(R, m)/(2*R*W) + gcd(R, n)/(2*R*T)
        count["P zero" if X == 0 else "P nonzero"] += 1


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions to run these checks.")
    checks = Counter()
    translations(checks)
    rescaling(checks)
    mesh_pairs(checks)
    progression(checks)
    phase_products(checks)
    assert checks["singletons"] and checks["P zero"] and checks["P nonzero"]
    print(dict(checks))
