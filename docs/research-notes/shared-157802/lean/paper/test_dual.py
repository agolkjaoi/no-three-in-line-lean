"""Integer checks for D5. Use rho = 1/N and phases u/N and v/N.

The small instances exercise the rank and packing steps separately.
The last family also tests a nonvacuous simultaneous-denominator cutoff.
"""
from collections import Counter
from itertools import product


def cross(x, y):
    a, b, c = x
    d, e, f = y
    return (b*f-c*e, c*d-a*f, a*e-b*d)


def norm(x):
    return max(map(abs, x))


def points(n, u, v, bound):
    # All b,i in the square and all z = bu-iv mod n in the interval.
    q = range(-bound, bound + 1)
    out = []
    for b, i in product(q, repeat=2):
        lo = (b*u-i*v+bound) % n - bound
        out.extend((b, i, z) for z in range(lo, bound+1, n))
    return sorted(out, key=norm)


def pack(n, u, v, counts):
    limit = 6
    while True:
        pts = points(n, u, v, limit)
        if len(pts) > 1:
            x = pts[1]
            y = next((w for w in pts if any(cross(x, w))), None)
            if y is not None:
                break
        limit *= 2
        assert limit <= 2*n
    s, t = norm(x), norm(y)
    a, b, c = cross(x, y)
    # The scaled cross product belongs to the claimed dual lattice.
    assert (a+c*u) % n == (b-c*v) % n == 0
    assert 0 < norm((a, b, c)) <= 2*s*t
    for radius in (1, 2, 4, 6):
        width = max(2*radius, t)
        cube = [w for w in pts if 2*norm(w) <= width]
        assert 16*n*len(cube) >= width**3
        dets = [a*f+b*g+c*h for f, g, h in cube]
        assert all(det % n == 0 for det in dets)
        if any(dets):
            assert t <= radius
            counts[3] += 1
        else:
            rank = int(2*s <= width) + int(2*t <= width)
            counts[rank] += 1
            assert len(cube)*s*t <= 72*width**2
            assert radius*norm((a, b, c)) <= 1152*n
            if c:
                counts["dual"] += 1
                r = abs(c)
                assert max(min(r*p % n, -r*p % n) for p in (u, v)) <= max(abs(a), abs(b))
            else:
                counts["vertical degeneracy"] += 1


def family():
    # At A = 12000 and rho = 1/(10*A), (D) asks for t<=12000
    # with tolerance 1/10. Use phases 1/7 and 2/7.
    a = 12000
    n = 10*a
    xs = (2, 1, 0)
    ys = (1, -3, 0)
    assert abs(cross(xs, ys)[2]) == 7
    assert 7*a <= 1200*n
    assert n > 7*a
    # A nonzero vertical component has size >= n/7 > A.
    # Thus all A-short vectors are in z=0, and t=7 meets (D).
    for b, i, z in (xs, ys):
        assert (b-2*i) % 7 == 0 and z == 0 and norm((b, i, z)) <= a
    eligible = [t for t in range(1, 1200*n//a+1)
                if all(a*min(t*p % 7, -t*p % 7) <= 1200*7 for p in (1, 2))]
    assert eligible == list(range(7, 1200*n//a+1, 7))


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run with assertions enabled.")
    ctr = Counter()
    for n in (11, 16, 29, 43, 97, 181):
        for u, v in product(range(0, n, max(1, n//10)), repeat=2):
            pack(n, u, v, ctr)
    assert all(ctr[i] for i in range(4))
    family()
    print("Short-vector ranks and dual checks", dict(ctr))
    print("Rank-two example with A = 12000. First witness t = 7")
