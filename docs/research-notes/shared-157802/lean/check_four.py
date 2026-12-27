"""Small independent integer checks of the D1 to D3 normalization.

Use the local residual before recentering. V is enumerated by its projected
coordinate, with one explicit representative at each slope. This is a finite
regression test, not a proof about the design or the distribution on boards.
"""
from collections import defaultdict
from itertools import combinations, product
from math import gcd, isqrt


def prime(p):
    return p > 1 and all(p % i for i in range(2, isqrt(p) + 1))


def cross(r, s):
    return tuple(r[i] * s[j] - r[j] * s[i] for i, j in ((1, 2), (2, 0), (0, 1)))


def run(p, M, n, k, start, direction):
    assert prime(p) and prime(M) and 2 < p < M
    assert 8*n <= k and 8*n*n <= M and 4*k <= M and p*k <= M
    base, label, phase = 2001, 3, 17
    period, radius = base*M*p, base*p*k
    dx, dy = direction
    assert gcd(dx, dy) == 1 and dx % M
    z = (4, 7)
    points = {j: (z[0] + j*dx, z[1] + j*dy) for j in range(start, start+n+1)}
    assert 0 in points
    inv = pow(p, -1, M)
    projected = pow(dx, -1, M)
    forms = draws = repeated = triples = wrapped = 0
    values = {}
    for a, b, c in product(range(p), repeat=3):
        def Q(x, y):
            return (a*x*x + b*x*y + c*y*y) % p

        if any(Q(x, y) == 0 for x, y in product(range(p), repeat=2) if x or y):
            continue
        forms += 1
        for tick in (-radius, 0, radius-1):
            matches = defaultdict(dict)
            for y in range(M):
                draws += 1
                vy = (11*y + 23) % M
                vx = projected*(y-dy*vy) % M
                # Original single-label D1 offset without the intercept.
                def offset(x1, x2):
                    coord = (inv*(x1*vx+x2*vy-label*phase)) % M
                    return base*p*coord - M*label**2 - base*M*Q(x1, x2)

                intercept = tick - offset(*z)
                live = {}
                for j, pt in points.items():
                    raw = intercept + offset(*pt)
                    delta = (raw + radius) % period - radius
                    if delta < radius:
                        live[j] = delta
                assert live[0] == tick
                for i, j in combinations(live, 2):
                    if (i-j) % p == 0:
                        repeated += 1
                        d = (i-j)//p
                        assert 0 < abs(d) <= n//p
                        assert (d*y + 2*k) % M < 4*k
                # One order per triple suffices for these permutation-invariant checks.
                for js in combinations(live, 3):
                    if len({0, *(j % p for j in js)}) < 4:
                        continue
                    triples += 1
                    g = gcd(*js)
                    r = tuple(j//g for j in js)
                    B = max(map(abs, r))
                    v = inv*g*y % M
                    sigma = Q(g*dx, g*dy)
                    L = (Q(z[0]+g*dx, z[1]+g*dy) - Q(*z) - sigma) % p
                    s = []
                    for i, j in zip(r, js):
                        diff, rem = divmod(live[j]-tick, base)
                        assert rem == 0 and abs(diff) < 2*p*k
                        t, rem = divmod((p*v - M*L)*i - diff, M)
                        assert rem == 0 and t % p == sigma*i*i % p
                        s.append(t)
                    normal = cross(r, s)
                    assert all(x % p and abs(x)*M <= 4*B*p*k for x in normal)
                    assert sum(x*i for x, i in zip(normal, r)) == 0
                    assert sum(x*i*i for x, i in zip(normal, r)) % p == 0
                    assert values.setdefault((r, normal), sigma) == sigma
                    bucket = matches[r, normal]
                    if bucket:
                        v0 = next(iter(bucket))
                        old = bucket[v0]
                        q, rem = divmod(s[0]-old[0], p*r[0])
                        assert rem == 0
                        assert all(x-w == q*p*i for x, w, i in zip(s, old, r))
                        assert abs(v-v0-M*q)*B <= 4*k
                        wrapped += int(q != 0)
                    bucket[v] = tuple(s)
                    assert len(bucket)*B <= 9*k
    assert 2*forms == p*(p-1)**2
    assert repeated and triples and wrapped
    print(f"p={p}, M={M}: {draws} draws, {repeated} repeated pairs, "
          f"{triples} triples, {wrapped} nonzero lift differences")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without Python optimization flags.")
    run(5, 653, 9, 120, -4, (1, -1))
    run(7, 809, 10, 112, -7, (-1, 0))
