"""Exact checks of the common witness in REVIEW_FILTER.md, both ranks."""

from collections import Counter
from itertools import combinations, product
from math import gcd, lcm
from check_counts import cross, norm


def count_hits(r, p, g, y, tally):
    # Test (C) directly with no slope translation, even when p divides g.
    # All breakpoints are multiples of 1/L. Test the L open cells at midpoints.
    B = 1 << (norm(r).bit_length() - 1)
    square = tuple(x*x for x in r)
    L = p*y*lcm(*r)
    d = 2*L
    for sigma in range(1, p):
        for u in range(1, d, 2):
            residual = [u*x - (d//p)*g*g*sigma*x*x for x in r]
            nearest = [(v+L)//d for v in residual]
            if not all(abs(v-d*j) <= 2*d//(p*y) for v, j in zip(residual, nearest)):
                continue
            t, alpha = divmod(p*u, d)
            s = tuple(g*g*sigma*x*x + p*j - t*x for x, j in zip(r, nearest))
            assert all(abs(d*z-alpha*x) <= 2*d//y for x, z in zip(r, s))
            ell = cross(r, s)
            assert all((x-g*g*sigma*z) % p == 0 for x, z in zip(ell, cross(r, square)))
            choices = [(a, b) for a in range(p) for b in range(1, p)
                       if all((z+a*x-g*g*b*x*x) % p == 0 for x, z in zip(r, s))]
            assert (t, sigma) in choices and norm(ell)*y <= 8*B
            if any(v % p for v in ell):
                assert len(choices) == 1
                tally["nonzero residue"] += 1
            else:
                assert sorted(b for a, b in choices) == list(range(1, p))
                if norm(ell):
                    assert norm(tuple(x//p for x in ell))*p*y <= 8*B
                    tally["nonzero multiple"] += 1
                else:
                    assert g % p == 0 or len({x % p for x in r if x % p}) == 1
                    tally["zero normal"] += 1


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions for the finite checks.")
    counts = Counter()
    for vector in combinations([i for i in range(-4, 5) if i], 3):
        if gcd(*vector) == 1:
            for prime in (3, 5, 7):
                for common, width in product((1, 2, prime), (2, 3)):
                    count_hits(vector, prime, common, width, counts)
    assert len(counts) == 3
    print("Common witness midpoint counts", dict(counts))
