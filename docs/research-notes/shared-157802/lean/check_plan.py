"""Exact construction checks for the fixed unit-square plan, in cell coordinates.

Run python -E -B -S check_plan.py. The optional argument is a pinned NPZ.
Every piece uses strict faces. Pieces of zero area or density are excluded.
No angular leaf bounds are read or certified by this script.
"""
from bisect import bisect_right
from collections import Counter
from fractions import Fraction as F
from hashlib import sha256
from io import BytesIO
from math import gcd
from pathlib import Path
import sys
from zipfile import ZipFile

from check_data import DEFAULT, PIN, array

N = 160
CUTS = tuple(i*10**9 for i in (978, 1052, 1120))
EARLY = (12, 14, 15, 16, 28, 30, 31, 32, 42, 44, 45, 46, 58, 60, 61, 62, 76)


def plane(vertices, values):
    """Integer affine extension in X,Y for a unimodular triangle."""
    (x, y), (p, q), (r, s) = vertices
    f, g, h = values
    det = (p-x)*(s-y)-(r-x)*(q-y)
    assert abs(det) == 1
    a = ((g-f)*(s-y)-(h-f)*(q-y))*det
    b = ((p-x)*(h-f)-(r-x)*(g-f))*det
    c = f-a*x-b*y
    assert tuple(a*i+b*j+c for i, j in vertices) == values
    return a, b, c


def wall(a, b, c):
    assert a or b
    d = gcd(a, b, c) * (1 if (a or b) > 0 else -1)
    return a//d, b//d, c//d


def val(p, x, y):
    return p[0]*x + p[1]*y + p[2]


def clip(poly, line):
    """Clip a closed polygon by aX+bY+c <= 0, keeping exact vertices."""
    out = []
    for (x, y), (u, v) in zip(poly, poly[1:]+poly[:1]):
        a, b = val(line, x, y), val(line, u, v)
        if a <= 0:
            out.append((x, y))
        if (a < 0 < b) or (b < 0 < a):
            t = F(a, a-b)
            out.append((x+t*(u-x), y+t*(v-y)))
    return out


def twice_area(poly):
    return abs(sum(x*v-y*u for (x, y), (u, v) in zip(poly, poly[1:]+poly[:1])))


def centre_checks(g, fields, n):
    """Compare direct interpolation with the normalized affine plan.

    X,Y are stored with common denominator d. The affine calculation
    instead evaluates the lifted coefficients directly on indices.
    """
    d = 2*n
    stats = Counter()
    for i in range(n):
        X = N*(2*i+1)
        x, dx = divmod(X, d)
        for j in range(n):
            Y = N*(2*j+1)
            y, dy = divmod(Y, d)
            if not g[x*N+y]:
                stats["zero"] += 1
                continue
            if not dx or not dy or dx == dy:
                stats["boundary"] += 1
                continue
            sign = int(dx < dy)
            tri = [(x, y), (x+1-sign, y+sign), (x+1, y+1)]
            weights = (d-max(dx, dy), abs(dx-dy), min(dx, dy))
            assert min(weights) > 0 and sum(weights) == d
            def lifted(f):
                h = tuple(f[r*(N+1)+s] for r, s in tri)
                a, b, c = plane(tri, h)
                value = 2*N*(a*i+b*j) + N*(a+b) + d*c
                assert value == sum(v*m for v, m in zip(h, weights))
                return value
            t = lifted(fields[0])
            if any(t == d*k for k in CUTS):
                stats["threshold"] += 1
                continue
            band = sum(t > d*k for k in CUTS)
            lifted(fields[1 if band == 0 else 2])
            if not band:
                role = sum(d*k <= abs(X-Y) for k in EARLY)
                assert role == bisect_right(EARLY, min(abs(x-y), abs(x-y+1-2*sign)))
            stats["kept"] += 1
    assert sum(stats.values()) == n*n
    if n in (32, 160):
        assert not stats["kept"]
    else:
        assert stats["kept"] > 0
    print("Centre sample", n, dict(sorted(stats.items())))


def check(path):
    data = path.read_bytes()
    assert sha256(data).hexdigest() == PIN
    with ZipFile(BytesIO(data)) as z:
        g = array(z, "G", (N, N), N*N)
        fields = [array(z, name, (N+1, N+1), (N+1)**2) for name in "TUS"]
    assert min(g) == 0 and max(g) <= 9*10**12
    walls = {(1, 0, -i) for i in range(1, N)} | {(0, 1, -i) for i in range(1, N)}
    walls |= {(1, -1, -i) for i in range(1-N, N)}
    assert len(walls) == 4*N-3
    roles, numbers, by_cut = Counter(), Counter(), Counter()
    active = 0
    for x in range(N):
        for y in range(N):
            for side in (0, 1):
                tri = [(x, y), (x+1-side, y+side), (x+1, y+1)]
                samples = [tuple(f[i*(N+1)+j] for i, j in tri) for f in fields]
                planes = [plane(tri, h) for h in samples]
                assert all(a or b for a, b, _ in planes)
                if not g[x*N+y]:
                    continue
                active += 1
                ts = samples[0]
                a, b, c = planes[0]
                diffs = [i-j for i, j in tri]
                lo, hi = min(diffs), max(diffs)
                assert hi == lo+1
                near, far = min(abs(lo), abs(hi)), max(abs(lo), abs(hi))
                assert far == near+1 and not any(near < k < far for k in EARLY)
                early_role = bisect_right(EARLY, near)
                cuts = []
                for t in CUTS:
                    if min(ts) < t < max(ts):
                        cuts.append(t)
                        walls.add(wall(a, b, c-t))
                        by_cut[t] += 1
                levels = [min(ts), *cuts, max(ts)]
                numbers[len(levels)-1] += 1
                area = 0
                for left, right in zip(levels, levels[1:]):
                    assert left < right
                    band = bisect_right(CUTS, left)
                    assert band == sum(t < right for t in CUTS)
                    role = 17+band if band else early_role
                    assert 0 <= role <= 20
                    roles[role] += 1
                    poly = tri
                    if left > min(ts):
                        poly = clip(poly, (-a, -b, left-c))
                    if right < max(ts):
                        poly = clip(poly, (a, b, c-right))
                    assert all(left <= val(planes[0], i, j) <= right for i, j in poly)
                    size = twice_area(poly)
                    assert size > 0
                    area += size
                assert area == 1
    u, w = sum(roles.values()), len(walls)
    assert active == 2*(N*N-g.count(0)) and u == active + sum(by_cut.values())
    assert set(roles) == set(range(21))
    assert (active, u, w) == (47898, 49472, 2209)
    assert tuple(by_cut[t] for t in CUTS) == (470, 550, 554)
    assert numbers == {1: 46324, 2: 1574}
    print("PASS 51200 triangles, T/U/S all nonconstant,", active, "positive-density triangles")
    print("Cuts", tuple(by_cut[t] for t in CUTS), "pieces per triangle", sorted(numbers.items()))
    print("Pieces by role", tuple(roles[i] for i in range(21)))
    print("Open convex pieces", u, "proper lines", w)
    for n in (32, 160, 161, 257):
        centre_checks(g, fields, n)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled.")
    check(Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT)
