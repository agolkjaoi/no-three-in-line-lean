"""Exact table checks independent of NumPy and the geometric solver.

Use slope-change events at the four projected corners of each cell.
This script does not read or evaluate the angular subdivision trees.
"""
from ast import literal_eval
from fractions import Fraction as Q
from io import BytesIO
from math import gcd
from struct import unpack
from zipfile import ZipFile

from check_quadratic import DEFAULT, M, GROUPS, read_widths, candidate_bytes

N = 160


def read_table(z, name, side):
    blob = z.read(name + ".npy")
    assert blob[:8] == b"\x93NUMPY\x01\x00"
    start = 10 + int.from_bytes(blob[8:10], 'little')
    assert literal_eval(blob[10:start].decode('ascii').strip()) == {
        'descr': '<i8', 'fortran_order': False, 'shape': (side, side)}
    a = unpack(f"<{side*side}q", blob[start:])
    matrix = [a[x*side:(x+1)*side] for x in range(side)]
    assert list(zip(*matrix)) == matrix
    return matrix


def maximum(G, b, h):
    k = abs(h)
    changes = [0] * (N*(b+k)+1)
    for x, row in enumerate(G):
        for y, value in enumerate(row):
            r = b*y + (k*x if h < 0 else k*(N-1-x))
            changes[r] += value
            changes[r+b] -= value
            changes[r+k] -= value
            changes[r+b+k] += value
    height = slope = peak = 0
    for change in changes:
        height += slope
        assert height >= 0
        peak = max(peak, height)
        slope += change
    assert height == slope == 0
    return Q(peak, b*k*M*N)


def main():
    with ZipFile(BytesIO(candidate_bytes(DEFAULT))) as z:
        G, T, U, S = [read_table(z, name, N+(name != 'G')) for name in 'GTUS']
    assert min(map(min, G)) >= 0
    axes = Q(max(map(sum, G)), M*N)
    tail = Q(max(map(max, G)), 6*M)
    peaks = {(b, h): maximum(G, b, h) for b in range(1, 6)
             for h in range(-b, b+1) if h and gcd(b, h) == 1}
    assert len(peaks) == 20
    assert max(peaks.values()) == Q(319938318399637, 160000000000000)
    assert max(max(peaks.values()), tail) < axes == Q("1.99961453108835") < 2
    threshold = 978*10**9
    roots = [0]*3
    for x in range(N):
        for y in range(N):
            square = [(x+i, y+j) for i in (0, 1) for j in (0, 1)]
            if min(T[i][j] for i, j in square) < threshold:
                assert all(S[i][j] == T[i][j] for i, j in square)
            else:
                assert min(S[i][j] for i, j in square) >= threshold
            for sign in (0, 1):
                triangle = [(x, y), (x+1-sign, y+sign), (x+1, y+1)]
                lo = min(T[i][j] for i, j in triangle) < threshold
                hi = max(T[i][j] for i, j in triangle) >= threshold
                if lo:
                    assert len({U[i][j] for i, j in triangle}) > 1
                if hi:
                    assert len({S[i][j] for i, j in triangle}) > 1
                if G[x][y] and (x > y or (x == y and not sign)):
                    roots[int(hi) + int(hi and lo)] += 1
    assert roots == [3603, 20111, 235]
    w = read_widths(DEFAULT)
    assert all(max(w[j] for j in group) <= 2*min(w[j] for j in group) for group in GROUPS)
    alpha = 1 - Q(2*max(w), M)
    r = alpha/8
    assert 3*r < 4*r < alpha and 2*r < alpha-4*r and r < alpha/4
    print("Exact load maxima", axes, max(peaks.values()), tail)
    print("Clocks on 51200 triangles. Positive roots up to transposition", roots)
    print("Common pruning exponent", r)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without optimization.")
    main()
