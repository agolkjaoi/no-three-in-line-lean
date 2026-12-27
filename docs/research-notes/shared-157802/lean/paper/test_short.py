"""Exact local sweep checks. Run python -B -S test_short.py without -O."""
from fractions import Fraction as F
from itertools import combinations, product
from math import prod


def run(groups, mass, b, t=F(1, 4096)):
    # Specify nontrivial lines. Every uncovered pair forms its own line.
    sites = range(len(mass))
    pairs = list(combinations(sites, 2))
    lines = set(map(frozenset, groups))
    lines.update(frozenset(p) for p in pairs if not any(g.issuperset(p) for g in groups))
    through = {i: {g for g in lines if i in g} for i in sites}
    join = {}
    for i, j in pairs:
        (g,) = through[i] & through[j]
        join[i, j] = join[j, i] = g
    load = {g: sum(mass[i] for i in g) for g in lines}
    cap = {g: F(65, 64) * load[g] + 2*t for g in lines}
    assert max(mass) < b and max(load.values()) <= F(15, 8)

    # For every root use all choices of absent, p and X on the other sites.
    # Also include every nonempty sublist omitting one common line.
    modes = []
    for v in sites:
        others = [i for i in sites if i != v]
        for choices in product((None, "p", "X"), repeat=len(others)):
            modes.append(((v, "Z"),) + tuple((i, c) for i, c in zip(others, choices) if c))
        for g in through[v]:
            for k in range(1, len(g)):
                for sub in combinations(g - {v}, k):
                    modes.append(((v, "Z"),) + tuple((i, g) for i in sub))

    events = set()
    means = dict.fromkeys(modes, F(0))
    success, lost = [F(0)] * len(sites), [F(0)] * len(sites)
    total = F(0)
    leaves = 0

    def visit(prob, live, weight, factor, alarms, q, won, history):
        nonlocal total, leaves
        if not live:
            total += prob
            leaves += 1
            assert all(len(won & g) <= 2 for g in lines)
            for i in sites:
                success[i] += prob * (i in won)
                if i not in history:
                    lost[i] += prob * weight[i]
            for mode in modes:
                if any(i not in history for i, _ in mode[1:]):
                    continue
                value = prob * weight[mode[0][0]]
                for i, c in mode[1:]:
                    value *= history[i][0][c] / mass[i]
                if not value:
                    continue
                for trial, active in history.values():
                    r = sum(j in active and c != active[j] for j, c in mode)
                    if r >= 2:
                        value *= (1 - trial["p"])**r
                        events.add("discount")
                means[mode] += value
            return

        i = min(live)
        future = live - {i}
        assert weight[i] == prod(factor[g] for g in through[i])
        p = mass[i] * weight[i]
        assert 0 < p < b
        coeff, omit = {}, {}
        alarms, q = alarms.copy(), q.copy()
        for g in through[i]:
            assert len(won & g) < 2 and alarms[g] <= cap[g]
            coeff[g] = 1 if g & won else F(1, 2) if load[g] > F(1, 4) else 0
            omit[g] = p / factor[g]
            alarms[g] += omit[g]
        active = {j: join[i, j] for j in future if coeff[join[i, j]]}
        for v, w in pairs:
            if v in active and w in active and i not in join[v, w]:
                assert q[v, w] <= 2*t
                q[v, w] += p
                if coeff[join[i, v]] == coeff[join[i, w]] == 1:
                    events.add("two witnesses")
        for x in (0, 1):
            after = won | {i} if x else won
            mult = {g: (1 - c*x)/(1 - c*p) for g, c in coeff.items()}
            f, z = factor.copy(), weight.copy()
            for g in through[i]:
                f[g] *= mult[g]
                if load[g] > F(1, 4):
                    assert f[g] * (2 - alarms[g]) == 2 - len(g & after)
            remaining, reasons = set(), set()
            for j in future:
                z[j] *= mult[join[i, j]]
                line = any(alarms[g] > cap[g] for g in through[j])
                pair = any(j in a and q[a] > 2*t for a in pairs)
                if z[j] == 0:
                    events.add("killed")
                    if pair:
                        events.add("simultaneous")
                elif mass[j]*z[j] >= b:
                    events.add("retired")
                elif line or pair:
                    reasons.add("pair" if pair else "line")
                else:
                    remaining.add(j)
            if remaining:
                events.update(reasons)
            trial = {**omit, "p": p, "X": x}
            visit(prob * (p if x else 1-p), remaining, z, f, alarms, q,
                  after, history | {i: (trial, active)})

    visit(F(1), set(sites), [F(1)] * len(sites), dict.fromkeys(lines, F(1)),
          dict.fromkeys(lines, F(0)), dict.fromkeys(pairs, F(0)), set(), {})
    assert total == 1 and all(0 <= v <= 1 for v in means.values())
    for v in sites:
        assert means[((v, "Z"),)] == 1
        assert success[v] == mass[v] * (1 - lost[v])
    print(f"{leaves} leaves, {len(modes)} rooted products, " + ", ".join(sorted(events)))
    return events


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O to enable assertions.")
    line = [{0, 1, 2}]
    cross = [{0, 2, 3}, {1, 2, 4}]
    seen = run(line, [F(1, 8)] * 3 + [F(1, 300), F(1, 8)], F(1, 4))
    seen |= run(line, [F(1, 8)] * 4, F(13, 100))
    seen |= run(cross, [F(1, 20)] * 6, F(1, 4))
    seen |= run(cross, [F(1, 8)] * 6, F(1, 4))
    seen |= run(cross, [F(1, 8192)] * 5, F(1, 4096), F(1, 512))
    assert {"line", "pair", "discount", "two witnesses", "simultaneous", "retired", "killed"} <= seen
