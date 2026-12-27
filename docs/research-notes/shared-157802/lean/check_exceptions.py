"""Exact finite cross-checks for D4 in Atlas, ExceptionWeight and MeshCount.

These small examples test the counting formulas. They supply no asymptotic
estimates and do not check the numerical design.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import combinations, product
from math import gcd


def box(h):
    return ((x, y) for x, y in product(range(-h, h + 1), repeat=2) if x or y)


def direct(pivot, board):
    """Map unordered collinear pairs to the near point, far point and height."""
    pairs = {}
    x, y = pivot
    for u, v in combinations(board, 2):
        a, b = u[0] - x, u[1] - y
        c, d = v[0] - x, v[1] - y
        if a*d != b*c:
            continue
        # The distance in primitive steps is the gcd. The positive direction
        # has positive second coordinate, or points right if horizontal.
        g, h = gcd(a, b), gcd(c, d)
        front = g < h or (g == h and (d, c) > (0, 0))
        pairs[u, v] = (u, v, max(abs(a), abs(b)) // g) if front else (
            v, u, max(abs(c), abs(d)) // h)
    return pairs


def encoded(n, pivot, board):
    pairs = {}
    x, y = pivot
    for b in range(1, n + 1):
        for dx, dy in box(n // b):
            v = (x + b*dx, y + b*dy)
            if v not in board:
                continue
            for i in range(-b, b):
                if not i or gcd(i, b) != 1 or (i == -b and (dy, dx) < (0, 0)):
                    continue
                u = (x + i*dx, y + i*dy)
                if u not in board:
                    continue
                key = min(u, v), max(u, v)
                assert key not in pairs, (pivot, key, b, i, dx, dy)
                # W may contain a common factor. Strip it before the height test.
                height = max(abs(dx), abs(dy)) // gcd(dx, dy)
                pairs[key] = (u, v, height)
    return pairs


def supports(n, pivot, board):
    if n <= 3:
        for k in range(len(board) + 1):
            yield from map(set, combinations(board, k))
    else:
        yield set(board)
        yield {u for u in board if (u[0] + 2*u[1], u) < (pivot[0] + 2*pivot[1], pivot)}
        yield {u for u in board if (2*u[0] + u[1]) % 5 != 1 and u[::-1] > pivot[::-1]}


def grid():
    pivots = pairs = tests = 0
    for n in range(1, 8):
        square = list(product(range(n), repeat=2))
        for x in square:
            others = [v for v in square if v != x]
            ref = direct(x, others)
            codes = encoded(n, x, set(others))
            assert codes == ref, (n, x)
            pivots += 1
            pairs += len(ref)
            for earlier in supports(n, x, others):
                for cutoff in range(n + 1):
                    expected = {k for k, (_, _, h) in ref.items()
                                if h > cutoff and earlier.issuperset(k)}
                    actual = {k for k, (u, v, h) in codes.items()
                              if u in earlier and v in earlier and h > cutoff}
                    assert expected == actual
                    tests += 1
    print(f"PASS {pivots} pivots, {pairs} collinear pairs, {tests} support and height tests")


def prices():
    cases = slices = 0
    for n, p in product(range(1, 26), (2, 3, 5, 7, 11)):
        harm = sum(F(1, b) for b in range(1, n + 1))
        denom = tail = vector = bill = cost = total = 0
        for b in range(1, n + 1):
            # Full Valid box, including nonprimitive coefficients and both ties.
            valid = bad = 0
            for dx, dy in box(n // b):
                for i in range(-b, b):
                    if i:
                        valid += 1
                        if b % p == 0 or i % p == 0 or (b-i) % p == 0 or dx % p == dy % p == 0:
                            bad += 1
            d = b if b % p == 0 else 0
            t = F(b, p) if p <= 2*b else 0
            v = F(b, p*p)
            mult = 2*d + 6*t + 2*v
            assert valid <= 9*F(n, b)**2 * (2*b)
            assert bad <= 9*F(n, b)**2 * mult
            peak = 1 + F(p*p, b)
            price = peak / (b*b)
            assert bad * F(81, n*n) * peak <= 729 * mult * price
            denom += d*price
            tail += t*price
            vector += v*price
            bill += mult*price
            cost += bad * F(81, n*n) * peak
            total += valid * F(81, n*n)
            slices += 1
        assert denom <= harm/p + 2 and tail <= harm/p + 4 and vector <= harm/p + 2
        assert bill == 2*denom + 6*tail + 2*vector
        assert cost <= 729*bill <= 729*(10*harm/p + 32)
        assert total <= 1458*harm
        cases += 1
    print(f"PASS {slices} full exceptional slices and {cases} harmonic estimates")


def window(z, radius):
    """Half-open interval reduced modulo one in rational coordinates."""
    return (z + radius) % 1 < 2*radius


def two_labels():
    B, M, p, q = 3, 29, 3, 5
    G = B*M
    c, x, y = 8, 5, 1
    r, s = B*p*2, B*q*3
    t, u = F(r, G*p), F(s, G*q)
    w, v = F(3, 17), F(5, 19)
    wp, vq = w/(2*t), v/(2*u)
    ip, iq = pow(p, -1, M), pow(q, -1, M)
    means = noncoprime = kernels = 0
    for i, b in [(-1, 1), (1, 2), (-2, 3), (3, 4), (1, 5), (-3, 5)]:
        assert (b*(c-x) - i*(c-y)) % M != 0
        a, d = i*q, b*p
        R, S, H = b*r, abs(i)*s, B*abs(a)*d
        counts = Counter((j-k) % G for j in range(-R, R) for k in range(-S, S))
        for z in (-1, 0, 11, 54):
            X, Y = z + M*(c*c-x*x) - G, z + M*(c*c-y*y) + 2*G
            raw = average_kernel = 0
            for theta in range(M):
                hits = set()
                for slope in range(M):
                    left = X + B*p*((i*slope + (c-x)*theta)*ip % M)
                    right = Y + B*q*((b*slope + (c-y)*theta)*iq % M)
                    if (left+r) % (G*p) < 2*r and (right+s) % (G*q) < 2*s:
                        hits.add(slope)
                        raw += wp*vq
                # Reindex slope by p*q*j, then compare individual hits.
                U, V = X + B*p*((c-x)*theta*ip % M), Y + B*q*((c-y)*theta*iq % M)
                grid_hits = {p*q*j % M for j in range(M)
                             if window(F(a*j, M) + F(U, G*p), t)
                             and window(F(d*j, M) + F(V, G*q), u)}
                assert hits == grid_hits
                D = F(G * counts[(b*U-i*V) % G], 4*R*S)
                average_kernel += D/M
                if gcd(a, d) == 1:
                    error = (2 + 2*F(R+S+H, G))/(2*M*t*u)
                    assert F(len(hits), M)/(4*t*u) <= D + error
                    kernels += 1
            # Only the preceding pointwise bound requires coprime tilted slopes.
            assert raw/(M*M) == w*v and average_kernel == 1
            means += 1
            noncoprime += gcd(a, d) > 1
    assert 0 < noncoprime < means
    print(f"PASS {means} two-label raw and kernel means ({noncoprime} noncoprime), "
          f"{kernels} matched-grid inequalities")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without Python optimization flags.")
    grid()
    prices()
    two_labels()
