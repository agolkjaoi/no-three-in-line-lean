"""Check terminal capacities and the eleven angular boxes of the 40 by 40 candidate."""
import argparse
from fractions import Fraction as F
from hashlib import sha256
import json
from pathlib import Path
import sys

import numpy as np
from numba import njit, prange, set_num_threads

HERE = Path(__file__).resolve().parent
PROOF = HERE.parents[1] / "paper" / "warped-wavefront"
sys.path.insert(0, str(PROOF))
from clock_geometry import PHI, Q, bound_time, isqrt, numerator
from verify import D_STAR, check_sieve, finite_allowance, terminal_loads


@njit(cache=True)
def earlier_length(nodes, left, right, bottom, top, px, pX, py, pY, k, n, reflected, deadline, tol):
    """Upper bound on earlier primary-coordinate length within one density cell."""
    lower = np.empty(40, np.int64)
    upper = np.empty(40, np.int64)
    pending, length = 1, 0
    lower[0], upper[0] = left, right
    while pending:
        pending -= 1
        a, b = lower[pending], upper[pending]
        dl, dr = a - pX, b - px
        y = max(bottom, py + dl * (k + int(dl < 0)) // n)
        Y = min(top, pY - (-dr * (k + int(dr > 0))) // n)
        if y > Y:
            continue
        if reflected:
            y, Y = Q - Y, Q - y
        if bound_time(nodes, a, b, y, Y, False) > deadline:
            continue
        if b-a <= tol or bound_time(nodes, a, b, y, Y, True) <= deadline:
            length += b-a
            continue
        mid = (a+b)//2
        lower[pending], upper[pending] = a, mid
        lower[pending+1], upper[pending+1] = mid, b
        pending += 2
    return length


@njit(cache=True, parallel=True)
def upper_chords(heights, nodes, box, n, tol):
    side = len(heights)
    cell = Q // side
    x, y, X, Y = box
    # Symmetry bounds both coordinate derivatives by the same nodal difference.
    difference = np.max(np.abs(nodes[1:, :] - nodes[:-1, :]))
    shift = ((len(nodes)-1) * difference * (X-x+Y-y) + PHI-1) // PHI
    sx, sy = isqrt(X*Q), isqrt(Y*Q)
    deadline = sx + int(sx*sx < X*Q) + sy + int(sy*sy < Y*Q) - ((-numerator(nodes,x,y)) // PHI) + shift
    out = np.zeros(4*n, np.int64)
    for ray in prange(4*n):
        signed_ray = np.int64(ray)
        chart, k = signed_ray // n, signed_ray % n
        reflected = chart % 2 == 1
        px, pX, py, pY = (y,Y,x,X) if chart >= 2 else (x,X,y,Y)
        if reflected:
            py, pY = Q-pY, Q-py
        lo, hi = np.empty(side+1,np.int64), np.empty(side+1,np.int64)
        for j in range(side+1):
            dl, dr = j*cell-pY, j*cell-py
            den = k if dl < 0 else k+1
            lo[j] = 0 if den == 0 else max(0, min(Q, px+dl*n//den))
            den = k if dr > 0 else k+1
            hi[j] = Q if den == 0 else max(0, min(Q, pX-((-dr*n)//den)))
        total = 0
        for j in range(side):
            a, b = lo[j], hi[j+1]
            if b <= a:
                continue
            col = side-1-j if reflected else j
            for i in range(a//cell, (b-1)//cell+1):
                height = heights[i,col]
                if height:
                    length = earlier_length(nodes, max(a,i*cell), min(b,(i+1)*cell), j*cell,
                                            (j+1)*cell, px, pX, py, pY, k, n, reflected, deadline, tol)
                    total += length*height
        out[ray] = total
    return out


def main(threads):
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    set_num_threads(threads)
    data = json.loads((HERE/"candidate.json").read_text(encoding="ascii"))
    clock = data["clock"]
    assert data["clock_denominator"] == PHI
    assert sha256(json.dumps(clock).encode()).hexdigest() == data["clock_sha256"]
    assert all(type(z) is int for table in (data["heights"],clock) for row in table for z in row)
    h, nodes = np.array(data["heights"],np.int64), np.array(clock,np.int64)
    assert h.shape == (40,40) and nodes.shape == (21,21) and data["height_denominator"] == 10000
    assert np.array_equal(h,h.T) and np.array_equal(nodes,nodes.T)
    assert 0 <= h.min() <= h.max() < 60000 and np.abs(nodes).max() < 200000
    assert Q % 40 == 0 and Q < 2**25  # Bisection depth is below 26.
    mass = F(int(h.sum()),40**2*10000)
    height = F(int(h.max()),10000)
    assert mass == F(data["mass"]) == F(12416243,8000000)
    check_sieve()
    loads = list(terminal_loads(h.tolist()).values())
    assert loads == list(map(F,data["capacities"]))
    assert max(max(loads),height/7) < F("1.995") and height/13 < F(".8")
    allowance = finite_allowance(height,clock)
    assert allowance == F(data["finite_allowance"])
    results = []
    assert len({tuple(row["box"]) for row in data["boxes"]}) == len(data["boxes"]) == 11
    for row in data["boxes"]:
        x,y,X,Y = row["box"]
        n, tol = row["bins"], row["tolerance"]
        assert 0<=x<=X<=Q and 0<=y<=Y<=Q and n==32768 and tol==32 and row["denominator"]==Q
        lines = upper_chords(h,nodes,np.array([x,y,X,Y],np.int64),n,tol)
        risk = D_STAR * F(sum(int(z)**2 for z in lines),2*n*(Q*10000)**2)
        assert risk == F(row["upper"])
        results.append(risk+allowance)
    assert max(results) == F(data["local_finite_upper"]) < 1
    print("Mass",mass,"checked boxes",len(results),"local finite risk upper",max(results))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--threads",type=int,default=3)
    main(parser.parse_args().threads)
