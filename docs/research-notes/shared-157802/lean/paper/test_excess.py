"""Exact checks for conditional excess in D4 and the optional table route in D3."""
from fractions import Fraction as F
from itertools import product

from check_quadratic import (DEFAULT, GROUPS, M, ROLES, read_widths,
                             scaled_discount)
from test_direction import box, evaluate


def table():
    w = read_widths(DEFAULT)
    gaps = [w[group[0]] - min(w[i] for i in group) for group in GROUPS]
    assert gaps[:4] == [51323337004, 57678265995, 54750144313, 28941455622]
    assert not any(gaps[4:])
    step = F(1, 128)
    alpha = 1 - F(2*max(w), M)
    gap = F(max(gaps), M)
    kappa = 12 * step
    assert alpha >= 16*step and gap <= 8*step
    assert alpha-kappa-2*step >= 2*step
    assert alpha-3*step >= 13*step
    assert kappa-gap-3*step >= step
    assert kappa-3*step == 9*step
    prices = [scaled_discount(w, v, i, j) for v, i, j in product(ROLES, repeat=3)]
    assert min(prices) == 150000 and min(prices) >= 2*min(w) > 60000
    print("Table exponent gap", gap, "at most 1/16, minimum integer discount", min(prices))


def excess(p, h):
    qs = list(product(range(p), repeat=3))
    directions = [(1, 0)] + [(i, 1) for i in range(p)]
    good = [all(evaluate(q, w, p) for w in directions) for q in qs]
    assert 9*sum(good) >= 2*len(qs)
    ws = [(x, y) for x, y in box(h) if x % p or y % p]
    weight = [1+(x+2*y) % 4 for x, y in ws]
    # Partition into parallel classes over F_p.
    lines = [y * pow(x, -1, p) % p if x % p else p for x, y in ws]
    values = [[evaluate(q, w, p) for w in ws] for q in qs]
    tests = [[3]*p, [9]+[0]*(p-1), [int(i == 1) for i in range(p)],
             [(i*i+3*i+2) % p for i in range(p)]]
    positive = 0
    for original in tests:
        f = [0] + original[1:]
        target = F(sum(original)*sum(weight), p)
        avg = F(sum(f)*sum(weight), p)
        assert avg <= target
        sums, cross = [], 0
        for v, anisotropic in zip(values, good):
            row = [0]*(p+1)
            for line, z, w in zip(lines, v, weight):
                row[line] += (p*f[z]-sum(f))*w
            total = F(sum(row), p)+avg
            assert total == sum(w*f[z] for z, w in zip(v, weight))
            if anisotropic:
                assert total == sum(w*original[z] for z, w in zip(v, weight))
            sums.append(total)
            cross += sum(row)**2 - sum(z*z for z in row)
        assert cross == 0 and sum(sums) == avg*len(qs)
        lhs = sum(max(z-target, 0) for z, g in zip(sums, good) if g)/sum(good)
        mad = sum(abs(z-avg) for z in sums)/len(qs)
        var = sum((z-avg)**2 for z in sums)/len(qs)
        assert 0 <= lhs <= F(9, 2)*mad and mad**2 <= var
        positive += int(lhs > 0)
    return positive


if __name__ == "__main__":
    table()
    positive = sum(excess(p, h) for p in (3, 5, 7) for h in (p-1, p, p+1))
    assert positive > 0
    print("D4 conditional excess: 36 systems,", positive, "with positive excess.")
