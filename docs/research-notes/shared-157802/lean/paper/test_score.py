"""Exact local tests of the deterministic sweep score. Run python -B -S test_score.py.

Use the trial rules of test_short.py. Small examples force specific stops, so
we check their own block and discount bounds on every branch. They do not
assume the parameter inequalities needed for the general asymptotic result.
"""
from collections import Counter
from fractions import Fraction as F
from itertools import combinations, permutations
from math import prod


def run(groups, mass, b, roots, blocks, a, k=1, discount_floor=F(1)):
    # Each prescribed block has disjoint sites. A continuation excludes
    # the root and the blocks used already.
    sites = range(len(mass))
    pairs = list(combinations(sites, 2))
    lines = set(map(frozenset, groups))
    lines.update(frozenset(p) for p in pairs if not any(g.issuperset(p) for g in groups))
    through = [{g for g in lines if j in g} for j in sites]
    join = {}
    for i, j in pairs:
        (g,) = through[i] & through[j]
        join[i, j] = join[j, i] = g
    t = F(1, 4096)
    load = {g: sum(mass[j] for j in g) for g in lines}
    cap = {g: F(65, 64)*load[g] + 2*t for g in lines}
    assert max(mass) < b < F(1, 2)
    assert len(set(j for block in blocks for j, _ in block)) == sum(map(len, blocks))
    choices = {v: [block for block in blocks if all(j != v for j, _ in block)]
               for v in roots}
    M = sum(prod(mass[j] for j, _ in block) for block in blocks)
    # Preserve multiplicity, including both orders of a two-block list.
    lists = [((v, "Z"),) + sum(order, ()) for v in roots
             for order in permutations(choices[v], k)]
    modes = set().union(*lists)
    coeffs = [prod(mass[j] for j, _ in row) / (discount_floor*a**k) for row in lists]
    stats = Counter()

    def visit(i, live, z, line_prod, S, Q, won, trials, factors, discounts):
        # Compare the tracked products to direct trial records and line ratios.
        for (j, c), y in factors.items():
            if c == "Z":
                assert y == z[j]
            elif j in live:
                assert y == (z[j]/line_prod[c] if c in lines else z[j])
            else:
                assert y == trials.get((j, c), 0)/mass[j]
        G = len(won) + sum(mass[j]*z[j] for j in sites if (j, "p") not in trials)
        phi = [d*prod(factors[m] for m in row) for row, d in zip(lists, discounts)]
        score = G - sum(c*x for c, x in zip(coeffs, phi))
        assert min(discounts) >= discount_floor
        if i == len(sites):
            stats["leaves"] += 1
            assert all(len(g & won) <= 2 for g in lines)
            for v in sites:
                if not z[v] or (v, "p") in trials:
                    continue
                cause = roots[v]
                if cause == "retirement":
                    assert mass[v]*z[v] >= b
                elif cause in lines:
                    assert v in cause and S[cause] > cap[cause]
                else:
                    assert v in cause and Q[cause] > 2*t
                stats["positive skips"] += 1
                # Test the lower bound at every proper prefix, even a prefix
                # whose own realized weight vanishes.
                for h in range(k):
                    for used in permutations(choices[v], h):
                        assert sum(prod(trials.get(m, 0) for m in block)
                                   for block in choices[v] if block not in used) >= a
                assert sum(c*x for c, x, row in zip(coeffs, phi, lists)
                           if row[0][0] == v) >= mass[v]*z[v]
            assert score <= len(won)
            return G, phi, score, len(won)
        if i not in live:
            stats["skip steps"] += 1
            child = visit(i+1, live, z, line_prod, S, Q, won, trials, factors, discounts)
            assert child[:3] == (G, phi, score)
            return child

        stats["binary decisions"] += 1
        future = live - {i}
        p = mass[i]*z[i]
        assert 0 < p < b and z[i] == prod(line_prod[g] for g in through[i])
        c = {g: 1 if g & won else F(1, 2) if load[g] > F(1, 4) else 0
             for g in through[i]}
        omit = {(i, g): p/line_prod[g] for g in through[i]}
        S, Q = S.copy(), Q.copy()
        for g in through[i]:
            S[g] += omit[i, g]
        active = {j for j in future if c[join[i, j]]}
        for v, w in pairs:
            if v in active and w in active and i not in join[v, w]:
                Q[v, w] += p
        ds = discounts.copy()
        for h, row in enumerate(lists):
            s = sum(j in active and mode != join[i, j] for j, mode in row)
            if s >= 2:
                stats["discounts"] += 1
                ds[h] *= (1-p)**s
        children = []
        for x in (0, 1):
            mult = {g: (1-r*x)/(1-r*p) for g, r in c.items()}
            lp, weights = line_prod.copy(), z.copy()
            for g in through[i]:
                lp[g] *= mult[g]
            for j in future:
                weights[j] *= mult[join[i, j]]
            keep = {j for j in future if 0 < mass[j]*weights[j] < b
                    and all(S[g] <= cap[g] for g in through[j])
                    and all(Q[q] <= 2*t for q in pairs if j in q)}
            tracked = factors.copy()
            for j, mode in modes:
                if j == i and mode == "X":
                    tracked[j, mode] = x/mass[i]
                elif j in future:
                    if mode != join[i, j]:
                        tracked[j, mode] *= mult[join[i, j]]
                    if mode != "Z" and j not in keep:
                        if weights[j] > 0 and tracked[j, mode] > 0:
                            stats["positive nonroot factors zeroed"] += 1
                        tracked[j, mode] = F(0)
            record = trials | omit | {(i, "p"): p, (i, "X"): x}
            children.append(visit(i+1, keep, weights, lp, S, Q, won | {i} if x else won,
                                  record, tracked, ds))
        (g0, f0, r0, n0), (g1, f1, r1, n1) = children
        assert (1-p)*g0 + p*g1 == G
        assert all((1-p)*u + p*v <= y for u, v, y in zip(f0, f1, phi))
        assert (1-p)*r0 + p*r1 >= score
        greedy = n1 if r1 > r0 else n0
        assert greedy >= max(r0, r1) >= score
        return G, phi, score, greedy

    _, phi, initial, greedy = visit(
        0, set(sites), [F(1)]*len(sites), dict.fromkeys(lines, F(1)),
        dict.fromkeys(lines, F(0)), dict.fromkeys(pairs, F(0)), set(), {},
        dict.fromkeys(modes, F(1)), [F(1)]*len(lists))
    assert all(y == 1 for y in phi)
    bound = sum(mass) - sum(mass[v] for v in roots)*(M/a)**k/discount_floor
    assert greedy >= initial >= bound > 0 and stats["positive skips"]
    return stats


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O to enable assertions.")
    # A heavy line with both orders of each pair of omitted factors.
    # Sites 3 and 4 can freeze at positive weight, each also serving as
    # a nonroot in the other site's lists.
    g = frozenset({1, 2, 3, 4})
    total = run([g], [F(1, 8), F(1, 10), F(1, 5), F(1, 300), F(1, 300), F(1, 25)],
                F(1, 3), {3: g, 4: g}, [((i, g),) for i in sorted(g)], F(1, 10), k=2)
    # A pair alarm with two earlier success witnesses.
    total += run([{0, 2, 3}, {1, 2, 4}], [F(1, 20)]*6, F(1, 4),
                 {3: (3, 4), 4: (3, 4)}, [((2, "p"), (0, "X"), (1, "X"))], F(1, 20))
    # The first trial updates the root 2 and the listed trial 1 together.
    total += run([{0, 1, 2}], [F(1, 10), F(3, 20), F(1, 20), F(1, 8)], F(1, 4),
                 {2: (2, 3), 3: (2, 3)}, [((1, "p"),)], F(3, 38), discount_floor=F(81, 100))
    total += run([{0, 1, 2}], [F(1, 20)]*4, F(13, 250),
                 {2: "retirement"}, [((0, "X"), (1, "p"))], F(1, 20))
    assert total["discounts"] and total["positive nonroot factors zeroed"]
    print("Deterministic score passed for 4 systems, " +
          ", ".join(f"{event}={n}" for event, n in sorted(total.items())) + ".")
