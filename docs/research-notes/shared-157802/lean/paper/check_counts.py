"""Exact small cases for FOUR_POINTS.md and DIRECTIONS.md.

Run python -B -S check_counts.py. No external tables or packages are needed.
Finite tests check identities and counting steps, not the asymptotic conclusions.
"""

from collections import Counter, defaultdict
from fractions import Fraction
from itertools import combinations, product
from math import gcd, lcm


def norm(t):
    return max(map(abs, t))


def cross(a, b):
    x, y, z = a
    i, j, k = b
    return y*k-z*j, z*i-x*k, x*j-y*i


def check_shells():
    """Count signed ordered vectors, including normals with zero entries."""
    totals = []
    for B, K in [(1, 1), (2, 3), (4, 4)]:
        normals = list(product(range(-K, K+1), repeat=3))
        vectors = [r for r in product(range(1-2*B, 2*B), repeat=3)
                   if B <= norm(r) and 0 not in r and len(set(r)) == 3 and gcd(*r) == 1]
        first = second = 0
        for normal in normals:
            if normal == (0, 0, 0):
                continue
            a, b, c = normal
            count = double = 0
            for x, y, z in vectors:
                if a*x + b*y + c*z == 0:
                    count += 1
                    double += (a*x*x + b*y*y + c*z*z == 0)
            h = norm(normal) // gcd(*normal)
            # At most h residue pairs, each with at most ceil((4B-1)/h)^2 lifts.
            assert count <= h * ((4*B-2+h)//h)**2
            assert double <= (0 if 0 in normal else 4)
            first += count
            second += double
        totals.append((B, K, first, second))
    assert any(t[-1] for t in totals)
    print("Shell counts (B, K, orthogonal, twice orthogonal):", totals)


def check_displacements(r, p, g, Y, tally):
    """Find the event in (C) directly, then recover the proof's integer witness.

    The breakpoints in u have denominator dividing L = p Y lcm(|r_i|).
    Each midpoint U/d, d = 2L, has odd numerator and represents measure 1/L.
    The finitely many endpoints have measure zero. No floating point is used.
    """
    B = 1 << (norm(r).bit_length() - 1)
    L = p * Y * lcm(*r)
    d = 2 * L
    square = tuple(x*x for x in r)
    independent = g % p != 0 and any(a % p for a in cross(r, square))
    if not independent:
        shift, = [a for a in range(p) if all((g*g*x*x - a*x) % p == 0 for x in r)]
        if g % p:
            assert shift and p <= 4*B
            assert len({x % p for x in r if x % p}) == 1
    witnesses = defaultdict(set)
    fibres = Counter()
    for sigma in range(1, p):
        hits = 0
        for U in range(1, d, 2):
            residual = [U*x - (d//p)*g*g*sigma*x*x for x in r]
            nearest = [(v + L)//d for v in residual]
            hit = all(abs(v-d*j) <= 2*d//(p*Y) for v, j in zip(residual, nearest))
            if not independent:
                V = (U - (d//p)*shift*sigma) % d
                s = tuple((V*x + L)//d for x in r)
                assert hit == all(abs(V*x-d*y) <= 2*d//(p*Y) for x, y in zip(r, s))
            if not hit:
                continue
            hits += 1
            if independent:
                t, alpha = divmod(p*U, d)
                s = tuple(g*g*sigma*x*x + p*j - t*x for x, j in zip(r, nearest))
                assert all(abs(d*y-alpha*x) <= 2*d//Y for x, y in zip(r, s))
                possible = [(a, b) for a in range(p) for b in range(1, p)
                            if all((y+a*x-g*g*b*x*x) % p == 0 for x, y in zip(r, s))]
                assert possible == [(t, sigma)]
            ell = cross(r, s)
            assert sum(a*x for a, x in zip(ell, r)) == 0
            witnesses[ell].add(s)
            if independent:
                assert any(a % p for a in ell) and norm(ell)*Y <= 8*B
                dot = sum(a*x*x for a, x in zip(ell, r))
                assert dot % p == 0
                tally["independent, dot zero" if dot == 0 else "independent, dot nonzero"] += 1
                fibres[s] += 1
            else:
                assert norm(ell)*p*Y <= 8*B
                tally["exceptional, normal nonzero" if norm(ell) else "exceptional, normal zero"] += 1
                fibres[s, sigma] += 1
        if not independent:
            if sigma == 1:
                baseline = hits
            assert hits == baseline
    # Independent fibres fix t and sigma, leaving L/p equally spaced alpha values.
    # Exceptional fibres fix sigma, leaving L translated values. Both bounds agree.
    assert all(count * p*Y*B <= 4*L for count in fibres.values())
    for choices in witnesses.values():
        s0 = next(iter(choices))
        for s in choices:
            diff = tuple(i-j for i, j in zip(s, s0))
            assert any(diff == tuple(k*x for x in r) for k in range(-3, 4))
        assert len(choices) <= 4


def check_four():
    tally = Counter()
    cases = 0
    for r in combinations([x for x in range(-4, 5) if x], 3):
        if gcd(*r) != 1:
            continue
        for p in (3, 5, 7):
            for g, Y in product((1, 2, p), (2, 3)):
                check_displacements(r, p, g, Y, tally)
                cases += 1
    assert len(tally) == 4
    print("Exact circle tests for (C):", cases, "cases. Midpoint counts:", dict(tally))


def value(form, x, y, p):
    a, b, c = form
    return (a*x*x + b*x*y + c*y*y) % p


def check_directions():
    cases = 0
    for p in (3, 5, 7):
        residues = range(p)
        forms = list(product(residues, repeat=3))
        # Direct projective test, independent of the discriminant formula.
        anisotropic = [all(value(q, 1, y, p) for y in residues) and value(q, 0, 1, p) != 0
                       for q in forms]
        prob = Fraction(sum(anisotropic), len(forms))
        assert prob == Fraction((p-1)**2, 2*p*p)
        functions = [
            [0]*p,
            [1]*p,
            [int(x == 1) for x in residues],
            [int(x == 0) for x in residues],
            [101] + [x*x % 5 for x in range(1, p)],
        ]
        # Counterexample to the parallel sum bound if we forget to erase F(0).
        # For a point mass at zero, sum_a B(a)=(p-1)/p and 2p mu^2=2/p.
        if p >= 5:
            assert Fraction(p-1, p) > Fraction(2, p)
        for H in (1, p-1, p, p+1):
            # Use n^2 m_D as the weight. Distinct integer lifts can share a residue.
            C = 4
            W = Counter()
            multiplicities = Counter()
            for x, y in product(range(-H, H+1), repeat=2):
                if x % p or y % p:
                    W[x % p, y % p] += 1 + (2*x-y) % C
                    multiplicities[x % p, y % p] += 1
            if H >= p:
                assert max(multiplicities.values()) * p*p <= 9*H*H
            else:
                for x, y in W:
                    assert sum(multiplicities[a*x % p, a*y % p] for a in range(1, p)) <= 9*H
            mass = sum(W.values())
            for g in (1, 2):
                # Histograms for the p^3 actual draws include isotropic forms.
                samples = []
                for q in forms:
                    hist = [0]*p
                    for (x, y), weight in W.items():
                        hist[g*g*value(q, x, y, p) % p] += weight
                    samples.append(hist)
                for raw in functions:
                    f = [0, *raw[1:]]
                    mu = Fraction(sum(f), p)
                    raw_mu = Fraction(sum(raw), p)
                    K = max(f)
                    pair = {a: Fraction(sum(f[x]*f[a*a*x % p] for x in residues), p)
                            for a in range(1, p)}
                    assert max(pair.values()) <= K*mu
                    assert sum(pair.values()) <= 2*p*mu*mu
                    pred = sum(w * W[a*x % p, a*y % p] * (pair[a]-mu**2)
                               for (x, y), w in W.items() for a in pair)
                    sums = [sum(u*v for u, v in zip(hist, f)) for hist in samples]
                    assert sum(sums) == len(forms)*mass*mu
                    var = Fraction(sum(s*s for s in sums), len(forms)) - (mass*mu)**2
                    assert var == pred
                    # Explicit D1 constants from 9H^2 possible first vectors.
                    bound = (162*C*C*H**4 * mu**2 / p if H >= p
                             else 81*C*C*H**3 * K*mu)
                    assert var <= bound
                    # Direct anisotropic average with the original function.
                    excess = 0
                    for ok, hist, total in zip(anisotropic, samples, sums):
                        if ok:
                            assert hist[0] == 0
                            assert total == sum(u*v for u, v in zip(hist, raw))
                            excess += max(0, total - mass*raw_mu)
                    assert (Fraction(excess, sum(anisotropic)))**2 * prob <= var
                    cases += 1
    print("Direction variance and anisotropic excess:", cases,
          "cases, including zero-supported raw functions and repeated residues.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions when running these checks.")
    check_shells()
    check_four()
    check_directions()
