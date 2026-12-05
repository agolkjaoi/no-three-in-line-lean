"""Compare both continuous arrival orders at the same root with the same density."""
import argparse
from fractions import Fraction
import json
from math import isqrt
from pathlib import Path

import numpy as np

Q = 1_000_000
ROOT = (290_500, 278_000)
ANGLES = 1024
INTERVALS = 8000
D = Fraction(30397, 50000)


def correction_floor(nodes, x, y):
    """Evaluate the piecewise affine correction in units of 1/Q, rounded down."""
    size = len(nodes) - 1
    i = np.minimum(size * x // Q, size - 1)
    j = np.minimum(size * y // Q, size - 1)
    a, b = size * x - i * Q, size * y - j * Q
    common = np.minimum(a, b)
    return ((Q - np.maximum(a, b)) * nodes[i, j]
            + (a - common) * nodes[i + 1, j]
            + (b - common) * nodes[i, j + 1]
            + common * nodes[i + 1, j + 1]) // Q


def compare(data):
    heights = np.array(data["heights"], np.int64)
    nodes = np.array(data["clock"], np.int64)
    assert heights.shape == (20, 20) and nodes.shape == (21, 21)
    assert np.array_equal(heights, heights.T) and np.array_equal(nodes, nodes.T)
    assert 0 <= heights.min() <= heights.max() < 100_000 and np.abs(nodes).max() < 200_000
    assert data["height_denominator"] == 10_000 and data["clock_denominator"] == Q
    assert Q % INTERVALS == 0 and INTERVALS % 20 == 0
    assert all(20 * t % Q for t in ROOT) and heights[20 * ROOT[0] // Q, 20 * ROOT[1] // Q] > 0
    slope_bound = (len(nodes) - 1) * int(np.abs(np.diff(nodes, axis=0)).max())
    sqrt_lo = np.fromiter((isqrt(t * Q) for t in range(Q + 1)), np.int64, count=Q + 1)
    sqrt_hi = sqrt_lo + (sqrt_lo * sqrt_lo < np.arange(Q + 1, dtype=np.int64) * Q)
    x0, y0 = ROOT
    flat_time = int(sqrt_lo[x0] + sqrt_lo[y0])
    warped_time = int(sqrt_hi[x0] + sqrt_hi[y0] + correction_floor(nodes, x0, y0) + 1)
    x = np.arange(INTERVALS, dtype=np.int64) * (Q // INTERVALS)
    X = x + Q // INTERVALS
    cells = 20 * x // Q
    flat_squares = warped_squares = 0
    for px, py in [ROOT, ROOT[::-1]]:
        for sign in (1, -1):
            for k in range(ANGLES):
                left, right = sorted((sign * k, sign * (k + 1)))
                # Enclose every line in the angular bin over each primary interval.
                values = ((x - px) * left, (X - px) * left, (x - px) * right, (X - px) * right)
                lo = py + np.minimum.reduce(values) // ANGLES
                hi = py - ((-np.maximum.reduce(values)) // ANGLES)
                inside = (lo >= 0) & (hi <= Q)
                meets = (hi >= 0) & (lo <= Q)
                y, Y = np.clip(lo, 0, Q), np.clip(hi, 0, Q)
                j, J = np.minimum(19, 20 * y // Q), np.minimum(19, 20 * Y // Q)
                assert np.all(J - j <= 1)
                low = np.minimum(heights[cells, j], heights[cells, J])
                high = np.maximum(heights[cells, j], heights[cells, J])
                # The lower sum counts rectangles lying entirely before the root.
                earlier = sqrt_hi[X] + sqrt_hi[Y] < flat_time
                # The upper sum counts every rectangle with a possible earlier donor.
                variation = (slope_bound * (X - x + Y - y) + Q - 1) // Q
                correction = correction_floor(nodes, x, y) - variation
                possible = sqrt_lo[x] + sqrt_lo[y] + correction <= warped_time
                flat_squares += int(low[inside & earlier].sum()) ** 2
                warped_squares += int(high[meets & possible].sum()) ** 2
    factor = D / (2 * ANGLES * (10_000 * INTERVALS) ** 2)
    return flat_squares * factor, warped_squares * factor


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", nargs="?", type=Path, default=Path(__file__).with_name("input.json"))
    data = json.loads(parser.parse_args().input.read_text(encoding="ascii"))
    lower, upper = compare(data)
    assert lower > Fraction(12846, 10000) and upper < Fraction(9844, 10000)
    print("Square-root order, risk at least", lower)
    print("Warped order, risk at most", upper)
    row_load = Fraction(max(map(sum, data["heights"])), 20 * data["height_denominator"])
    assert row_load == Fraction(198613, 100000)
    diagonal_load = Fraction(sum(data["heights"][i][9-i] for i in range(10)),
                             20 * data["height_denominator"])
    assert diagonal_load == Fraction(24827, 12500) == max(map(Fraction, data["capacities"]))
    print("Capacity on x+y=1/2", diagonal_load)
    print("Strict mass ceiling for uniform scaling", 2 * Fraction(data["mass"]) / diagonal_load)
