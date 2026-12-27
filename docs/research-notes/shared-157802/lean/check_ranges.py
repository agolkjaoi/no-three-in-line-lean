"""Run python -E -B -S check_ranges.py for exact D5 sanity checks.

A synthetic grid tests the signed map from coefficient tiles to genuine
predecessor pairs, the main cost comparison and the budget identity.
Four full boards compare all earlier pairs at each selected pivot against
signed, triangularly clipped runs with small cutoffs for D5. The toy
cutoffs exercise the partition and need not satisfy the asymptotic bounds.
A separate arithmetic envelope checks Thin.small_sum and Middle.sum_fibers
on all 441 ordered role pairs. The last two constants use exact fractions.
These tests do not construct the large-n tiling, check the shift and sieve
hypotheses of Piece.Fits, or validate the numerical density table.
The role test reads the 21 widths in NTL157/Table.lean.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import combinations, product
from math import gcd


def height(w):
    return max(map(abs, w))


def direct(n, rays):
    """Pivot at the center, all other sites of these lines earlier."""
    center = n // 2
    codes = {}
    for r, (x, y) in enumerate(rays):
        assert gcd(x, y) == 1 and (y, x) > (0, 0)
        m = center // height((x, y))
        roles = {d: 2*r + (d < 0) for d in range(-m, m+1) if d}
        for i, b in combinations(roles, 2):
            if abs(i) > abs(b):
                i, b = b, i
            assert abs(i) < abs(b) or i == -b < 0
            g = gcd(i, b) * (1 if b > 0 else -1)
            c = b//g, i//g, (g*x, g*y)
            assert c not in codes
            codes[c] = roles[i], roles[b]
    return codes


def kernel(g, r, s, w):
    """Count x-y = w mod g by intersecting translated half-open intervals."""
    w %= g
    m = (r+s)//g + 1
    count = 0
    for j in range(-m, m+1):
        v = w + j*g
        count += max(0, min(r, v+s) - max(-r, v-s))
    return F(g*count, 4*r*s)


def by_residue(g, r, s, w):
    """Independently split each window into whole cycles and one remainder."""
    q, a = divmod(2*r, g)
    t, b = divmod(2*s, g)
    d = (w-s+r) % g
    overlap = max(0, min(a, d+b) - d) + min(a, max(0, d+b-g))
    return F(g*(q*t*g + q*b + t*a + overlap), 4*r*s)


def check_kernels():
    for g, r, s in product(range(1, 10), range(1, 8), range(1, 8)):
        hist = Counter((x-y) % g for x in range(-r, r) for y in range(-s, s))
        for w in range(-g, g+1):
            ref = F(g*hist[w % g], 4*r*s)
            assert kernel(g, r, s, w) == ref == by_residue(g, r, s, w)


def limits(t):
    # Vary J and the upper end B of the middle band with both roles.
    r, s = t
    return 1 + (r+2*s) % 3, 4 + (3*r+s) % 9


def bands(n, D, tags):
    short, middle, thin = set(), set(), set()
    for c, tau in tags.items():
        b, i, w = c
        assert 1 <= b <= n and -b <= i < b and i != 0
        assert 0 < height(w) <= n//b
        J, B = limits(tau)
        if b <= J:
            short.add(c)
        if J < b <= B:
            middle.add(c)
        if D*abs(i) <= n//height(w):
            thin.add(c)
    return short, middle, thin


def pieces(n, rays, D):
    """Build rectangles cut by the diagonal, without reading the pair list."""
    for r, v in enumerate(rays):
        for g in range(1, n//2//height(v)+1):
            for side, neg in product((1, -1), (False, True)):
                w = (side*g*v[0], side*g*v[1])
                far = 2*r + (side < 0)
                tau = far ^ neg, far
                low = limits(tau)[1] + 1
                N = n//height(w)
                small = N//D + 1
                # One enlarged negative tile includes the tie, a skipped
                # pair and omitted pairs. It still uses only actual codes.
                if w == (2, 0) and neg:
                    low = small = 1
                domain = [(b, i) for b in range(low, n//2//height(w)+1)
                          for i in range(small, b+1) if gcd(i, b) == 1]
                if domain:
                    yield w, neg, tau, N, domain


def check_tiling():
    n, D, M = 49, 8, 65537
    G = 2001*M
    rays = [(1, 0), (1, 1), (2, 1), (-1, 2)]
    labels = (1, 2, 3, 3, 1, 4, 2, 4)
    primes = (0, 3, 5, 7, 11)
    radii = [2001*primes[c]*(400+11*r) for r, c in enumerate(labels)]
    pivot_label = 9
    pivot_radius = 2001*13*401
    weights = [F(1+r, n) for r in range(len(labels))]
    tags = direct(n, rays)
    short, middle, thin = bands(n, D, tags)
    # In this example only the short cutoff triggers Skip.
    omitted = middle | thin
    main = tags.keys() - omitted
    assert short & main and middle & thin and middle - thin and thin - middle - short
    assert any(D*abs(i) == n//height(w) for _, i, w in thin)

    def weight(tau):
        r, s = tau
        return weights[r]*weights[s]

    def raw(c, z, theta):
        b, i, _ = c
        r, s = tags[c]
        u, x, y = pivot_label, labels[r], labels[s]
        freq = b*(u-x) - i*(u-y)
        if x == y:
            assert freq % M != 0
        phase = M*(b*(u*u-x*x)-i*(u*u-y*y)) + (b-i)*z + 2001*freq*theta
        return kernel(G, b*radii[r], abs(i)*radii[s], phase)

    tiles = list(pieces(n, rays, D))
    covered = set()
    eta, padding, budget = F(1, 257), F(0), F(0)
    for w, neg, tau, N, domain in tiles:
        for b, i in domain:
            c = b, -i if neg else i, w
            assert c not in covered and tags[c] == tau
            covered.add(c)
        padding += weight(tau)*eta*N*N
        budget += weight(tau)*(len(domain) + eta*N*N)
    assert main - short <= covered <= tags.keys()
    assert short & covered and omitted & covered
    assert (1, -1, (2, 0)) in covered
    assert any(i > 0 for _, i, _ in covered) and any(i < 0 for _, i, _ in covered)
    assert budget == sum(weight(tags[c]) for c in covered) + padding
    assert budget <= sum(map(weight, tags.values())) + padding

    draws = list(product((-pivot_radius, -1, 0, pivot_radius-1), (0, 17, M-1)))
    strict = wrong_sign = 0
    for z, theta in draws:
        left = sum(weight(tags[c])*raw(c, z, theta) for c in main - short)
        cost = F(0)
        for w, neg, (r, s), _, domain in tiles:
            # Shift.Piece.cost applies the sign to the second rule,
            # while the direct evaluation signs the index itself.
            def rule(j):
                label = labels[j]
                return M*(pivot_label**2-label**2) + z + 2001*(pivot_label-label)*theta

            X, Y = rule(r), rule(s)
            total = F(0)
            for b, i in domain:
                price = by_residue(G, b*radii[r], i*radii[s], b*X-i*(-Y if neg else Y))
                assert price == raw((b, -i if neg else i, w), z, theta)
                if neg:
                    wrong_sign += price != by_residue(G, b*radii[r], i*radii[s], b*X-i*Y)
                total += price
            cost += weight((r, s))*total
        assert left <= cost
        strict += left < cost
    assert strict and wrong_sign
    print(f"PASS {len(tags)} physical pairs, {len(tiles)} tiles, {len(covered)} tiled, "
          f"{len(draws)} draws, {wrong_sign} sign-sensitive prices")


def run_pairs(earlier, pivot, cutoff):
    """Enumerate all earlier pairs by line, then reduce their signed steps."""
    lines = {}
    for point in earlier:
        x, y = point[0] - pivot[0], point[1] - pivot[1]
        step = gcd(x, y) * (1 if (y, x) > (0, 0) else -1)
        direction = x//step, y//step
        if height(direction) > cutoff:
            lines.setdefault(direction, {})[step] = point
    pairs = {}
    for (x, y), line in lines.items():
        # At equal distance the positive step is the far point.
        for i, b in combinations(sorted(line, key=lambda j: (abs(j), j)), 2):
            g = gcd(i, b) * (1 if b > 0 else -1)
            c = b//g, i//g, (g*x, g*y)
            assert c not in pairs
            r, m = earlier[line[i]]
            s, v = earlier[line[b]]
            pairs[c] = (r, s), m*v, line[i], line[b]
    return pairs


def bands_on_ray(earlier, pivot, w, sign, L):
    """Maximal intervals of one role and mass. A missing site breaks a run."""
    bands = []
    expected = {}
    for k in range(1, L+1):
        point = (pivot[0]+sign*k*w[0], pivot[1]+sign*k*w[1])
        if point not in earlier:
            continue
        r, m = earlier[point]
        expected[k] = r, m
        if bands and bands[-1][1] == k-1 and bands[-1][2:] == (r, m):
            lo = bands.pop()[0]
        else:
            lo = k
        bands.append((lo, k, r, m))
    # Check Runs.Exact also at the steps removed by the cutoffs.
    restored = {k: (r, m) for lo, hi, r, m in bands for k in range(lo, hi+1)}
    assert restored == expected and len(restored) == sum(hi-lo+1 for lo, hi, _, _ in bands)
    return bands


def run_limits(tau):
    r, s = tau
    return 8 + (r+3*s) % 3, 7 + (2*r+s) % 8


def check_runs():
    # Full square boards. The rank is injective and makes gaps along rays.
    totals = Counter()
    signs = set()
    boards = [(49, (24, 26), 0, 7), (47, (6, 42), 1, 8),
              (48, (47, 0), 0, 6), (51, (20, 34), 1, 5)]
    for n, pivot, cutoff, D in boards:
        def rank(p):
            return (p[0]+2*p[1]) % 13, p

        earlier = {(x, y): ((x//5+3*(y//7)) % 21, F(1+(x//8+2*(y//4)) % 9, n))
                   for x, y in product(range(n), repeat=2) if rank((x, y)) < rank(pivot)}
        pairs = run_pairs(earlier, pivot, cutoff)
        short, omitted, long = set(), set(), set()
        for c, (tau, _, _, _) in pairs.items():
            b, i, w = c
            J, B = run_limits(tau)
            L = n//height(w)
            if b <= J:
                short.add(c)
            if J < b and (b <= B or D*abs(i) <= L):
                omitted.add(c)
            if J < b and B < b and L < D*abs(i):
                long.add(c)
            totals["thin_edge"] += b > max(J, B) and D*abs(i) == L
            totals["middle_edge"] += J < b == B
            totals["short_edge"] += b == J
        assert pairs.keys() == short | omitted | long
        assert len(pairs) == len(short) + len(omitted) + len(long)
        assert short and omitted and long
        # Use only the set of displacements from the reference enumeration.
        # Rebuild all tile members by reading the physical board at each step.
        tiled = {}
        multiplicity = Counter()
        u = 0
        for w in sorted({c[2] for c in pairs}):
            L = n//height(w)
            H = L//D + 1
            runs = {s: bands_on_ray(earlier, pivot, w, s, L) for s in (-1, 1)}
            u = max(u, len(runs[1]), len(runs[-1]))
            for sign in (-1, 1):
                for near, far in product(runs[sign], runs[1]):
                    tau = near[2], far[2]
                    J, B = run_limits(tau)
                    # Runs.rect uses two closed intervals and the diagonal.
                    denominators = range(max(H, max(J, B)+1, far[0]), min(L, far[1])+1)
                    magnitudes = range(max(H, near[0]), min(L, near[1])+1)
                    count = 0
                    for b, m in product(denominators, magnitudes):
                        if m > b or gcd(b, m) != 1:
                            continue
                        i = sign*m
                        c = b, i, w
                        assert c not in tiled
                        y = pivot[0]+i*w[0], pivot[1]+i*w[1]
                        z = pivot[0]+b*w[0], pivot[1]+b*w[1]
                        tiled[c] = tau, near[3]*far[3], y, z
                        signs.add(sign)
                        count += 1
                    if count:
                        multiplicity[w] += 1
                        totals["wide"] += count > 1
                        totals["scaled"] += gcd(*w) > 1
            assert multiplicity[w] <= (len(runs[1])+len(runs[-1]))*len(runs[1])
        assert tiled == {c: pairs[c] for c in long}
        # A primitive direction is generally shorter than a signed displacement.
        # Use the physical far point to recover it independently.
        paid = set()
        for c, (tau, weight, _, z) in pairs.items():
            _, B = run_limits(tau)
            delta = z[0]-pivot[0], z[1]-pivot[1]
            h = height(delta)//gcd(*delta)
            assert cutoff < h and height(c[2]) == h*gcd(*c[2])
            if h*(B+1) <= n:
                paid.add(c)
        assert tiled.keys() <= paid < pairs.keys()
        assert sum(v[1] for v in tiled.values()) <= sum(pairs[c][1] for c in paid)
        totals["paid"] += len(paid)
        assert max(multiplicity.values()) <= 2*u*u
        totals.update(tiles=sum(multiplicity.values()), short=len(short),
                      omitted=len(omitted), long=len(long))
    assert signs == {-1, 1}
    assert all(totals[k] for k in ("wide", "scaled", "thin_edge", "middle_edge", "short_edge"))
    print(f"PASS {len(boards)} run boards, {totals['tiles']} nonempty tiles, "
          f"{totals['long']} long, {totals['omitted']} omitted, {totals['short']} short, "
          f"{totals['paid']} within the role-dependent primitive cutoff")


def envelope(n):
    """Exceptional.Valid also permits nonprimitive steps and both tie directions."""
    roles = list(product(range(21), repeat=2))
    tags = {}
    for b in range(1, n+1):
        v = n//b
        j = 0
        for w in product(range(-v, v+1), repeat=2):
            if w == (0, 0):
                continue
            for i in range(-b, b):
                if i:
                    tags[b, i, w] = roles[j % len(roles)]
                    j += 1
    return tags


def dyadic(J, B):
    # Lean Nat.log 2 0 = 0.
    return 1 + max(0, (B//J).bit_length()-1)


def check_ranges():
    n = 32
    unit = F(81, n*n)
    tags = envelope(n)
    harmonic = sum(F(1, b) for b in range(1, n+1))
    for D in (1, 3, 8, n, n+1):
        _, middle, thin = bands(n, D, tags)
        counts = Counter(w for b, i, w in thin)
        shells = Counter(map(height, counts))
        assert all(size <= 8*h for h, size in shells.items())
        assert all(size*D <= 2*(n//height(w))**2 for w, size in counts.items())
        assert len(thin)*D <= 16*n*n*harmonic
        assert unit*len(thin) <= 1296*harmonic/D
        assert bool(thin) == (D <= n)

    counts = Counter(tags[c] for c in middle)
    assert len(counts) == 441
    rhs = 0
    for tau in product(range(21), repeat=2):
        J, B = limits(tau)
        bound = 1458*dyadic(J, B)
        assert unit*counts[tau] <= bound
        rhs += bound
    assert unit*len(middle) <= rhs
    assert rhs <= 441*1458*max(dyadic(*limits(t)) for t in counts)
    for J, B in product(range(1, n+1), range(2*n+1)):
        assert sum(F(1, b) for b in range(J+1, B+1)) <= dyadic(J, B)
    print(f"PASS {len(tags)} valid codes, 5 thin cutoffs, "
          f"{len(middle)} middle codes in {len(counts)} ordered role pairs")


def role_cases():
    """Check powers in units of 1/(6*10^12) using the Lean literals."""
    from ast import literal_eval
    from pathlib import Path
    import re

    src = (Path(__file__).resolve().parent/"NTL157"/"Table.lean").read_text("utf8")
    w, = re.findall(r"^def widths : List ℕ := (\[[\s\d,]+\])$", src, re.M)
    width = literal_eval(w)
    assert len(width) == 21
    labels = [j//4 if j < 16 else j-12 for j in range(21)]
    cases, shorts = Counter(), Counter()
    for v, i, j in product(range(21), repeat=3):
        D, V = 6*min(width[i], width[j]), 6*width[v]
        same = labels[i] == labels[j]
        triple = same and labels[i] == labels[v]
        if triple:
            L = max(D//2, min(D, V))
            assert L == min(D, V)
            shorts["delete"] += 1
        elif same:
            L = D//2
            assert 2*L == D
            shorts["shared"] += 1
        else:
            L = max(D//3, min(D, V)//2)
            assert 3*L == D or 2*L == min(D, V)
            shorts["pairs" if 3*L == D else "frequencies"] += 1
        assert 0 < L <= D < 6*10**12
        if triple:
            assert L == D or (L == V < D <= 2*V)
            cases["wide" if L == D else "common"] += 1
        elif 2*L == D:
            cases["simple"] += 1
        else:
            assert not same and 2*L < D <= 3*L and V <= 2*L
            cases["mixed"] += 1
    assert len(cases) == len(shorts) == 4 and sum(cases.values()) == 9261
    print("PASS 9261 exponent triples", dict(cases), dict(shorts))


def scalars():
    gamma, tol = F(1, 2*10**9), F(1, 500000000000)
    margin = gamma/16
    tail = 11*(F(441*1458, 10**46) + F(1296*4, 10**46))/margin
    assert tail <= tol**2/864
    assert F(10368, 10**16) <= margin
    print("PASS both exact scalar bounds")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions must be enabled")
    check_kernels()
    check_tiling()
    check_runs()
    check_ranges()
    scalars()
    role_cases()
