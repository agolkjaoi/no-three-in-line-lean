"""Check the role matrices, exponent choices and phase offsets with rational arithmetic."""
from fractions import Fraction as F
from hashlib import sha256
from io import BytesIO
from itertools import product
from pathlib import Path
from struct import unpack
from zipfile import ZipFile
import sys

ARCHIVE_HASH = "607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe"
ROLES = range(21)
# Only equality of labels matters to the matrix. For the shifts use consecutive
# labels 1 through 9 as in the probability lemma.
LABEL = [i // 4 + 1 if i < 16 else i - 11 for i in ROLES]
ETA = F(1, 10**8)


def widths(path):
    data = path.read_bytes()
    assert sha256(data).hexdigest() == ARCHIVE_HASH
    with ZipFile(BytesIO(data)) as z:
        with ZipFile(BytesIO(z.read("extended/candidate.npz"))) as table:
            a = table.read("W.npy")
    # The input is pinned. Only its little-endian 21-entry array is supported.
    assert a[:8] == b"\x93NUMPY\x01\x00" and b"'<i8'" in a[:128] and b"(21,)" in a[:128]
    start = 10 + int.from_bytes(a[8:10], "little")
    return [F(v, 10**12) for v in unpack("<21q", a[start:])]


def discount(w, v, i, j):
    d = min(w[i], w[j])
    if LABEL[i] != LABEL[j]:
        return max(d / 3, min(w[v], d) / 2)
    if LABEL[i] != LABEL[v]:
        return d / 2
    return max(d / 2, min(w[v], d))


def inertia(matrix):
    """Congruence by symmetric elimination. Abort if a 2-by-2 pivot is needed."""
    pos = neg = 0
    while matrix:
        n = len(matrix)
        j = next((i for i in range(n) if matrix[i][i]), None)
        if j is None:
            assert not any(any(row) for row in matrix)
            return pos, neg, n
        d = matrix[j][j]
        pos += int(d > 0)
        neg += int(d < 0)
        keep = [i for i in range(n) if i != j]
        matrix = [[matrix[i][k] - matrix[i][j] * matrix[j][k] / d
                   for k in keep] for i in keep]
    return pos, neg, 0


def matrices(w):
    a = [w[LABEL.index(c)] for c in LABEL]
    assert all(0 < u <= v for u, v in zip(w, a))
    e = max(u + v for u, v in zip(w, a))
    assert e < 1
    lam = [discount(w, *p) for p in product(ROLES, repeat=3)]
    kappa, theta, s, chi = F(6, 100), F(15, 1000), F(3, 100), F(1, 100)
    assert 0 < ETA < min(lam)
    assert 0 < kappa < min(1 - e, 1 - max(lam))
    assert 0 < 3 * theta < min(kappa, 1 - e)
    assert 0 < 2 * s < 1 - e - kappa
    assert 0 < chi < min(theta, s, (1 - e) / 4)
    print("e* =", e, "min discount =", min(lam), "eta =", ETA)
    print("kappa, theta, s, chi =", kappa, theta, s, chi)
    for extra in (F(0), ETA):
        signatures = set()
        for v in ROLES:
            A = [[1 + extra - discount(w, v, i, j) for j in ROLES] for i in ROLES]
            assert all(x > 0 for row in A for x in row)
            p, m, z = inertia(A)
            assert p == 1 and p + m + z == 21
            signatures.add((p, m, z))
        print("cushion", extra, "all 21 roles, inertia (+,-,0)", sorted(signatures))


def shifts():
    q = len(set(LABEL))
    assert set(LABEL) == set(range(1, q + 1)) and q == 9
    D = 2 * (q + 1)**3 + 1
    numerators = []
    # For distinct labels m=0 determines the reduced signed fraction i/b.
    for v, x, y in product(range(1, q + 1), repeat=3):
        if len({v, x, y}) < 3:
            continue
        t = F(x - v, y - v)
        if not 0 < abs(t) <= 1:
            continue
        i, b = t.numerator, t.denominator
        assert (b - i) * v - b * x + i * y == 0 and b <= q
        r = (b - i) * v * v - b * x * x + i * y * y
        assert r == b * (x - v) * (y - x) and 0 < 2 * abs(r) < D
        numerators.append(r)
    assert len(numerators) == 268
    print("m=0, ordered distinct-label cases", len(numerators))
    for den, expected, gap in ((4, 126, F(0)), (11, 0, F(1, 11)), (D, 0, F(2, D))):
        gaps = [F(min(r % den, (-r) % den), den) for r in numerators]
        assert gaps.count(0) == expected and min(gaps) == gap
        print("denominator", den, "integral offsets", expected, "minimum distance", gap)
    # (v,x,y)=(1,2,4), (i,b)=(1,3), w_v=6d/5. Compare 2 R^(6/5)
    # to |4R - 6/D| by taking fifth powers of nonnegative numbers.
    r = F(6, D)
    R = F(1, 1000)
    assert 4 * R > r and (4 * R - r)**5 > 32 * R**6
    R = F(1, 10000)
    assert 4 * R < r and (r - 4 * R)**5 > 32 * R**6
    print("Support transition checked at R=1/1000 and R=1/10000")


if __name__ == "__main__":
    if not __debug__ or len(sys.argv) != 2:
        raise SystemExit("Run python3 -B -S independent/parameters.py ARCHIVE with assertions enabled")
    matrices(widths(Path(sys.argv[1])))
    shifts()
    print("EXACT PARAMETER CHECKS PASSED")
