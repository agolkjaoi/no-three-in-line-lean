"""Small exact checks for the integer mesh bound and the high-line difference test.

Run python -E -B -S test_ticks.py. All comparisons use integers or rationals.
"""

from fractions import Fraction as Q
from itertools import combinations, product
from math import gcd


def rectangles(N, r, s, H):
    """Count ordered pairs by difference, retaining all period multiplicities."""
    inner, xstrip, ystrip = ([0] * N for _ in range(3))
    for x in range(-r-H, r+H):
        for y in range(-s-H, s+H):
            if not -r <= x < r:
                target = xstrip
            elif not -s <= y < s:
                target = ystrip
            else:
                target = inner
            target[(x-y) % N] += 1
    assert sum(inner) == 4*r*s
    assert N * max(xstrip) <= 2*H * (N + 2*(s+H))
    assert N * max(ystrip) <= 2*H * (N + 2*r)
    return inner, [sum(row) for row in zip(inner, xstrip, ystrip)]


def hits(M, coefficient, shift, width):
    """Evaluate the unscaled half-open test directly, before multiplying by ticks."""
    result = {}
    for j in range(M):
        phase = Q(coefficient*j, M) + shift
        residual = (phase + width) % 1 - width
        if residual < width:
            result[j] = residual
    return result


def check_mesh():
    cases = fractional = endpoints = 0
    for M, N in [(1, 3), (2, 4), (3, 9), (4, 8), (7, 7), (11, 22), (29, 29)]:
        for i, b in product((-3, -2, -1, 1, 2, 3), (1, 2, 3)):
            if gcd(i, b) != 1:
                continue
            H = abs(i)*b*(N//M)
            R, S = (N*b-1)//2, (N*abs(i)-1)//2
            radii = {(1, 1), (1, S), (R, 1), (R, S)}
            if M > 2:
                radii.add((b*(N//M), abs(i)*(N//M)))  # t = u = 1/M
            for r, s in sorted(radii):
                t, u = Q(r, N*b), Q(s, N*abs(i))
                inner, enlarged = rectangles(N, r, s, H)
                # Only NbA and NiB must be integral. Include both window endpoints.
                left = {Q(a, N*b) for a in (-r, r, -1, 0, 1, N*b+1)}
                right = {Q(c, N*abs(i)) for c in (-s, s, -1, 0, 1, -N*abs(i)-1)}
                xs = {A: hits(M, i, A, t) for A in left}
                ys = {B: hits(M, b, B, u) for B in right}
                for (A, x), (B, y) in product(xs.items(), ys.items()):
                    w = N*(b*A-i*B)
                    assert w.denominator == 1
                    k = int(w) % N
                    passed = x.keys() & y.keys()
                    image = set()
                    for j in passed:
                        X, Y = N*b*x[j], N*i*y[j]
                        assert X.denominator == Y.denominator == 1
                        for h in range(H):
                            a, c = int(X)+h, int(Y)+h
                            assert -r-H <= a < r+H and -s-H <= c < s+H
                            assert (a-c) % N == k
                            image.add((a, c))
                    C = len(passed)
                    assert C*H == len(image) <= enlarged[k]
                    kernel = Q(N*inner[k], 4*r*s)
                    error = (2 + Q(2*(r+s+H), N)) / (2*M*t*u)
                    assert C / (4*M*t*u) <= kernel + error
                    cases += 1
                    if (N*A).denominator > 1 and (N*B).denominator > 1:
                        fractional += 1
                        if i < 0 and A == -t and B == -u and 2*(r+s) < N:
                            assert C and not inner[k] and (-r+H-1, s+H-1) in image
                            endpoints += 1
    assert fractional and endpoints
    print(f"Integer mesh: {cases} cases, {fractional} with both shifts off the N-grid,"
          f" {endpoints} negative endpoint cases with zero kernel.")


def check_crowding():
    # The pivot is at offset zero. The slope variable is [D.V / p]_M.
    M, length = 43, 36
    away = distinct = 0
    for p, J in [(5, 4), (7, 3)]:
        for slope, sigma, shift in product(range(M), range(1, p), range(-J, J)):
            groups = [[] for _ in range(p)]
            for a in range(-length//2, length//2+1):
                tick = p*(shift+a*slope) - M*(sigma*a*a+a)
                if (tick+p*J) % (M*p) < 2*p*J:
                    groups[a % p].append(a)
            assert 0 in groups[0]
            bound = length//p
            hits2 = {j for j in range(-bound, bound+1)
                     if j and (j*p*slope+2*J) % M < 4*J}
            for group in groups:
                for a in group:
                    assert {(b-a)//p for b in group if b != a} <= hits2
            sizes = list(map(len, groups))
            for m in (1, 2):
                if sum(sizes) <= 4*m:
                    continue
                if max(sizes) > m:
                    assert bound >= m and len(hits2) >= m
                    away += sizes[0] <= m
                else:
                    triples = 6*sum(a*b*c for a, b, c in combinations(sizes[1:], 3))
                    assert triples >= 6*m**3
                    distinct += 1
    assert away and distinct
    print(f"High lines: {away} crowded only away from the pivot class,"
          f" {distinct} using distinct triples.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions to run these checks.")
    check_mesh()
    check_crowding()
