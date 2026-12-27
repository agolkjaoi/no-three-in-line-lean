"""Run python -E -B -S check_refine.py. No external files are needed.

Exact finite tests for the Part B refinement argument. These exercise
the two positive interior nodes, primitive slope counting with integer
multipliers and thinning of signed radial runs. No asymptotic conclusion
or angular certificate is verified by these examples.
"""
from fractions import Fraction as F
from itertools import combinations, combinations_with_replacement, product
from math import gcd


ENDPOINTS = (F(0), F(1, 7), F(1, 4), F(1, 3), F(1, 2), F(2, 3), F(5, 6), F(1))
INTERVALS = [(a, b, left, right) for a, b in combinations(ENDPOINTS, 2)
             for left, right in product((False, True), repeat=2)]
INTERVALS += [(a, a, True, True) for a in ENDPOINTS]


def inside(interval, t):
    a, b, left, right = interval
    return (a < t or (left and a == t)) and (t < b or (right and t == b))


def mesh(cuts):
    """Use different quadratic coefficients on adjacent original bins."""
    pieces = []
    nodes = []
    for i, (l, r) in enumerate(zip(cuts, cuts[1:])):
        p, q, s = i+1, 2-3*i, (-1)**i*(i+3)
        pieces.append((l, r, p, q, s))
        refined = [l, *(x for x in ENDPOINTS if l < x < r), r]
        for a, b in zip(refined, refined[1:]):
            pair = (((3*a+b)/4, 4*(b-a)/7), ((a+5*b)/6, 3*(b-a)/7))
            for degree in range(3):
                assert sum(w*t**degree for t, w in pair) == (
                    b**(degree+1)-a**(degree+1))/(degree+1)
            for t, w in pair:
                assert a < t < b and w > 0
                nodes.append((t, w, w*(p + t*(q + t*s))))

    # Direct integral on the original bins, independently of the refinement.
    def integral(lo, hi):
        out = F(0)
        for l, r, p, q, s in pieces:
            a, b = max(l, lo), min(r, hi)
            if a < b:
                out += p*(b-a) + q*(b*b-a*a)/2 + s*(b**3-a**3)/3
        return out

    active = [(i, {k for k, (t, _, _) in enumerate(nodes) if inside(i, t)})
              for i in INTERVALS]
    # The diagonal also tests each single indicator. Endpoints have zero
    # weight, even if their inclusion changes a primitive count below.
    exact = {(a, b): integral(a, b) for a, b in product(ENDPOINTS, repeat=2)}
    for (i, ix), (j, jx) in product(active, repeat=2):
        a, b = max(i[0], j[0]), min(i[1], j[1])
        both = ix & jx
        assert sum(nodes[k][1] for k in both) == max(0, b-a)
        assert sum(nodes[k][2] for k in both) == exact[a, b]
    return len(nodes)


def quadrature():
    cuts = [(F(0), F(1)),
            (F(0), F(1, 5), F(1, 2), F(7, 13), F(13, 14), F(1)),
            tuple(F(j, 9) for j in range(10))]
    sizes = [mesh(c) for c in cuts]
    print(f"PASS meshes {sizes}, {len(INTERVALS)**2 * len(cuts)} ordered interval pairs")


def slopes():
    heights = (1, 2, 5, 11, 16)
    multipliers = (1, 2, 3, 5)
    bound = max(heights)*max(multipliers)
    grid = [(h, j, F(j, h)) for h in range(1, bound+1) for j in range(1, h)]
    harmonic, squares = [F(0)], [F(0)]
    for h in range(1, bound+1):
        harmonic.append(harmonic[-1]+F(1, h))
        squares.append(squares[-1]+F(1, h*h))

    singleton_hits = 0
    for i in INTERVALS:
        length = i[1]-i[0]
        allowed = {(h, j) for h, j, t in grid if inside(i, t)}
        totals = [0]*(bound+1)
        for h, j in allowed:
            totals[h] += 1
        prefix = [F(0)]
        for h in range(1, bound+1):
            assert totals[h] <= h*length+1
            prefix.append(prefix[-1]+F(totals[h], h*h))
        for H, K in product(heights, multipliers):
            primitive = [(h, j) for h, j in allowed if h <= H and gcd(h, j) == 1]
            scaled = {(m*h, m*j) for h, j in primitive for m in range(1, K+1)}
            assert len(scaled) == K*len(primitive) and scaled <= allowed
            lhs = squares[K]*sum(F(1, h*h) for h, _ in primitive)
            assert lhs == sum(F(1, h*h) for h, _ in scaled)
            assert lhs <= prefix[K*H] <= length*harmonic[K*H]+squares[K*H]
            singleton_hits += length == 0 and lhs > 0
    assert singleton_hits > 0
    print(f"PASS {len(INTERVALS)*len(heights)*len(multipliers)} slope tests, "
          f"{singleton_hits} positive singleton cases")


def radial():
    # Any choice of endpoints on a consecutive signed run yields a
    # half-open integer interval [a,b), possibly empty or crossing zero.
    cases = sharp = 0
    for n in range(1, 13):
        for a, b in combinations_with_replacement(range(-n, n+1), 2):
            run = range(a, b)
            for h in range(1, n+3):
                count = sum(j % h == 0 for j in run)
                adjacent = max(len(run)-1, 0)
                assert count <= F(adjacent, h) + 1
                assert F(count, n) <= F(len(run), n)/h + F(1, n)
                cases += 1
                sharp += h > 1 and count > 1 and h*(count-1) == adjacent
    assert sharp > 0
    print(f"PASS {cases} signed run tests, {sharp} nontrivial adjacent-pair equalities")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    quadrature()
    slopes()
    radial()
