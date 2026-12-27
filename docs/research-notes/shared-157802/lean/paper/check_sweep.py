"""Finite rational checks for SWEEP.md. Run with python -B -S check_sweep.py."""
from fractions import Fraction as F
from itertools import combinations
from math import gcd, prod

# The first three points form a line of height 2. Other triples have height 1.
points = [(0, 0), (2, 1), (4, 2), (2, 0), (1, 0), (0, 1), (0, 2), (2, 2)]
V = range(len(points))
mass = [F(1, 8 + i % 3) for i in V]
one = F(1)
zero = F(0)


def line(v, w):
    x, y = points[v]
    a, b = points[w]
    dx, dy = a - x, b - y
    g = gcd(dx, dy)
    if dx < 0 or (dx == 0 and dy < 0):
        g = -g
    dx, dy = dx // g, dy // g
    return (dx, dy, dx * y - dy * x)


def low(t):
    return max(abs(t[0]), abs(t[1])) <= 1


lines = {line(i, j) for i, j in combinations(V, 2)}
pencil = [{line(i, j) for j in V if i != j} for i in V]
loads = {t: sum(mass[i] for i in V if t in pencil[i]) for t in lines}
pairs = list(combinations(V, 2))
# Tests include a growing family of products, with omitted updates on some lines.
modes = [
    {i: "Z" for i in V},
    {i: "p" for i in V},
    {i: "X" for i in V},
    {0: "X", 2: "p", 3: "Z", 5: "X", 7: "p"},
]
modes += [{i: t for i in V if t in pencil[i]} for t in sorted(lines)]


def run(limit, slack, qmax):
    # Small-board stress parameters exercise stops and retirement. These
    # thresholds need not satisfy the asymptotic hypotheses of the theorem.
    leaves = 0
    events = set()
    discounts = [zero] * len(modes)
    mean_w = [zero] * len(V)
    mean_p = [zero] * len(V)
    mean_x = [zero] * len(V)
    total = zero

    def visit(i, prob, w, live, successes, S, prod_line, q, p, x, omitted, disc):
        nonlocal leaves, total
        if i == len(V):
            leaves += 1
            total += prob
            assert all(s <= 2 for s in successes.values())
            for u in V:
                mean_w[u] += prob * w[u]
                mean_x[u] += prob * x[u]
                mean_p[u] += prob * p[u]
            for a, mode in enumerate(modes):
                y = one
                for u, choice in mode.items():
                    if choice == "Z":
                        y *= w[u]
                    elif choice == "p":
                        y *= p[u] / mass[u]
                    elif choice == "X":
                        y *= x[u] / mass[u]
                    else:
                        y *= omitted.get((u, choice), zero)
                discounts[a] += prob * y * disc[a]
            return
        if i not in live:
            visit(i + 1, prob, w, live, successes, S, prod_line, q,
                  p + [zero], x + [0], omitted, disc)
            return
        pi = mass[i] * w[i]
        assert zero < pi < F(1, 2)
        future = live - {i}
        coeff = {t: one if successes[t] else F(1, 2) if low(t) else zero
                 for t in pencil[i]}
        assert w[i] == prod(prod_line[t] for t in pencil[i])
        S = S.copy()
        omitted = omitted.copy()
        for t in pencil[i]:
            assert successes[t] < 2 and prod_line[t] > 0
            S[t] += pi / prod_line[t]
            omitted[i, t] = w[i] / prod_line[t]
        q = q.copy()
        for v, u in pairs:
            if (v in future and u in future and line(v, u) not in pencil[i]
                    and coeff[line(i, v)] and coeff[line(i, u)]):
                q[v, u] += pi
        stop = False
        if any(S[t] > loads[t] + slack for t in pencil[i]):
            events.add("line-stop")
            stop = True
        if max(q.values()) > qmax:
            events.add("off-line-stop")
            stop = True
        disc = disc.copy()
        for a, mode in enumerate(modes):
            r = sum(v in future and choice != line(i, v)
                    and coeff[line(i, v)] > 0 for v, choice in mode.items())
            if r >= 2:
                disc[a] *= (1 - pi) ** r
        for xi in (0, 1):
            mult = {t: (1 - a * xi) / (1 - a * pi) for t, a in coeff.items()}
            F2 = prod_line.copy()
            counts = successes.copy()
            for t in pencil[i]:
                F2[t] *= mult[t]
                counts[t] += xi
                if low(t):
                    assert F2[t] * (2 - S[t]) == 2 - counts[t]
                elif counts[t] == 2:
                    events.add("high-kill")
            w2, next_live = w.copy(), future.copy()
            for v in future:
                w2[v] *= mult[line(i, v)]
                if not w2[v] or w2[v] >= limit:
                    events.add("retired" if w2[v] else "killed")
                    next_live.remove(v)
            visit(i + 1, prob * (pi if xi else 1 - pi), w2,
                  set() if stop else next_live, counts, S, F2, q,
                  p + [pi], x + [xi], omitted, disc)

    visit(0, one, [one] * len(V), set(V), dict.fromkeys(lines, 0),
          dict.fromkeys(lines, zero), dict.fromkeys(lines, one),
          dict.fromkeys(pairs, zero), [], [], {}, [one] * len(modes))
    assert total == 1 and mean_w == [one] * len(V)
    assert mean_p == mean_x and all(mean_x[i] <= mass[i] for i in V)
    assert all(0 <= m <= 1 for m in discounts)
    print(f"{leaves} leaves, {len(modes)} discounted products, " + ", ".join(sorted(events)))
    return events


def check_endpoints():
    # Double counting behind (10) for every pivot and every old site.
    for v in V:
        edges = [(i, j) for i, j in combinations(range(v), 2)
                 if line(i, j) == line(i, v)]
        T = [sum(mass[j] for j in range(v) if i != j and line(i, j) == line(i, v))
             for i in range(v)]
        risk = sum(mass[i] * mass[j] for i, j in edges)
        assert sum(mass[i] * T[i] for i in range(v)) == 2 * risk
        for u in V:
            cost = [loads[line(i, u)] if i != u else zero for i in range(v)]
            assert sum(mass[i] * T[i] * cost[i] for i in range(v)) == sum(
                mass[i] * mass[j] * (cost[i] + cost[j]) for i, j in edges)


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so that assertions are enabled.")
    seen = run(2, 1, 2)
    seen |= run(F(6, 5), F(1, 1000), 2)
    seen |= run(2, 1, F(1, 5))
    assert {"line-stop", "off-line-stop", "retired", "killed", "high-kill"} <= seen
    check_endpoints()
    print("Finite tree and endpoint checks passed.")
