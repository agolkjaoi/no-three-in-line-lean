"""Run python -E -B -S check_angle.py. No files or dependencies are needed.

Check the angle reduction on small boards with a synthetic two-phase
clock, four convex pieces, repeated roles and rational height exponents.
All arithmetic is exact. We compare with a determinant enumeration and
test a finite harmonic version of the primitive estimate with K = 4.
These examples do not verify the 160 by 160 table or its enclosures.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import combinations, product
from math import gcd, lcm

ROLE = (0, 1, 2, 0)
DENSITY = (2, 5, 1, 8)
PAIRS = tuple(product(range(4), repeat=2))
SHELL = {(0, 1), (1, 0), (1, 1), (-1, 1)}
K = 4


def point(x, y, d, erase):
    """Coordinates x/d,y/d. Phase zero is flat, phase one has level lines."""
    if not (0 <= x < d and 0 <= y < d) or (erase and x+y == d):
        return None
    phase = int(x+y >= d)
    return (phase, phase*abs(x-y), x, y), 2*phase + int(x < y)


def direction(p, q):
    a, b = q[0]-p[0], q[1]-p[1]
    g = gcd(a, b)
    if b < 0 or (not b and a < 0):
        g = -g
    return a//g, b//g


def direct(p, prior, limit, stats):
    """Unordered distinct pairs by determinant. Omit the common 1/n²."""
    out = Counter()
    for (q, i), (r, j) in combinations(prior, 2):
        if (q[0]-p[0])*(r[1]-p[1]) != (q[1]-p[1])*(r[0]-p[0]):
            continue
        d = direction(p, q)
        assert d == direction(p, r)
        if max(map(abs, d)) <= limit[i, j]:
            out[d] += DENSITY[i]*DENSITY[j]
            stats["shell" if d in SHELL else "open"] += 1
            stats["mixed"] += ROLE[i] != ROLE[j]
        else:
            stats["excluded"] += 1
    return out


def grouped(d, counts, limit, exact):
    """Dropping unequal-point tests adds precisely the diagonal terms."""
    h = max(map(abs, d))
    total = sum(DENSITY[i]*DENSITY[j]*counts[i]*counts[j] for i, j in PAIRS
                if h <= limit[i, j])
    diagonal = sum(DENSITY[i]**2*counts[i] for i in range(4) if h <= limit[i, i])
    assert total == 2*exact[d] + diagonal
    return total


def radial(n, p, chart, t, erase, lines=None):
    """Bit r+n represents the radial edge from r to r+1, in board units."""
    shallow, negative = chart
    j, h = t.numerator, t.denominator
    a, b = (h, j) if shallow else (j, h)
    d = (-a if negative else a, b)
    x, y = (2*z+1 for z in p)
    key, _ = point(x*h, y*h, 2*n*h, erase)
    masks = [0]*4
    hits = {}
    for r in range(-n, n+1):
        X, Y = x*h + 2*r*d[0], y*h + 2*r*d[1]
        obj = point(X, Y, 2*n*h, erase)
        if obj is None or not obj[0] < key:
            continue
        i = obj[1]
        masks[i] |= 1 << (r+n)
        if lines is not None and r % h == 0:
            q = p[0]+(r//h)*d[0], p[1]+(r//h)*d[1]
            assert (X, Y) == ((2*q[0]+1)*h, (2*q[1]+1)*h)
            hits[q] = i
    assert all(not m or m.bit_count() == m.bit_length()-(m & -m).bit_length()+1
               for m in masks)
    edges = [m & (m >> 1) for m in masks]
    if lines is None:
        return edges
    assert hits == lines.get(d, {})
    counts = Counter(hits.values())
    assert all(h*(counts[i]-1) <= m.bit_count() <= 2*n for i, m in enumerate(edges))
    return d, edges, counts


def chart_check(n, p, c, erase, knots, lines, exact, limit, harmonic, stats):
    """Compare each ordered pair on one common refinement of the slopes.

    Board counts and edge counts below omit 1/n. The scale lcm(1..n)
    clears knot denominators, and 7 clears the quadrature weights.
    """
    scale = lcm(*range(1, n+1))
    bill, prim, active, area, nodes = (Counter() for _ in range(5))
    prev, seen, last = [0]*4, [0]*4, F(0)
    total = 0
    for t in knots + [F(1)]:
        if t < 1:
            d, edges, counts = radial(n, p, c, t, erase, lines)
            total += grouped(d, counts, limit, exact)
            h = t.denominator
            for i, j in PAIRS:
                if h <= limit[i, j]:
                    bill[i, j] += counts[i]*counts[j]
                    prim[i, j] += (scale//h)**2 * edges[i].bit_count()*edges[j].bit_count()
        else:
            edges = [0]*4
        width = (t-last)*scale
        assert width.denominator == 1
        # Each edge hits a consecutive run of knots. On the open gap
        # between two hits both interior nodes must hit the same edge.
        common = [a & b for a, b in zip(prev, edges)]
        for i in range(4):
            assert seen[i] & edges[i] == common[i]
            seen[i] |= edges[i]
        for i, j in PAIRS:
            overlap = common[i].bit_count()*common[j].bit_count()
            active[i, j] += edges[i].bit_count()*edges[j].bit_count() - overlap
            area[i, j] += width.numerator*overlap
        for s, w in (((3*last+t)/4, 4), ((last+5*t)/6, 3)):
            mask = radial(n, p, c, s, erase)
            assert all(a & b == a for a, b in zip(common, mask))
            for i, j in PAIRS:
                nodes[i, j] += w*width.numerator*mask[i].bit_count()*mask[j].bit_count()
        prev, last = edges, t

    assert total == sum(DENSITY[i]*DENSITY[j]*bill[i, j] for i, j in PAIRS)
    for pair in PAIRS:
        # The sharper finite bound charges H_2(KX) per active pair of
        # edges, and H_1(KX) times its primitive-knot hull length.
        X = limit[pair]
        P = F(prim[pair], scale**2)
        H1, H2 = harmonic[K*X]
        assert bill[pair] <= P + 5*n*n
        assert harmonic[K][1]*P <= H1*F(area[pair], scale) + H2*active[pair]
        assert 7*area[pair] <= nodes[pair]
        stats["nonzero"] += P > 0
        stats["pairs"] += 1
    return total


def board(n, erase, stats):
    sites = {}
    for p in product(range(n), repeat=2):
        obj = point(2*p[0]+1, 2*p[1]+1, 2*n, erase)
        if obj is not None:
            sites[p] = obj
    knots = sorted({F(j, h) for h in range(1, n+1) for j in range(1, h)})
    # The shell and the four open charts partition primitive directions
    # modulo sign, even if there are no predecessors in a given direction.
    directions = {(a, b) for a in range(-n, n+1) for b in range(n+1)
                  if (b or a > 0) and gcd(a, b) == 1}
    rays = [(sign*a, b) for t in knots for sign in (-1, 1)
            for a, b in ((t.denominator, t.numerator), (t.numerator, t.denominator))]
    assert len(set(rays)) == len(rays) and set(rays) == directions - SHELL
    assert sum(F(4, n*t.denominator) + F(1, n*n) for t in knots) <= 5
    harmonic = [(F(0), F(0))]
    for k in range(1, K*n+1):
        H1, H2 = harmonic[-1]
        harmonic.append((H1+F(1, k), H2+F(1, k*k)))
    for rank, p in enumerate(sorted(sites, key=sites.get)):
        key, v = sites[p]
        prior = [(q, i) for q, (old, i) in sites.items() if old < key]
        assert len(prior) == rank
        stats["ties"] += sum(sites[q][0][:2] == key[:2] for q, _ in prior)
        # beta = b/4. Compare h^4 with n^b so equality is retained.
        limit = {}
        for i, j in PAIRS:
            b = (ROLE[v]+ROLE[i]+ROLE[j]) % 5
            limit[i, j] = max(h for h in range(1, n+1) if h**4 <= n**b)
        exact = direct(p, prior, limit, stats)
        lines = {}
        for q, i in prior:
            lines.setdefault(direction(p, q), {})[q] = i
        shell = sum(grouped(d, Counter(lines.get(d, {}).values()), limit, exact)
                    for d in SHELL)
        assert shell <= 8*81*9*16*n*n
        charts = sum(chart_check(n, p, c, erase, knots, lines, exact, limit, harmonic, stats)
                     for c in product((False, True), repeat=2))
        assert 2*sum(exact.values()) <= shell + charts
        stats["pivots"] += 1


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    stats = Counter()
    for n, erase in ((1, False), (4, False), (5, True), (8, False), (9, False)):
        board(n, erase, stats)
    assert all(stats[k] for k in ("ties", "mixed", "open", "shell", "excluded", "nonzero"))
    print(f"PASS {stats['pivots']} pivots, {stats['ties']} clock ties, "
          f"{stats['mixed']} mixed-role pairs, {stats['excluded']} cutoff exclusions")
    print(f"PASS {stats['shell']} axis/diagonal and {stats['open']} open-chart pairs, "
          f"{stats['pairs']} ordered primitive tests ({stats['nonzero']} positive)")
