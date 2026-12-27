"""Small independent exact checks for SHORT.md. Standard Python 3.10+."""
from fractions import Fraction as Q
from itertools import product
from math import gcd, isqrt

B = 2001


def coeffs(J):
    for b in range(1, J+1):
        for i in range(-b, b):
            if i and gcd(i, b) == 1:
                yield b, i


def centered(u, N):
    return (u + N//2) % N - N//2


def resonance():
    n = 0
    for c, x, y in product(range(1, 10), repeat=3):
        if x == y:
            continue
        for b, i in coeffs(24):
            if b*(c-x) == i*(c-y):
                r = b*(c*c-x*x)-i*(c*c-y*y)
                assert b <= 8 and r == b*(c-x)*(x-y)
                assert 0 < abs(r) <= 512 < B
                n += 1
    # Both restrictions on the common-label lift matter.
    p, b, i = 5, 2, -1
    assert i*b*(b-i) % p
    assert centered(B*7*i*b*(b-i), B*7*p) != 0
    assert centered(B*7*i*b*(b-i)*p, B*7*p) == 0
    return n


def short(c, x, y, J, W, V, z, M):
    assert all(M % i for i in range(2, isqrt(M)+1))
    assert B*16*J < M and 18*(W+V) < M and -V <= z < V
    assert 2*J*(W+V) < B*M
    G = B*M
    bad, actual = set(), set()
    for b, i in coeffs(J):
        m, k = b*(c-x)-i*(c-y), b-i
        r = b*(c*c-x*x)-i*(c*c-y*y)
        if not m:
            if x != y:
                assert abs(centered(M*r+k*z, G)) > 2*b*W
            else:
                assert c == x
            continue
        # Invert the affine rule for all signed errors (over the smaller period).
        inv = pow(B*m, -1, M)
        bad.update((a-k*z)*inv % M for a in range(-2*J*W, 2*J*W+1))
        # Independently enumerate support at period G via the possible quotients.
        A, C = B*m, M*r+k*z
        assert abs(A) > 2*b*W  # true for these examples
        lo, hi = sorted((C, A*(M-1)+C))
        for t in range((lo-2*b*W)//G, (hi+2*b*W)//G + 1):
            u = (G*t-C)//A
            for theta in (u, u+1):
                if 0 <= theta < M and abs(A*theta+C-G*t) <= 2*b*W:
                    actual.add(theta)
    small = J*(2*J+1)*(4*J*W+1)
    wide = (32*J+1)*(4*J*(W+V)+1)
    cap = (0 if c == x else 2*J*(4*J*W+1)) if x == y else min(small, wide)
    assert actual <= bad and len(bad) <= cap
    return len(actual), len(bad), cap


def kernel(G, r, s, w):
    return Q(G*sum((x-y-w) % G == 0 for x in range(-r, r) for y in range(-s, s)), 4*r*s)


def means():
    cases = 0
    peak = Q(0)
    for G, V, r, s, k in product(range(2, 16), range(1, 6), range(1, 5), range(1, 4), (-3, -1, 1, 2)):
        if abs(k) > r+s or G > r+s+abs(k)*V:
            continue
        for c in range(G):
            avg = sum(kernel(G, r, s, k*z+c) for z in range(-V, V))/(2*V)
            assert avg <= 11
            cases += 1
            peak = max(avg, peak)
    return cases, peak


def value(form, v, p):
    a, b, c = form
    x, y = v
    return (a*x*x+b*x*y+c*y*y) % p


def example(p, H, G, r, s, l, u):
    # Deliberately retain repeated residues and unequal weights.
    points = [(x, y) for x, y in product(range(-H, H+1), repeat=2)
              if (x % p or y % p) and (2*x-y) % 5]
    w = [Q(1+(3*x+y) % 4, 4) for x, y in points]
    f = [kernel(p*G, r, s, u+l*t*G) for t in range(p)]
    tau = kernel(G, r, s, u)
    assert sum(f) == p*tau
    assert sum(kernel(p*G, r, s, u+G*(l*t+3)) for t in range(p)) == p*tau
    K = 1+Q(p*G, 2*max(r, s))
    assert max(f) <= K
    g = [Q(0)] + f[1:]
    nu = sum(g)/p
    rows = {}
    for j, (x, y) in enumerate(points):
        key = y*pow(x, -1, p) % p if x % p else p
        rows.setdefault(key, []).append(j)
    if H < p:
        assert max(map(len, rows.values())) <= 2*(2*H+1)
    else:
        for v in product(range(p), repeat=2):
            assert sum((x % p, y % p) == v for x, y in points) <= 9*Q(H, p)**2
    good, variance, excess, active = 0, Q(0), Q(0), 0
    rowmax = Q(0)
    for form in product(range(p), repeat=3):
        anisotropic = form[2] and all(value(form, (1, t), p) for t in range(p))
        ys = [value(form, j, p) for j in points]
        total = Q(0)
        for indices in rows.values():
            row = sum(g[ys[j]] for j in indices)
            if H >= p:
                assert row <= 18*Q(H, p)**2*sum(g)
            paid = sum(w[j]*g[ys[j]] for j in indices)
            total += paid
            rowmax = max(rowmax, paid)
        variance += (total-sum(w)*nu)**2
        if anisotropic:
            assert all(ys)
            good += 1
            delta = max(0, total-sum(w)*tau)
            active += delta > 0
            excess += delta
    assert 9*good >= 2*p**3
    assert variance/p**3 <= rowmax*sum(w)*nu
    assert 2*(excess/good)**2 <= 9*variance/p**3
    eps2 = max(1/Q(p), K/H)
    assert (excess/good)**2 <= (27*H**2*(1+tau))**2 * eps2
    return good, active, excess/good


def main():
    if not __debug__:
        raise RuntimeError("Use Python without optimization flags.")
    print("Resonances checked:", resonance())
    examples = [(4, 2, 2, 3, 1, 3, -3, 131071),
                (5, 3, 9, 4, 3, 3, 2, 131071),
                (2, 8, 1, 25, 5, 1, 0, 1000003),
                (2, 2, 2, 3, 1, 1, 0, 131071)]
    triples = [short(*a) for a in examples]
    print("Full-period support, modular exception, cap:", triples)
    assert any(a for a, _, _ in triples)
    n, peak = means()
    print("Active tick means:", n, "peak:", peak)
    boxes = [example(p, H, 7, 2, 1, -2, u)
             for p, H in ((3, 2), (3, 4), (5, 2), (5, 5)) for u in (0, 1, 7, 15)]
    assert any(active for _, active, _ in boxes)
    print("Boxes:", len(boxes), "positive excesses:", sum(t[1] for t in boxes))
    assert 882*324*81*Q(1, 10**46)*4*16*2*10**9 <= Q(1, 500000000000)**2/432
    print("Fixed payment fits.")


if __name__ == "__main__":
    main()
