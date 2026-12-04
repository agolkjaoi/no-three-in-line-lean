"""Verify the finite no-three-in-line witnesses with Python 3.10+ and NumPy."""
import argparse
import gzip
import json
from collections import defaultdict
from functools import lru_cache
from itertools import combinations
from math import gcd, isqrt
from pathlib import Path

import numpy as np


DATA = Path(__file__).resolve().parent / "data"
# Board side, first ring level, independent moves, best point count, second levels.
BOARDS = {
    40037: (7, 478, 61104, (10002, 11, 28)),
    44453: (5, 493, 67688, (11108, 10, 20)),
    48149: (2, 568, 73374, (12035, 5, 8)),
}


def opposite(q, p):
    return (4*p - q[0], 4*p - q[1])


def orbit(q, p):
    return min(q, opposite(q, p))


@lru_cache(maxsize=None)
def ring(p, k):
    assert p % 12 == 1 and all(p % d for d in range(2, isqrt(p) + 1))
    squares = {x*x % p for x in range(1, p)}
    assert 0 < k < p and k not in squares
    fibres = defaultdict(list)
    for u in range(1, p):
        v = k * pow(u, -1, p) % p
        for i in range(4):
            for j in range(4):
                if i in (1, 2) and j in (1, 2):
                    continue
                x, y = u + i*p, v + j*p
                if (x+y) % 2 == int(u not in squares):
                    fibres[u].append((x, y))
    # A primitive integer line meets xy = k in at most two residue points.
    # Every triple would include a pair from the same fibre.
    for fibre in fibres.values():
        assert len(fibre) == 6
        for (x,y), (a,b) in combinations(fibre, 2):
            h = gcd(a-x, b-y)
            dx, dy = (a-x)//h, (b-y)//h
            possible = fibre
            if (dx*dy) % p:
                t = -(dx*y + dy*x) * pow(dx*dy, -1, p) % p
                if t:
                    possible = fibre + fibres[(x+t*dx) % p]
            assert sum(dx*(yy-y) == dy*(xx-x) for xx,yy in possible) == 2
    points = frozenset(q for fibre in fibres.values() for q in fibre)
    assert len(points) == 6*(p-1) and all(opposite(q,p) in points for q in points)
    return points


def directions(q, board, p):
    dx, dy = (board - np.asarray(q, dtype=np.int64)).T
    h = np.gcd(dx, dy)
    assert np.all(h > 0)
    h = np.where((dx < 0) | ((dx == 0) & (dy < 0)), -h, h)
    return (dx//h) * (8*p+1) + dy//h


def read_int_rows(name):
    with gzip.open(DATA / name, "rt", encoding="ascii") as stream:
        for line in stream:
            yield tuple(map(int, line.split(",")))


def check_points(n):
    k, _, expected, _ = BOARDS[n]
    p = (n-1)//4
    rows = list(read_int_rows(f"points-{n}.csv.gz"))
    points = set(rows)
    assert len(points) == len(rows) == expected
    assert all(0 <= x < n and 0 <= y < n and opposite((x,y),p) in points for x,y in points)
    board = np.array(rows, dtype=np.int64)
    for q in points - ring(p,k):
        if q <= opposite(q,p):
            rays = directions(q, board[np.any(board != q, axis=1)], p)
            assert len(np.unique(rays)) == len(rays)
    print(f"n={n}  point set: {expected}", flush=True)


def check_moves(n):
    k, expected, _, _ = BOARDS[n]
    p = (n-1)//4
    old = ring(p,k)
    moves = json.loads((DATA / f"moves-{n}.json").read_bytes())
    assert len(moves) == expected
    donors = set()
    adds, payments = [], []
    for move in moves:
        remove = set(map(tuple, move["remove"]))
        add = list(map(tuple, move["add"]))
        assert all(len(q) == 2 and all(type(c) is int for c in q) for q in [*remove, *add])
        assert len(move["remove"]) == len(remove) <= 2 and len(add) == len(remove)+1
        assert donors.isdisjoint(remove) and remove <= old
        assert all(q < opposite(q,p) for q in remove)
        assert all(q not in old and q < opposite(q,p) and all(0 <= x < n for x in q) for q in add)
        donors.update(remove)
        adds.extend(add)
        payments.extend([remove] * len(add))
    assert len(set(adds)) == len(adds)
    board = np.array(sorted(old), dtype=np.int64)
    old_ids = [orbit(tuple(q),p) for q in board]
    new = np.array(adds + [opposite(q,p) for q in adds], dtype=np.int64)
    for j, q in enumerate(adds):
        raw = directions(q, board, p)
        order = np.argsort(raw)
        rays = raw[order]
        # One new point on a native secant: its move must delete an endpoint.
        for h in np.flatnonzero(rays[1:] == rays[:-1]):
            assert payments[j].intersection((old_ids[order[h]],old_ids[order[h+1]]))
        indices = np.delete(np.arange(len(new)), j)
        incoming = directions(q, new[indices], p)
        assert len(np.unique(incoming)) == len(incoming)
        lo = np.searchsorted(rays, incoming)
        hi = np.searchsorted(rays, incoming, side="right")
        # Two new points with an old point: at least one participating move pays.
        for h in np.flatnonzero(lo < hi):
            paid = payments[j] | payments[indices[h] % len(adds)]
            assert all(old_ids[order[t]] in paid for t in range(lo[h],hi[h]))
    total = len(old) + 2*(len(adds)-len(donors))
    assert total == 6*(p-1)+2*expected and 500*total > 761*n
    print(f"n={n}  independent moves: {expected}  points: {total}", flush=True)


def check_covers(n):
    k, _, _, levels = BOARDS[n]
    p = (n-1)//4
    first = ring(p,k)
    for second in levels:
        other = ring(p,second)
        union = first | other
        assert first.isdisjoint(other)
        reflected = second == p-k
        if reflected:
            assert {(4*p-x,y) for x,y in first} == other
        group = 4 if reflected else 2

        def key(q):
            if reflected:
                return (abs(q[0]-2*p),abs(q[1]-2*p))
            return orbit(q,p)

        load = dict.fromkeys((key(q) for q in union), 0)
        assert len(load)*group == len(union) == 12*(p-1)
        for weight,x,y,a,b,c,d,e,f in read_int_rows(f"cover-{p}-{second}.csv.gz"):
            pts = {(x,y),(a,b),(c,d),(e,f)}
            assert weight > 0 and len(pts) == 4 and pts <= union
            assert (a-x)*(d-y) == (b-y)*(c-x) and (a-x)*(f-y) == (b-y)*(e-x)
            for q in pts:
                load[key(q)] += weight
        scale = 10**9
        error = sum(abs(v-scale) for v in load.values())
        assert group * error < 2 * scale
        print(f"n={n}  levels {k},{second}: exact maximum {len(first)}", flush=True)


def main():
    if not __debug__:
        raise SystemExit("Run Python with assertions enabled.")
    parts = {"points": check_points, "moves": check_moves, "covers": check_covers}
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--board", type=int, choices=tuple(BOARDS))
    parser.add_argument("--part", choices=tuple(parts))
    args = parser.parse_args()
    for n in ([args.board] if args.board else BOARDS):
        for check in ([parts[args.part]] if args.part else parts.values()):
            check(n)


if __name__ == "__main__":
    main()
