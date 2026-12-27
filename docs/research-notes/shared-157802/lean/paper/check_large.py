"""Exact rational spot checks for GENERAL_PHASES.md, standard library only.

For L1 and L2 we test the wider of the two interval kernels at arbitrary
shifts. Convolution with the other kernel averages these shifted cases.
For L4 through L6 we also test the full convolution and varying widths.
"""

from fractions import Fraction as Q
from math import ceil, floor, gcd
from check_circle import direct, kernel, overlap


def clip(poly, coord, bound, side):
    """Clip a rational polygon against side * (x[coord] - bound) >= 0."""
    out = []
    for x, y in zip(poly, poly[1:] + poly[:1]):
        a, b = side * (x[coord] - bound), side * (y[coord] - bound)
        if a >= 0:
            out.append(x)
        if (a >= 0) != (b >= 0):
            out.append(tuple((a * v - b * u) / (a - b) for u, v in zip(x, y)))
    return out


def slabs(poly, coord, width):
    coords = [v[coord] for v in poly]
    for z in range(ceil(min(coords) - width), floor(max(coords) + width) + 1):
        part = clip(poly, coord, z - width, 1)
        part = clip(part, coord, z + width, -1)
        if part:
            yield part


def area(poly):
    return abs(sum(x * v - y * u
                   for (x, y), (u, v) in zip(poly, poly[1:] + poly[:1]))) / 2


def phase_checks():
    one = two = 0
    for m, k, u, j in [(2, 3, 4, 5), (-3, 1, 6, 5), (1, 3, 1, 2),
                       (-4, 2, -2, 3), (5, 5, -3, 1), (6, 3, 4, 2)]:
        d = gcd(abs(m), abs(u))
        det = abs(m * j - u * k)
        for t, r in [(Q(1, 12), Q(1, 20)), (Q(2, 3), Q(1, 4)), (Q(5, 4), Q(7, 6))]:
            for a, b in [(Q(0), Q(0)), (Q(-1, 7), Q(1, 5))]:
                value = direct((t, m, a), (r, u, b))
                assert abs(value - 1) <= d / (2 * max(abs(m) * r, abs(u) * t))
                one += 1
                if not det:
                    continue
                for R in (Q(1, 13), Q(3, 8)):
                    # Directly intersect the unwrapped parallelogram with
                    # every pair of strips. Periodic overlaps count twice.
                    poly = [(m * x + k * s + a, u * x + j * s + b)
                            for x, s in [(0, -R), (1, -R), (1, R), (0, R)]]
                    assert area(poly) == 2 * R * det
                    total = sum(area(box) for strip in slabs(poly, 0, t)
                                for box in slabs(strip, 1, r))
                    value = total / (area(poly) * 4 * t * r)
                    assert abs(value - 1) <= d / (2 * det * R)
                    two += 1
    return one, two


def denominator_bound(q, R, N):
    """Integrate the union bound on the reciprocal denominator off the short window."""
    lower, upper = Q(1, N), q * R
    total = Q(0)
    for h in range(1, N + 1):
        for a in range(1, floor(h * upper + lower) + 1):
            left, right = (a - lower) / h, (a + lower) / h
            total += max(0, min(upper, right) - max(lower, left)) / (upper * h)
    assert total <= 4 * sum(Q(1, h) for h in range(1, N + 1)) / N
    return total


def abs_integral(terms, left, right):
    """Exact integral of |sum(D_i(k_i s) - 1)| from all affine breakpoints."""
    cuts = {left, right}
    for A, C, k in terms:
        for t in (A + C, A - C, C - A, -A - C):
            for j in range(ceil(k * left - t), floor(k * right - t) + 1):
                cuts.add((j + t) / k)
    values = [(s, sum(overlap(A, C, k * s) - 1 for A, C, k in terms))
              for s in sorted(cuts)]
    total = Q(0)
    for (x, a), (y, b) in zip(values, values[1:]):
        if a * b < 0:
            total += (y - x) * (a * a + b * b) / (2 * abs(a - b))
        else:
            total += (y - x) * (abs(a) + abs(b)) / 2
    return total


def rotation_checks():
    rotations = progressions = 0
    for b, start, q, N, R in [(17, 3, 1, 7, Q(1, 4)), (19, -19, 2, 9, Q(1, 5)),
                              (23, 7, 5, 11, Q(1, 89)), (25, -24, 3, 12, Q(1, 3))]:
        I = list(range(start, b if start > 0 else -2, q))
        M = len(I)
        delta = min(R, Q(1, q * N))
        reciprocal = denominator_bound(q, R, N)
        for a, c in [(Q(1, 12), Q(1, 8)), (Q(3, 4), Q(5, 3))]:
            for s in (Q(0), R, -R / 2, delta, Q(1, 2 * q), Q(1, 3 * q)):
                h = next(h for h in range(1, N + 1)
                         if abs(h * q * s - round(h * q * s)) <= Q(1, N))
                for fun, width in [(lambda x: kernel(a, x), a),
                                   (lambda x: overlap(a, c, x), max(a, c))]:
                    error = abs(sum(fun((b - i) * s) - 1 for i in I))
                    # Bound the full blocks by 2/W each, then complete the remainder.
                    assert error <= 2 * Q(M, h) / width + N + 2 / width
                    rotations += 1

            terms = [(a, c * abs(i) / b, b - i) for i in I]
            # Even kernels let us integrate the positive half only.
            short = abs_integral(terms, Q(0), delta) / R
            assert short <= 2 * M * delta / R + sum(1 / (2 * k * R) for _, _, k in terms)
            rho, pieces, lo, hi = Q(1, 3), 0, None, None
            for _, w, _ in terms:
                if lo is None or max(w, hi) > (1 + rho) * min(w, lo):
                    lo = hi = w
                    pieces += 1
                else:
                    lo, hi = min(lo, w), max(hi, w)
            W = min(max(x, y) for x, y, _ in terms)
            tail = abs_integral(terms, delta, R) / R
            assert tail <= rho * M + (1 + rho) * (
                2 * M * reciprocal / W + pieces * (N + 2 / W))
            progressions += 1
    return rotations, progressions


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so that all assertions are active.")
    one, two = phase_checks()
    rotations, progressions = rotation_checks()
    print(dict(one_phase=one, two_phase=two, rotations=rotations, progressions=progressions))
