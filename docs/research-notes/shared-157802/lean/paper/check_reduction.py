"""Exact finite cross-checks for REDUCTION.md. Standard library only."""

from fractions import Fraction as Q
from io import BytesIO
from itertools import product
from math import gcd
from pathlib import Path
from struct import unpack
from ast import literal_eval
from zipfile import ZipFile
import sys
from check_quadratic import DEFAULT, candidate_bytes, read_widths, GROUPS, ROLES, M, F, scaled_discount, require


def arithmetic(path):
    w = read_widths(path)  # also checks the SHA256 of the complete inner archive
    with ZipFile(BytesIO(candidate_bytes(path))) as inner:
        data = inner.read("G.npy")
    require(data[:8] == b"\x93NUMPY\x01\x00", "Unexpected density format")
    pos = 10 + int.from_bytes(data[8:10], "little")
    hdr = literal_eval(data[10:pos].decode("ascii").strip())
    require(hdr["shape"] == (160, 160) and hdr["descr"] == "<i8", "Density layout")
    G = unpack("<25600q", data[pos:])
    mass = Q(sum(G), len(G) * M)
    require(min(G) >= 0 and mass-Q("1.57802") == Q(25609, 2560000000000000),
            "Unexpected mass")
    e_max = max(Q(w[group[0]]+w[i], M) for group in GROUPS for i in group)
    discounts = [Q(scaled_discount(w, v, x, y), F) for v, x, y in product(ROLES, repeat=3)]
    th = s = chi = (1-e_max)/8
    ka = 4*chi
    require(0 < Q("0.00000001") < min(discounts), "Coefficient cushion")
    require(0 < ka < min(1-e_max, 1-max(discounts)), "kappa")
    require(0 < 3*th < ka and 0 < 2*s < 1-e_max-ka, "line exponents")
    require(0 < chi <= min(th, s) and 4*chi < 1-e_max, "sweep exponent")
    require(all(0 < w[i] <= w[group[0]] for group in GROUPS for i in group), "width")
    print(f"Mass {mass}, e_max {e_max}, auxiliary exponents OK")


def resonance():
    count = 0
    for v, x, y in product(range(1, 10), repeat=3):
        if x == y:
            continue
        for b in range(1, 10):
            for i in range(-b, b):
                if not i or gcd(i, b) != 1 or (b-i)*v - b*x + i*y:
                    continue
                numerator = (b-i)*v*v - b*x*x + i*y*y
                require(numerator == b*(x-v)*(y-x), "Phase identity")
                require(0 < 2*abs(numerator) < 2001, "Non-resonance")
                count += 1
    require(count == 268, "Resonance cases")
    print(f"Non-resonance checked for {count} zero-frequency cases")


def primitive():
    # A test function with two jumps, including samples at both discontinuities.
    N = 80
    total = [Q(0)]
    prim = [Q(0)]
    for h in range(1, N+1):
        total.append(total[-1])
        prim.append(prim[-1])
        for j in range(1, h):
            val = Q(1 + 2*(3*j >= h) + (4*j <= 3*h), h*h)
            total[-1] += val
            if gcd(j, h) == 1:
                prim[-1] += val
        require(total[h] == sum(prim[h//r]/(r*r) for r in range(1, h+1)), "Gcd grouping")
    print(f"Exact primitive decomposition at {N} cutoffs")


def pivot_identity():
    """Integrate the original U filter and, separately, each planted residual.

    Run the fixed-prime identity twice. Also stress-test a mixture of primes. Use
    a synthetic line threshold inducing correlations between the deletions.
    The second evaluation integrates on the disjoint lifted pivot windows.
    """
    n_windows = 0
    total = planted = Q(0)
    for p, prob in [(3, Q(1, 3)), (5, Q(2, 3))]:
        P = p*7
        primes = [p, 7, 7, p, p]
        radii = [Q(1, 4), Q(1, 3), Q(1, 4), Q(1, 5), Q(1, 3)]
        base = [Q(j+2, 50) for j in range(5)]
        centers = [Q(-1, 10), Q(17, 8), Q(1, 8), Q(9, 4), Q(0)]
        cuts = {Q(0), Q(P)}
        for mod, r, c in zip(primes, radii, centers):
            for j in range(P//mod):
                cuts.update(((c+j*mod-r) % P, (c+j*mod+r) % P))

        def moment(t, z=None):
            result = []
            for mod, r, c, m in zip(primes, radii, centers, base):
                passes = min((t-c) % mod, (c-t) % mod) <= r
                result.append(m*mod/(2*r) if passes else Q(0))
            keep = [True]*5
            for line in ((0, 2, 4), (1, 3)):
                if sum(result[i] for i in line) > Q(2):
                    for i in line:
                        keep[i] = False
            if z is None:
                return sum(m for m, ok in zip(result, keep) if ok)
            require(result[z] > 0, "Pivot missing")
            return int(keep[z])

        def integral(left, right, z=None):
            knots = [left] + sorted(x for x in cuts if left < x < right) + [right]
            return sum((b-a)*moment((a+b)/2, z) for a, b in zip(knots, knots[1:]))

        original = integral(Q(0), Q(P))/P
        recombined = Q(0)
        for i, (mod, r, c, m) in enumerate(zip(primes, radii, centers, base)):
            survival = Q(0)
            for j in range(P//mod):
                a = (c+j*mod-r) % P
                survival += integral(a, min(a+2*r, P), i)
                if a+2*r > P:
                    survival += integral(0, a+2*r-P, i)
                n_windows += 1
            recombined += m*survival/(2*r*(P//mod))
        require(0 < original <= sum(base) and original == recombined, "Mass weighting")
        require((original == sum(base)) == (p == 3), "Expected deletion only at prime 5")
        total += prob*original
        planted += prob*recombined
    require(total == planted, "Prime mixture")
    print(f"Reweighted pivot identity on {n_windows} lifted windows, exact mean {total}")


if __name__ == "__main__":
    arithmetic(Path(sys.argv[1]) if len(sys.argv) == 2 else DEFAULT)
    resonance()
    primitive()
    pivot_identity()
