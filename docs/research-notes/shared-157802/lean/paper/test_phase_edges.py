"""Exact checks for LARGE_COEFFICIENTS.md. Run python -B -S test_phase_edges.py."""

from collections import Counter
from fractions import Fraction as Q
from itertools import combinations, product
from math import ceil, factorial, floor, gcd, prod

from check_quadratic import DEFAULT, LABEL, ROLES, read_widths, scaled_discount


def circle_density(widths, x):
    """Periodized density via inclusion-exclusion for a sum of uniforms."""
    n, radius, total = len(widths), sum(widths), Q(0)
    shifts = [(sum(e * w for e, w in zip(signs, widths)), prod(signs))
              for signs in product((1, -1), repeat=n)]
    for j in range(ceil(x - radius), floor(x + radius) + 1):
        total += sum(c * max(Q(0), x - j + t) ** (n - 1) for t, c in shifts)
    return total / (factorial(n - 1) * prod(2 * w for w in widths))


def strips(m, k, r, w, R):
    """Each unwrapped interval in theta has affine endpoints in s."""
    low, high = min(0, m) + r - k * R, max(0, m) + r + k * R
    for j in range(ceil(low - w), floor(high + w) + 1):
        a, b = sorted(((j - w - r) / m, (j + w - r) / m))
        yield (Q(-k, m), a), (Q(-k, m), b)


def pair_area(x, y, R):
    """Integrate strip intersection length exactly between endpoint crossings."""
    lines = [*x, *y, (Q(0), Q(0)), (Q(0), Q(1))]
    cuts = {-R, R}
    for (a, b), (c, d) in combinations(lines, 2):
        if a != c and -R < (s := (d - b) / (a - c)) < R:
            cuts.add(s)
    cuts = sorted(cuts)
    total = Q(0)
    for u, v in zip(cuts, cuts[1:]):
        z = [a * (u + v) / 2 + b for a, b in lines]
        total += (v - u) * max(0, min(z[1::2]) - max(z[::2]))
    return total


def check_projection():
    counts = Counter()
    for m, n, k, j in [(6, 4, 3, 2), (-6, -4, 3, 2), (6, 4, 2, 1),
                       (-4, 6, 2, 1), (1, -1, 2, 1), (-2, -2, 1, 2)]:
        d = gcd(m, n)
        a, c = m // d, n // d
        t = c*k - a*j
        for W, V in [(Q(1, 9), Q(1, 7)), (Q(1, 2), Q(3, 2)), (Q(5, 4), Q(3, 8))]:
            for R in (Q(1, 11), Q(2, 5)):
                for r, b in [(Q(0), Q(0)), (Q(-1, 3), Q(4, 7))]:
                    direct = sum(pair_area(x, y, R)
                                 for x in strips(m, k, r, W, R)
                                 for y in strips(n, j, b, V, R)) / (8 * R * W * V)
                    widths = [abs(c)*W, abs(a)*V]
                    if t:
                        widths.append(abs(t)*R)
                    assert direct == circle_density(widths, c*r - a*b)
                    assert abs(direct - 1) <= 1 / (2 * max(widths))
                    counts["t nonzero" if t else "t zero"] += 1
    return dict(counts)


def check_lattice():
    samples = 0
    for W, h, M in product((Q(1, 18), Q(1, 2), Q(7, 4)),
                           (Q(1, 20), Q(1, 3), Q(3, 2), Q(3)), (1, 4, 11)):
        T = (M - 1) * h
        cuts = sorted({Q(0), Q(1)} | {(u - j*h) % 1 for u in (W, -W) for j in range(M)})
        for y in cuts + [(u+v)/2 for u, v in zip(cuts, cuts[1:])]:
            raw = sum(floor(y+j*h+W) - ceil(y+j*h-W) + 1 for j in range(M))
            assert abs(raw/(2*W) - M) <= 1 + 1/h + (T + 2*W + 1)/(2*W)
            samples += 1
    return samples


def check_exponents():
    w, counts = read_widths(DEFAULT), Counter()
    for v, x, y in product(ROLES, repeat=3):
        d, u, f = min(w[x], w[y]), w[v], scaled_discount(w, v, x, y)
        if LABEL[v] == LABEL[x] == LABEL[y]:
            assert f == 6 * min(d, u) and 2*w[x] <= 3*u
            if u < d:
                assert w[y] > u and 2*u >= w[x]
            counts["direct lattice" if u < d else "pointwise"] += 1
        elif f == 3*d:
            counts["one phase"] += 1
        else:
            assert LABEL[x] != LABEL[y] and 2*d <= f < 3*d and 3*u <= f
            assert f == 2*d or f == 3*u
            counts["two phases"] += 1
    assert len(counts) == 4 and sum(counts.values()) == 9261
    return dict(counts)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Enable assertions to run the checks.")
    print("Projected integrals", check_projection())
    print("Lattice samples", check_lattice())
    print("Width triples", check_exponents())
