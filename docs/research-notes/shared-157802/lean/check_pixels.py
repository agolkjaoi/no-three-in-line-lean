"""Run python -E -B -S check_pixels.py with the pinned candidate.npz.

This external finite check uses integer ticks in cell coordinates. It
tests full continuum chord bounds before wall deletion, including both
coordinate orders. Midpoint sampling tests are small cases only. It does
not verify angular trees or derive a discrete bound for all board sizes.
The path defaults to check_data.DEFAULT. An optional argument selects
another copy of the pinned NPZ file.
"""
from collections import Counter
from fractions import Fraction as F
from hashlib import sha256
from io import BytesIO
from math import gcd
from pathlib import Path
import re
import sys
from zipfile import ZipFile

from check_data import DEFAULT, PIN, array

N, SCALE = 160, 10**12
LIMIT = 2 - F(1, 10000)


def read(path):
    buf = path.read_bytes()
    assert sha256(buf).hexdigest() == PIN
    with ZipFile(BytesIO(buf)) as z:
        g = array(z, "G", (N, N), N*N)
    assert 0 <= min(g) <= max(g) <= 9*SCALE
    mass = F(sum(g), N*N*SCALE)
    src = Path(__file__).resolve().parent / "NTL157" / "Assembly.lean"
    pair, = re.findall(r"^def tableMass : ℝ := (\d+) / (\d+)$", src.read_text("utf8"), re.M)
    assert mass == F(*map(int, pair))
    print(f"PASS {len(g)} pixels, range [{F(min(g), SCALE)}, {F(max(g), SCALE)}], mass {mass}")
    return [g[i:i+N] for i in range(0, len(g), N)]


def chords(g, b, h):
    """All knots of the projection bY-hX for (b,h), including endpoints.

    For one cell the overlap at integer offset t from its minimum
    projection is the length of [0,b] intersected with [t-k,t].
    Count its unit intervals by a+c+1=t with 0<=a<b and 0<=c<k.
    Deposit these lengths directly, without a slope recurrence.
    """
    k = abs(h)
    offsets = Counter(a+c+1 for a in range(b) for c in range(k))
    assert sum(offsets.values()) == b*k
    first = min(0, -h*N)
    ticks = [0]*(1 + N*(b+k))
    for x, column in enumerate(g):
        start = min(-h*x, -h*(x+1)) - first
        for y, value in enumerate(column):
            base = start + b*y
            for t, length in offsets.items():
                ticks[base+t] += value*length
    assert ticks[0] == ticks[-1] == 0
    assert sum(ticks) == b*k*sum(map(sum, g))
    return [F(t, N*SCALE*b*k) for t in ticks]


def loads(g):
    # First array index is X. Before any erasure a boundary-parallel
    # axis uses the half-open strip to its right or above, or no strip.
    rows = [F(sum(row), N*SCALE) for row in zip(*g)]
    cols = [F(sum(col), N*SCALE) for col in g]
    assert max(rows + cols) <= LIMIT
    print(f"PASS {N} rows and {N} columns, maxima {max(rows)} and {max(cols)}")
    peaks, knots = {}, 0
    for b in range(1, 5):
        for h in range(-4, 5):
            if h and gcd(b, h) == 1:
                values = chords(g, b, h)
                knots += len(values)
                peaks[b, h] = max(values)
                assert peaks[b, h] <= LIMIT, (b, h, peaks[b, h])
    assert len(peaks) == 22
    peak = max(peaks.values())
    winners = [d for d in peaks if peaks[d] == peak]
    print(f"PASS {knots} knots in {len(peaks)} non-axis directions, peak {peak} at {winners}")
    assert F(9, 5) <= LIMIT  # Parameter length <= 1/height for all remaining chords.
    print(f"PASS continuum capacity <= {LIMIT}, including heights >= 5")


def midpoints():
    # Model the midpoint convention and lower count in TunePixel.
    # n=80 puts all centers on partition lines. Deleting these points
    # must be accounted for separately from the lower count.
    sizes = (1, 80, 159, 160, 161, 479, 480, 481, 800, 801, 997)
    for n in sizes:
        projected = [divmod(N*(2*x+1), 2*n) for x in range(n)]
        counts = Counter(i for i, _ in projected)
        assert all(0 <= i < N for i in counts)
        assert min(counts[i] for i in range(N)) >= max(0, n//N-2)
        walls = sum(r == 0 for _, r in projected)
        # Sites on any internal vertical or horizontal wall.
        assert n*n - (n-walls)**2 <= 2*(N-1)*n
        if n == 80:
            assert walls == n
    print(f"PASS midpoint and axis-wall examples on {len(sizes)} board sizes")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    if len(sys.argv) > 2:
        raise SystemExit("Usage: python -E -B -S check_pixels.py [candidate.npz]")
    loads(read(Path(sys.argv[1]) if len(sys.argv) == 2 else DEFAULT))
    midpoints()
