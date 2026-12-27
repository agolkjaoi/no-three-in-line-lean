"""Small exact consistency checks for GridLegal, GridRisk and GridExact.

The direct method uses only signed areas. The line method enumerates
oriented primitive directions and both signs of the offset. Integer
weights represent a common denominator. These examples do not supply
an asymptotic design or a probability bound.
"""
from itertools import product, combinations
from math import gcd


def area(x, y, z):
    return ((y[0] - x[0]) * (z[1] - x[1])
            - (y[1] - x[1]) * (z[0] - x[0]))


def shell(h):
    return [(a, b) for a in range(-h, h + 1) for b in range(h + 1)
            if (b > 0 or a > 0) and gcd(a, b) == 1 and max(abs(a), b) == h]


def run():
    assert __debug__
    pairs = pivots = risks = sets = lines = 0
    for n in range(1, 9):
        board = list(product(range(n), repeat=2))
        universe = set(board)
        index = {v: i for i, v in enumerate(board)}
        # Distinct ranks. Ties in the first coordinate are broken lexicographically.
        order = sorted(board, key=lambda v: (v[0] + 2 * v[1], v))
        rank = {v: i for i, v in enumerate(order)}
        sites = {v for v in board if (2 * v[0] + v[1]) % 7 != 4}
        weight = {v: (17 * i + 3) % 11 if v in sites else 0 for i, v in enumerate(board)}
        all_lines = set()
        directions = {d: h for h in range(1, n + 1) for d in shell(h)}
        for h in range(1, n + 1):
            assert len(shell(h)) <= 8 * h
        for x in board:
            pivots += 1
            hit = dict.fromkeys(universe - {x}, 0)
            earlier = [y for y in sites if rank[y] < rank[x]]
            direct = sum(weight[y] * weight[z] for y in earlier for z in earlier
                         if rank[z] < rank[y] and area(x, y, z) == 0)
            by_height = [0] * (n + 1)
            for (a, b), h in directions.items():
                N = n // h
                segment = {(x[0] + a * j, x[1] + b * j): j for j in range(-N, N + 1)}
                seg = universe.intersection(segment)
                js = [segment[y] for y in seg]
                assert x in seg and (max(js) - min(js)) * h < n
                for y in seg - {x}:
                    hit[y] += 1
                if len(seg) >= 2:
                    all_lines.add(frozenset(seg))
                w = [weight[y] for y in seg.intersection(earlier)]
                by_height[h] += sum(w) ** 2 - sum(t * t for t in w)
                lines += 1
            assert all(v == 1 for v in hit.values())
            pairs += len(hit)
            for H in {0, 1, n // 2, n, n + 1}:
                assert sum(by_height[:H + 1]) + sum(by_height[H + 1:]) == 2 * direct
                risks += 1
        if n <= 3:
            for mask in range(1 << (n * n)):
                s = {x for x in board if mask >> index[x] & 1}
                legal = all(area(x, y, z) != 0 for x, y, z in combinations(s, 3))
                assert legal == all(len(s & line) <= 2 for line in all_lines)
                sets += 1
    print(f"Grid checks passed for n=1..8 with {pivots} pivots, {pairs} ordered pairs,")
    print(f"{lines} incident segments and {risks} comparisons of the risk sum.")
    print(f"Legality agrees on all {sets} subsets for n=1..3.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without Python optimization flags.")
    run()
