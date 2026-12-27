"""Exact small examples for the simultaneous shift in PROOF.md, Part D5.

Run with python -B -S test_shift.py. All phases and radii use ticks of
size 1/M. The lattice coordinates themselves use the normalization rho.
"""

from fractions import Fraction
from math import ceil, factorial, gcd


M = 347
PX, PY = 49, 7
RHO = 2
D = 2
Q = factorial(D)
A = 7
E = ceil(2 * Q * A)
B = 60
L = 2


def overlap(a, c, w):
    """Return the summed overlap length in ticks. D_{a/M,c/M} = M*length/(4ac)."""
    length = 0
    for j in range((w - a - c + M - 1) // M, (w + a + c) // M + 1):
        center = w - j * M
        length += max(0, min(a, center + c) - max(-a, center - c))
    return length


def common_shifts():
    # Store (b, i, j) for (b, i, (b*PX - i*PY - j*M)/RHO).
    basis = ((7, 0, 1), (1, 7, 0), (0, 1, 0))
    for b, i, j in basis:
        assert max(abs(b), abs(i), abs(Fraction(b * PX - i * PY - j * M, RHO))) <= A
    # The integer columns have determinant one. Coefficients (1,-7,49)
    # give (0,0,1) in integer coordinates, hence height -M/RHO.
    weights = (1, -7, 49)
    assert tuple(sum(w * x for w, x in zip(weights, col))
                 for col in zip(*basis)) == (0, 0, 1)
    shifts = []
    for k in range(M):
        # Solve in Q times the three vectors for target (0,0,-k/RHO).
        coeff = [round(Fraction(k * w, M * Q)) for w in weights]
        u, v, j = (Q * sum(c * x for c, x in zip(coeff, col))
                   for col in zip(*basis))
        assert u % Q == v % Q == 0 and max(abs(u), abs(v)) <= E
        assert abs(u * PX - v * PY - j * M + k) <= E * RHO
        shifts.append((u, v))
    assert len(set(shifts)) > 1
    return shifts


def check_case(sign, rx, ry, shifts):
    assert max(rx, ry) == RHO and E < B // L
    box = {(b, sign * i) for b in range(B, B + 6) for i in range(36, 42)}
    assert all(b <= L * abs(i) and abs(i) < b for b, i in box)
    primitive = {(b, i) for b, i in box if gcd(b, i) == 1}
    kept = {(b, i) for b, i in box if gcd(b, i, Q) == 1}
    assert primitive < kept < box
    assert all(gcd(b, i) > D for b, i in kept - primitive)

    # This phase-independent superset is the union of all translated images.
    targets = set()
    strict = lost_primitivity = False
    for k, (u, v) in enumerate(shifts):
        image = {(b + u, i + v) for b, i in kept}
        assert len(image) == len(kept)
        targets.update(image)
        for b, i in kept:
            bp, ip = b + u, i + v
            assert bp > 0 and sign * ip > 0 and gcd(bp, ip, Q) == 1
            if (b, i) in primitive and gcd(bp, ip) > 1:
                lost_primitivity = True
            a, c = b * rx, abs(i) * ry
            ap, cp = (bp + 2 * E) * rx, (abs(ip) + 2 * E) * ry
            old = overlap(a, c, b * PX - i * PY)
            new = overlap(ap, cp, bp * PX - ip * PY + k)
            # Inclusion of the old overlap and the uniform normalization bound.
            assert old <= new
            assert ap * cp * B**2 <= a * c * (B + 3 * E * L)**2
            # Require an instance where omitting the normalization cost fails.
            if ((b, i) in primitive and (u, v) != (0, 0) and 0 < old < new
                    and old * ap * cp > new * a * c):
                strict = True
    assert strict and lost_primitivity

    # With widths fixed at the target, averaging the normalized overlap
    # over the entire phase grid gives exactly one, even across a period.
    for bp, ip in targets:
        a, c = (bp + 2 * E) * rx, (abs(ip) + 2 * E) * ry
        assert sum(overlap(a, c, bp * PX - ip * PY + k)
                   for k in range(M)) == 4 * a * c
    return len(kept) * M, len(targets)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required. Remove Python optimization flags.")
    shifts = common_shifts()
    cases = [check_case(sign, rx, ry, shifts)
             for sign in (1, -1) for rx, ry in ((2, 1), (1, 2))]
    terms, means = map(sum, zip(*cases))
    print(f"Both signs and radius orders passed. {terms} comparisons, {means} exact grid means.")
