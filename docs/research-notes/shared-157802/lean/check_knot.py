"""Check the fixed Lean columns against the corrected NPZ, then compare
packed projections with direct interval counting. No Lean or NumPy needed.
This does not replay angular enclosures. Run with assertions enabled.
"""
from hashlib import sha256
from io import BytesIO
from math import gcd
from pathlib import Path
import re
import sys
from zipfile import ZipFile

from check_data import DEFAULT, HERE, PIN, array
from check_pixels import chords

N, Q = 160, 10**12
LOW, B, H = 9*Q+1, 1 << 64, 1 << 63
LIMIT = 319984000000000
MASS = 40397312000256090


def literal(text, start, n):
    assert text.count(start) == 1
    content, tail = text.split(start)[1].split("]", 1)
    assert tail.startswith("\n")
    words = [s.strip() for s in content.split(",")]
    assert len(words) == n and all(re.fullmatch(r"0x[0-9a-f]+", s) for s in words)
    return [int(s, 16) for s in words]


def decode(words, base, bias, expected):
    n = len(words)
    assert len(expected) == n*n
    out = []
    for x, word in enumerate(words):
        col = []
        for y in range(n):
            word, v = divmod(word, base)
            assert v-bias == expected[x*n+y], (x, y)
            col.append(v-bias)
        assert word == 0
        out.append(col)
    return out


def inputs(path):
    data = path.read_bytes()
    assert sha256(data).hexdigest() == PIN
    src = HERE/"NTL157"
    gs = (src/"KnotData.lean").read_text("utf8")
    fs = (src/"KnotFields.lean").read_text("utf8").split("def fields : Fields where\n")
    assert len(fs) == 2
    with ZipFile(BytesIO(data)) as z:
        g = decode(literal(gs, "def words : List ℕ := [", N), LOW, 0,
                   array(z, "G", (N, N), N*N))
        T, U, S = (decode(literal(fs[1], "  "+k+" := [", N+1), 1 << 49, 1 << 48,
                          array(z, k, (N+1, N+1), (N+1)**2)) for k in "TUS")
    assert sum(map(sum, g)) == MASS
    print("PASS 103,363 entries of G,T,U,S and exact raw mass", MASS)
    for key, f in zip("GTUS", (g, T, U, S)):
        n = len(f)
        assert all(f[i][j] == f[j][i] for i in range(n) for j in range(n)), key
        if key != "G":
            for i in range(N):
                for j in range(N):
                    for d in (0, 1):
                        assert not (f[i][j] == f[i+1][j+1] == f[i+d][j+1-d]), (key, i, j, d)
    print("PASS exact transposition for four arrays and nonconstant clocks on all 51,200 triangles")
    same = high = 0
    for x in range(N):
        for y in range(N):
            corners = [(i, j) for i in (x, x+1) for j in (y, y+1)]
            if all(T[i][j] == S[i][j] for i, j in corners):
                same += 1
            else:
                assert all(min(T[i][j], S[i][j]) >= 978000000000 for i, j in corners)
                high += 1
    assert same+high == N*N
    print("PASS corner alternatives, equality first", same, "remaining high", high)
    return g


def rep(n):
    return (B**n-1)//(B-1)


def pack(g, rev, b, k):
    return sum(sum(v << (64*b*y) for y, v in enumerate(col))
               << (64*k*(159-x if rev else x)) for x, col in enumerate(g))


def guarded(z, expected, cap):
    n = len(expected)
    assert 0 <= max(expected) <= cap < H
    assert z == sum(v << (64*q) for q, v in enumerate(expected))
    mask = rep(n)*H

    def flags(limit):
        return (z + rep(n)*(H-1-limit)) & mask

    assert flags(cap) == 0
    # Put the threshold one unit below the maximum and check every flag.
    peak = max(expected)
    assert peak > 0
    assert flags(peak-1) == sum(H << (64*q) for q, v in enumerate(expected) if v == peak)


def main():
    if not __debug__ or len(sys.argv) > 2:
        raise SystemExit("Run python -E -B -S check_knot.py [candidate.npz] with assertions on.")
    g = inputs(DEFAULT if len(sys.argv) == 1 else Path(sys.argv[1]))
    assert pack(g, False, 0, 0) == MASS
    guarded(pack(g, False, 0, 1), list(map(sum, g)), LIMIT)
    guarded(pack(g, False, 1, 0), list(map(sum, zip(*g))), LIMIT)
    directions = slots = 0
    for rev in (False, True):
        for b in range(1, 5):
            for k in range(1, 5):
                if gcd(b, k) != 1:
                    continue
                z = pack(g, rev, b, k)*B*rep(b)*rep(k)
                direct = [v*N*Q*b*k for v in chords(g, b, k if rev else -k)]
                assert direct[-1] == 0 and all(v.denominator == 1 for v in direct)
                guarded(z, [v.numerator for v in direct[:-1]], LIMIT*b*k)
                directions += 1
                slots += len(direct)-1
    assert (directions, slots) == (22, 16000)
    print("PASS 320 strips, 16,000 projected knots, 22 terminal zeros and strict failure controls")


if __name__ == "__main__":
    main()
