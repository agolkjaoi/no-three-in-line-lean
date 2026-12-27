"""Synthetic arithmetic checks for integer face bounds and signed hinges.

Run python -E -B -S check_node.py. Uses the Python 3.10+ standard library.
Exact fractions provide a second evaluation on small examples. This script
does not run C++, replay the leaf data or certify the geometric enclosures.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import product
from math import ceil
from random import Random


def mix(x, y, u):
    return x + u*(y-x)


def blend(values, w):
    return F(sum(x*a for x, a in zip(values, w, strict=True)), sum(w))


def trunc(n, d):
    """Integer division toward zero for a positive divisor."""
    assert d > 0
    return -(abs(n)//d) if n < 0 else n//d


def node(p, a, b, cap):
    assert min(a, b, cap) >= 0 and a+b > 0
    if p > 0:
        assert a*b > 0
        return (p+a-1)//a, (p+b-1)//b
    z = max(-cap, trunc(2*p, a+b))
    n = z*(b-a)
    q = trunc(n, a+b)
    r = n-q*(a+b)
    assert abs(r) < a+b and r*n >= 0
    return z+q+(r > 0), z-q+(r < 0)


def check_nodes():
    counts = Counter()
    # At p=-6, a=1, b=3 even the exact endpoint secant misses the middle.
    bad = mix(-6, -2, F(1, 2))
    true = F(-6, 2)
    good = mix(*node(-6, 1, 3, 100), F(1, 2))
    assert bad == -4 < true == -3 < good
    cap0 = 1000*1638400000
    for a, b, p, cap in product((0, 1, 2, 4, 9, 17), (0, 1, 2, 4, 9, 17),
                                (-cap0*23, -37, -8, -1, 0, 1, 12, 53, 3*cap0),
                                (0, 6, cap0)):
        if not (a+b) or (p > 0 and not a*b):
            continue
        x, y = node(p, a, b, cap)
        if p > 0:
            expected = ceil(F(p, a)), ceil(F(p, b))
        else:
            z = max(-cap, ceil(F(2*p, a+b)))
            assert 2*p <= (a+b)*z <= 0
            expected = ceil(F(2*z*b, a+b)), ceil(F(2*z*a, a+b))
            counts["clamp"] += z > ceil(F(2*p, a+b))
        assert (x, y) == expected
        counts["nodes"] += 1
        counts["pole"] += (a*b == 0)
        counts["reject"] += max(x, y) > cap
        for u in (F(0), F(1, 11), F(1, 2), F(7, 9), F(1)):
            # Cross multiplication remains defined at a zero endpoint.
            den = mix(a, b, u)
            assert p <= den*mix(x, y, u)
            if 0 < u < 1:
                assert den > 0
            counts["products"] += 1
    assert counts["nodes"] == 825 and counts["pole"] == 150
    assert counts["clamp"] and counts["reject"]
    print("PASS signed nodes", dict(counts))


def steps(x, y, e):
    """Run the additive recurrence and compare it to exact interpolation."""
    m = 1 << e
    a = x*m+m-1
    heights = [max(x, 0)]
    for k in range(1, m+1):
        a += y-x
        heights.append(max(0, a) >> e)
        assert heights[-1] == max(0, ceil(mix(x, y, F(k, m))))
    assert heights[-1] == max(0, y)
    if max(x, y) <= 0:
        assert not any(heights)
    return heights


def check_clip():
    cuts = 0
    for x, y, e in product((-37, -1, 0, 1, 32), (-23, -2, 0, 3, 41), range(8)):
        cuts += len(steps(x, y, e))
    # Taking a positive part too early gives a looser bound.
    assert steps(-7, 7, 1)[1] == 0 < mix(0, 7, F(1, 2))
    counts = Counter()
    # The two faces bound the positive and negative radial coordinates.
    # Their sum may cross zero. Denominators may vanish at an outer cut.
    faces = [
        ((1, 6, (17, -38, 4)), (5, 1, (-31, 3, 6))),
        ((0, 5, (-4, -1, 0)), (4, 2, (37, -11, 3))),
        ((2, 7, (-12, 31, 4)), (6, 0, (-7, 0, -2))),
    ]
    for (a, b, p), (c, d, q) in faces:
        rows = []
        for x, y in zip(p, q, strict=True):
            left = node(x, a, b, 1000)
            right = node(y, c, d, 1000)
            rows.append(tuple(i+j for i, j in zip(left, right, strict=True)))
        for e in (0, 2, 5):
            data = [steps(x, y, e) for x, y in rows]
            for k, u, w in product(range(1 << e), (F(1, 9), F(4, 7)),
                                   ((2, 3, 1), (7, 1, 1), (1, 8, 2))):
                t = (k+u)/(1 << e)
                exact = blend(p, w)/mix(a, b, t) + blend(q, w)/mix(c, d, t)
                bound = blend((mix(row[k], row[k+1], u) for row in data), w)
                assert max(0, exact) <= bound
                counts["positive" if exact > 0 else "empty"] += 1
    assert cuts == 6575 and sum(counts.values()) == 666
    assert counts["positive"] and counts["empty"]
    print("PASS clipped cuts and interior spans", cuts, dict(counts))


# Signed corner sums for full squares. Lengths are in arbitrary integer
# units. Event scheduling and fixed-width arithmetic are outside this test.
D = 32


def knots(cells, s):
    acc = Counter()
    for (i, j), g in cells.items():
        for a, b in product(range(2), repeat=2):
            acc[(i+a)*D, s*(j+b)*D] += s*g*(1 if a != b else -1)
    return [(x, y, c) for (x, y), c in acc.items() if c]


def chord(cells, s, px, py, t):
    """Independent interval intersections in the original cell coordinates."""
    out = 0
    for (i, j), g in cells.items():
        left, right = i*D-px, (i+1)*D-px
        a, b = sorted((s*(h*D-py)/t for h in (j, j+1)))
        out += g*max(0, min(right, b)-max(left, a))
    return out


def hinge_plane(terms, pivots, k, n, box):
    # For a negative coefficient, keep a single affine branch throughout
    # all three vertices and both ends. The two midpoint rules correspond
    # to the bounding box and centroid choices in the two hinge passes.
    x, y = zip(*pivots)
    if box:
        X, Y, d = min(x)+max(x), min(y)+max(y), 2
    else:
        X, Y, d = sum(x), sum(y), 3
    values = [[0, 0] for _ in pivots]
    for dx, dy, c in terms:
        active = (2*k+1)*(d*dx-X)+2*n*(Y-d*dy) >= 0
        for i, (px, py) in enumerate(pivots):
            for e in (0, 1):
                r = (k+e)*(dx-px)+n*(py-dy)
                h = max(0, r) if c > 0 else (r if active else 0)
                assert c*h >= c*max(0, r)
                values[i][e] += c*h
    planes = []
    for a, b in values:
        assert a >= 0 and b >= 0
        u, v = (a+k-1)//k, (b+k)//(k+1)
        er = (v-u+4*k-1)//(4*k) if v > u else 0
        assert u == ceil(F(a, k)) and v == ceil(F(b, k+1))
        assert er == max(0, ceil(F(v-u, 4*k)))
        planes.append((u, v, er))
    return planes


def check_hinges():
    # One positive hinge gives 32-4/t on [1/4,1/2]. The uncorrected
    # secant misses its value at the midpoint by exactly 4/3.
    sample = {(0, 1): 1}
    u, v, er = hinge_plane(knots(sample, 1), [(0, 28)]*3, 1, 4, False)[0]
    assert (u, v, er) == (16, 24, 2)
    true = chord(sample, 1, 0, 28, F(3, 8))
    assert (u+v)//2 == 20 < true == F(64, 3) < 22
    rng = Random(157802)
    counts = Counter()
    for _ in range(20):
        cells = {(i, j): rng.randrange(6) for i, j in product(range(4), repeat=2)}
        x, y = rng.randrange(3*D), rng.randrange(3*D)
        pivots = [(x, y), (x+rng.randrange(1, D), y), (x, y+rng.randrange(1, D))]
        for s, k in product((-1, 1), (1, 3, 7, 13)):
            n = 16
            terms = knots(cells, s)
            reflected = [(a, s*b) for a, b in pivots]
            for box in (False, True):
                planes = hinge_plane(terms, reflected, k, n, box)
                counts["planes"] += 1
                counts["corrected"] += sum(er > 0 for _, _, er in planes)
                for w, f in product(((1, 0, 0), (1, 2, 4), (4, 4, 1)),
                                    (F(1, 7), F(1, 2), F(3, 4))):
                    px, py = (blend(a, w) for a in zip(*pivots))
                    t = (k+f)/n
                    exact = chord(cells, s, px, py, t)
                    raw = sum(c*max(0, dx-px+(s*py-dy)/t) for dx, dy, c in terms)
                    assert raw == exact
                    predicted = blend((mix(u, v, f)+er for u, v, er in planes), w)
                    assert exact <= predicted
                    counts["samples"] += 1
                    counts["nonzero"] += exact > 0
    assert counts["planes"] == 320 and counts["samples"] == 2880
    assert counts["nonzero"] and counts["corrected"]
    print("PASS signed hinges", dict(counts))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    check_nodes()
    check_clip()
    check_hinges()
    print("Synthetic exact samples only. No leaf replay or machine-code proof.")
