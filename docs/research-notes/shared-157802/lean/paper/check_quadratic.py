"""Small exact checks for QUADRATIC.md. Read only the archived width vector.

Usage: python -B -S check_quadratic.py [path/to/ntl_157802_full_replay_20261225.zip]
No code from the verifier is loaded. Python integers have unbounded precision.
"""

from ast import literal_eval
from hashlib import sha256
from io import BytesIO
from math import isqrt
from pathlib import Path
from struct import unpack
import sys
from zipfile import ZipFile


DEFAULT = Path(__file__).resolve().with_name("candidate.npz")
TABLE_SHA256 = "eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049"
M, F, R = 10**12, 6 * 10**12, 1 << 24
K = F + F // 10**8
ROLES = range(21)
GROUPS = [list(range(i, i + 4)) for i in range(0, 16, 4)] + [[i] for i in range(16, 21)]
LABEL = {i: c for c, group in enumerate(GROUPS) for i in group}


def require(truth, description):
    if not truth:
        raise ValueError(description)


def candidate_bytes(path):
    if path.suffix.lower() == ".npz":
        raw = path.read_bytes()
    else:
        with ZipFile(path) as archive:
            raw = archive.read("extended/candidate.npz")
    require(sha256(raw).hexdigest() == TABLE_SHA256, "Unexpected candidate")
    return raw


def read_widths(path):
    raw = candidate_bytes(path)
    with ZipFile(BytesIO(raw)) as table:
        data = table.read("W.npy")
    require(data[:8] == b"\x93NUMPY\x01\x00", "Expected NPY v1")
    pos = 10 + int.from_bytes(data[8:10], "little")
    metadata = literal_eval(data[10:pos].decode("ascii").strip())
    require(metadata == {"shape": (21,), "fortran_order": False, "descr": "<i8"},
            "Unexpected width layout")
    return unpack("<21q", data[pos:])


def scaled_discount(w, v, i, j):
    """The three cases of the discount defined in PROOF.md, scaled by F."""
    t = min(w[i], w[j])
    u = w[v]
    if LABEL[i] != LABEL[j]:
        return max(2 * t, 3 * min(t, u))
    if LABEL[i] != LABEL[v]:
        return 3 * t
    return max(3 * t, 6 * min(t, u))


def prefix_terms(w, v):
    """Yield each nonzero weight and the support of its square."""
    u = w[v]
    for c, support in [(None, list(ROLES)), *enumerate(GROUPS)]:
        def phi(t):
            if c is None:
                return max(2 * t, 3 * min(t, u))
            if c == LABEL[v]:
                return 3 * min(t, u)
            return min(t, 3 * max(0, t - u))

        for k, i in enumerate(support):
            nxt = w[support[k + 1]] if k + 1 < len(support) else 0
            weight = phi(w[i]) - phi(nxt)
            require(weight >= 0, "Negative prefix weight")
            if weight:
                yield weight, support[:k + 1]


def test_matrix(w, v):
    gram = [[0] * 21 for _ in ROLES]
    for weight, support in prefix_terms(w, v):
        for i in support:
            for j in support:
                gram[i][j] += weight
    for i in ROLES:
        for j in ROLES:
            require(gram[i][j] == scaled_discount(w, v, i, j), f"Discount mismatch {v,i,j}")
            require(60_000 < gram[i][j] < F // 2, f"Discount outside range {v,i,j}")
    return [[K - value for value in row] for row in gram]


def dot(x, y):
    return sum(a * b for a, b in zip(x, y))


def test_rounding(B, totals, chord):
    """Synthetic nonzero bins on the genuine matrix, including a truncated role."""
    active = [i for i in ROLES if totals[i] > 0]
    shift = 0
    while (sum(totals) >> shift) > 100_000:
        shift += 1
    h = [a >> shift for a in totals]
    require(0 < sum(h) <= 100_000, "Invalid reference")
    f = [dot(row, h) for row in B]
    q = dot(h, f)
    L = isqrt(F * q)
    require(0 < L and L * L <= F * q, "Invalid divisor")
    p = [0] * 21
    for i in active:
        p[i] = (R * f[i] + L - 1) // L
        require(0 < p[i] <= 2 * R and L * p[i] >= R * f[i], "Invalid price")
    require(all(0 <= chord[i] <= totals[i] for i in ROLES), "Invalid test chord")
    H, T = sum(h), sum(chord)
    y = [H * a - T * b for a, b in zip(chord, h)]
    qj = dot(chord, [dot(row, chord) for row in B])
    dy = dot(y, [dot([K - value for value in row], y) for row in B])
    require(dy >= 0 and H**2 * (dot(chord, f)**2 - qj * q) == dot(y, f)**2 + q * dy,
            "Quadratic identity failed")
    require(R**2 * qj <= F * dot(chord, p)**2, "Squared price bound failed")


def main(path):
    w = read_widths(path)
    require(0 < w[-1] and 2 * w[0] < M and list(w) == sorted(w, reverse=True),
            "Width order or range failed")
    require(2 * min(w) > K - F, "Cushion too large")
    margins = [3 * w[group[-1]] - 2 * w[group[0]] for group in GROUPS if len(group) > 1]
    require(len(margins) == 4 and min(margins) >= 0, "Group width condition failed")
    print("Pinned candidate verified. Non-singleton width margins:", *margins)
    fixtures = [
        ([0] * 20 + [1], [0] * 20 + [1]),
        ([600_000_000, 1] + [0] * 19, [0, 1] + [0] * 19),
        ([600_000_000] * 21, [i * 1234 for i in ROLES]),
    ]
    for v in ROLES:
        B = test_matrix(w, v)
        if v >= 18:
            for totals, chord in fixtures:
                test_rounding(B, totals, chord)
    print("All 21 pivot roles, 9261 ordered coefficients agree with the prefix sums.")
    print("3 late roles x 3 synthetic rounding examples passed. No geometric replay.")


if __name__ == "__main__":
    main(Path(sys.argv[1]) if len(sys.argv) == 2 else DEFAULT)
