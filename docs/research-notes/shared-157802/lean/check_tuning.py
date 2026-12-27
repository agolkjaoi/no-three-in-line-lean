"""Run python -E -B -S check_tuning.py from the project root.

Exact finite cross-check of D5 tuning. The only input is NTL157/Table.lean.
We compare powers symbolically, taking n >= 10, L = log n >= 10^100,
n^(1/10^8) >= 16 L and 256 Q D <= eta L as hypotheses. No board size
or sieve factorial is evaluated. The analytic estimates, prime existence,
CRT sampling, geometry and probabilistic deductions are outside this test.
"""
from ast import literal_eval
from collections import Counter
from fractions import Fraction as F
from itertools import product
from pathlib import Path
import re


L0, D, T, BASE = 10**100, 10**46, 10**31, 2001
TOL = F(1, 500000000000)
EPS = F(1, 10**8)
ROLES = range(21)


def inputs():
    src = (Path(__file__).resolve().parent / "NTL157" / "Table.lean").read_text("utf8")
    vec, = re.findall(r"^def widths : List ℕ := (\[[\s\d,]+\])$", src, re.M)
    den, = re.findall(r"^def F : ℕ := (\d+)$", src, re.M)
    assert int(den) * EPS == 60000
    width = [F(6*x, int(den)) for x in literal_eval(vec)]
    assert len(width) == 21
    label = [i//4+1 if i < 16 else i-11 for i in ROLES]
    assert set(label) == set(range(1, 10))
    return width, label


def layout(w, label):
    # Bertrand at ceil(n^a) gives an upper factor 2*2. Distinct
    # groups have disjoint prime intervals, since n^EPS >= 16 L.
    a = [w[label.index(c)] for c in label]
    prime = 2*2
    for i, j in product(ROLES, repeat=2):
        if label[i] == label[j]:
            assert a[i] == a[j]
        else:
            assert abs(a[i]-a[j]) >= EPS and 16*L0 > prime
    for x, y in zip(w, a):
        # M >= n^12, n^x p <= 4n. Before taking the ceiling the
        # tick count is >= n^11/4 >= 8n, so rounding costs at most 2.
        assert EPS <= x <= y and x+y <= 1 and 10**10 >= 8*prime
        # n^x p k / M in [1,2]. Compare gap, ratio and peak with
        # the powers of U = n^(1/128) in TuneGain and TuneSetup.
        assert 2*prime <= 2049 and y-x <= F(8, 128)
        assert max(2*x, x+y) <= F(112, 128) and prime <= 2048
        assert F(2, 16*L0) <= F(1, 4)  # pk/M, hence also k/M
    print("PASS 21 windows, 9 prime groups, 441 prime interval comparisons")


def triples(w, label):
    counts = Counter()
    for v, i, j in product(ROLES, repeat=3):
        c, b, a = label[v], label[i], label[j]
        d, r = min(w[i], w[j]), w[v]
        # Read the threshold from the short tests. Independently solve
        # the shift inequalities for the smallest admissible exponent.
        if a == b == c:
            lam = max(d/2, min(d, r))
            need = min(d, max(r, d/2))
        elif a == b:
            lam = need = d/2
        else:
            lam = max(d/3, min(d, r)/2)
            need = min(d/2, max(d/3, r/2))
        assert EPS <= lam == need <= d and lam+d <= 1
        assert (lam*6*10**12).denominator == 1

        # z = n^lam. W/M and V/M lie between 1/2 and 2 times
        # n^(-d) and n^(-r). Each factor J costs at most z/L.
        # The integer line count is bounded by 5 J times its radius.
        if a == b == c:
            assert lam <= min(d, r) and 2*4 < L0
            short, cap = "delete", 0
        elif a == b:
            assert 2*lam <= d
            short, cap = "shared", F(2*5*BASE*2, L0**2)
        elif 3*lam <= d:
            short, cap = "pairs", F(3*5*BASE*2, L0**3)
        else:
            assert 2*lam <= min(d, r)
            short, cap = "frequencies", F(33*5*BASE*4, L0**2)
        assert cap <= TOL**2/(432*441)

        # Bound each shift cost divided by its allowance using A >= zL.
        if a == b == c and d <= lam:
            shift = "wide"  # M/(2 A W) <= 1/L
        elif a == b == c:
            shift = "common"
            assert lam == r and d <= 2*lam
            # Q V/(2 A W) <= 2 Q/L and R = floor(BASE M/A)+1.
            # Bound R T / (BASE V) including the extra tick.
            assert 2*F(1, 4) <= 1
            assert F(2*T, L0) + F(T, BASE*10**32) <= 1
        elif d <= 2*lam:
            shift = "simple"
            assert 0 < max(abs(c-a), abs(c-b)) <= 8 and T <= L0**2
        else:
            shift = "mixed"
            assert 0 < abs(a-b) <= 8 and d <= 3*lam and r <= 2*lam
            # The second cost includes floor(log2(2A))+2 <= 4 L.
            assert T <= L0**3 and 2*4*T <= L0
        counts[short, shift] += 1
    assert sum(counts.values()) == 9261
    assert len({s for s, _ in counts}) == len({m for _, m in counts}) == 4
    print("PASS 9261 short/shift comparisons", dict(counts))


def budgets():
    # z/L >= 16 gives floor(z/L) >= z/(2L). Thus B/J <= 2 L^3.
    # ceil(zL) <= 2zL, 16 zL <= n. The relative edge debit is
    # <= 64 * 2 Q * (2 zL) * D, and B+1 >= z L^2.
    assert 16//2 >= 8 and 2 <= L0**(66-3) and 2*2 <= 16
    assert 64*2*2 <= 256 and 256*D >= 4
    assert max(16*BASE, 18*2*BASE) < L0
    # eta = 1/(10^17 (u+1)^2). Use u/(u+1) <= 1.
    assert F(2, 10**17) <= F(1, 10**16)
    # Use one factor of L even for quadratic and cubic short costs.
    short = F(441*165*BASE*4, L0)
    shifts = F(441*15, T)
    margin = F(1, 2*10**9)/16  # Partner.margin divided by L
    partner = F(882*324*81*4, D)/margin
    exceptions = F(21*2*729*(10*4+32) + 1458*4*4, D)/margin
    omitted = F(11*(441*1458+1296*4), D)/margin
    unit = TOL**2/864
    assert max(short, shifts, partner) <= 2*unit
    assert max(exceptions, omitted) <= unit
    assert F(10368, 10**16) <= margin
    print("PASS rounding, sieve padding, short, shift, partner and tail budgets")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions must be enabled")
    widths, labels = inputs()
    layout(widths, labels)
    triples(widths, labels)
    budgets()
