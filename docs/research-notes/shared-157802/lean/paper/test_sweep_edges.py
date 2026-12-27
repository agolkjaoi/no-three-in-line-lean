"""Check the distinct-site choices in REVIEW_SWEEP.md with integer weights."""
from itertools import combinations, product
from math import gcd


# The first two high trials share a witness line through v. The third
# provides a second pivot pair separated from the first at height four.
points = [(2, 5), (8, 5), (11, 5), (7, 3), (13, 3), (4, 10),
          (8, 20), (14, 6), (0, 12), (0, 0), (12, 0)]
v, w = 9, 10
sites = range(v)


def line(i, j):
    x, y = points[i]
    dx, dy = points[j][0] - x, points[j][1] - y
    g = gcd(dx, dy)
    if dx < 0 or (dx == 0 and dy < 0):
        g = -g
    dx, dy = dx // g, dy // g
    return dx, dy, dx*y - dy*x


lines = {(i, j): line(i, j) for i in range(len(points))
         for j in range(len(points)) if i != j}


def height(t):
    return max(abs(t[0]), abs(t[1]))


def witnesses(u, i):
    return [j for j in range(i) if lines[u, j] == lines[u, i]]


def blocks(used):
    for i in sites:
        if i in used or lines[v, i] == lines[v, w]:
            continue
        choices = [witnesses(u, i) for u in (v, w) if height(lines[u, i]) > 1
                   and all(lines[u, j] != lines[u, i] for j in used)]
        for js in product(*choices):
            assert len(set(js)) == len(js) and not used.intersection((i, *js))
            yield i, js


def check():
    prefixes = [frozenset()] + [frozenset((i, *js)) for i, js in blocks(set())]
    choices = {u: list(blocks(u)) for u in prefixes}
    assert (5, (0, 1)) in choices[frozenset()]
    assert (6, (2,)) in choices[frozenset((0, 1, 5))]
    pairs = [(j, i) for i in sites for j in witnesses(v, i)]
    by_line = {}
    for i, j in combinations(sites, 2):
        by_line.setdefault(lines[i, j], set()).update((i, j))
    groups = list(by_line.values()) + [{i} for i in sites]
    tested = 0
    positive = False
    for bits in product((0, 1), repeat=v):
        x = {j for j in sites if bits[j]}
        # Weights are in integer units. Kill a trial with two previous hits.
        p = [0 if any(lines[i, j] == lines[i, h]
                      for j, h in combinations(x.intersection(range(i)), 2))
             else i+1 for i in sites]
        if any(not p[i] for i in x):
            continue
        tested += 1
        assert all(len(x & g) <= 2 for g in groups)
        # Even dropping the live-center condition leaves the bound valid.
        q = sum(p[i] for i in sites if lines[v, i] != lines[v, w]
                and all(height(lines[u, i]) <= 1 or x.intersection(witnesses(u, i))
                        for u in (v, w)))
        for used, options in choices.items():
            out = sum(p[i] for i, js in options if x.issuperset(js))
            assert out >= q - sum(p[i] for i in used)

        cap = max(sum(p[i] for i in g) for g in groups)
        pencil = {j: sum(p[i] for i in sites if lines[v, j] == lines[v, i])
                  for j in x}
        terms = {(j, i): p[i] if j in x else 0 for j, i in pairs}
        for g in groups:
            lost = sum(a for (j, i), a in terms.items() if j in g or i in g)
            rhs = sum(p[i] for i in g) + sum(pencil[j] for j in g & x)
            assert lost <= rhs <= 3*cap
        for first in pairs:
            if height(lines[v, first[0]]) <= 4:
                continue
            used = {v, *first}
            for second in pairs:
                if any(i in used or any(height(lines[i, u]) <= 4 for u in used)
                       for i in second):
                    continue
                assert all(height(lines[i, j]) > 4
                           for i, j in combinations([v, *first, *second], 2))
                positive |= terms[first]*terms[second] > 0
    assert positive
    print(f"Distinct-site choices passed for {tested} legal histories and "
          f"{len(choices)} off-line prefixes.")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run without -O so that assertions are enabled.")
    check()
