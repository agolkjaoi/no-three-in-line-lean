"""Enclose angular risk by sweeping signed edges across slope and intercept intervals."""
from collections import defaultdict
from functools import lru_cache
import numpy as np
from numba import njit, prange, set_num_threads
from clock_geometry import Q, clock_value, upper_time
P = 81920
HEIGHT = 10000
MASS_SCALE = 100000

def sliced_edges(h, phi, t, depth, node):
    """Build an outer polygonal field at one clock level. Round all crossings towards the excluded vertex and combine signed collinear jumps."""
    lines = defaultdict(list)
    other = []

    def edge(a, b, value):
        (x, y) = a
        (X, Y) = b
        if x == X:
            return
        if x > X:
            (x, y, X, Y) = (X, Y, x, y)
            value = -value
        if y == Y or abs(Y - y) == X - x:
            slope = (Y - y) // (X - x)
            lines[slope, y - slope * x].extend(((x, value), (X, -value)))
        else:
            other.append((x, y, X, Y, value))

    def triangle(points, clk, height):
        poly = []
        for j in range(3):
            (a, b) = (points[j], points[(j + 1) % 3])
            (ca, cb) = (clk[j], clk[(j + 1) % 3])
            if ca <= t:
                poly.append(a)
            if (ca <= t) == (cb <= t):
                continue
            if cb < ca:
                (a, b) = (b, a)
                (ca, cb) = (cb, ca)
            dx = b[0] - a[0]
            dy = b[1] - a[1]
            steps = max(abs(dx), abs(dy))
            length = ((t - ca) * steps + cb - ca - 1) // (cb - ca)
            poly.append((a[0] + dx // steps * length, a[1] + dy // steps * length))
        for j in range(len(poly)):
            edge(poly[j], poly[(j + 1) % len(poly)], height)

    def visit(x, y, w, height, remaining):
        p = ((x, y), (x + w, y), (x + w, y + w), (x, y + w))
        v = tuple((node(*a) for a in p))
        if min(v) > t:
            return
        if max(v) <= t:
            edge(p[0], p[1], height)
            edge(p[2], p[3], height)
            return
        if remaining:
            half = w // 2
            for i in (x, x + half):
                for j in (y, y + half):
                    visit(i, j, half, height, remaining - 1)
        else:
            for ids in ((0, 1, 2), (0, 2, 3)):
                triangle(tuple((p[i] for i in ids)), tuple((v[i] for i in ids)), height)
    for (i, j) in np.argwhere(h > 0):
        visit(int(i) * P // 20, int(j) * P // 20, P // 20, int(h[i, j]), depth)
    for ((m, c), events) in lines.items():
        changes = defaultdict(int)
        for (x, value) in events:
            changes[x] += value
        level = 0
        prev = 0
        for (x, v) in sorted(changes.items()):
            if not v:
                continue
            if prev < x and level:
                other.append((prev, m * prev + c, x, m * x + c, level))
            level += v
            prev = x
        assert level == 0
    cut = P // 2
    out = []
    for (x, y, X, Y, v) in other:
        if x < cut < X:
            assert (Y - y) * (cut - x) % (X - x) == 0
            z = y + (Y - y) * (cut - x) // (X - x)
            out.extend(((x, y, cut, z, v), (cut, z, X, Y, v)))
        else:
            out.append((x, y, X, Y, v))
    return out

@njit(cache=True)
def jump_entries(x, y, X, Y, height, k, n, bins, negative):
    """Integrate one signed density jump on its full primary interval. Return the endpoints and affine coefficients of its upper ramp in intercept bins."""
    if negative:
        y = P - y
        Y = P - Y
        height = -height
    sign = 1 if height > 0 else -1
    step = 2 * n * P // bins
    a = 2 * n * y - (2 * k + 1) * (x - P // 2) - sign * (abs(x - P // 2) + step // 2 + 1)
    b = 2 * n * Y - (2 * k + 1) * (X - P // 2) - sign * (abs(X - P // 2) + step // 2 + 1)
    left = min(a, b)
    right = max(a, b)
    base = -n * P + step // 2
    first = max(0, min(2 * bins + 1, -((base - left) // step)))
    full = max(0, min(2 * bins + 1, -((base - right) // step)))
    amount = height * (X - x)
    value = 0
    rate = 0
    if first < full:
        den = right - left
        offset = base + first * step - left
        assert 0 <= offset <= step + 1
        initial = -(-amount * offset // den)
        rate = 0 if full - first == 1 else -(-amount * step // den)
        value = initial - rate * first
    return (first, full, value, rate, amount)

@njit(cache=True)
def root_levels(phi, ids, r, divs):
    """Compute the upward-rounded time label of each root box in the selected grid."""
    w = Q // r
    out = np.empty(len(ids), np.int32)
    for p in range(len(ids)):
        x = ids[p] // r * w
        y = ids[p] % r * w
        out[p] = -(-upper_time(phi, x, y, x + w, y + w) * divs // Q)
    return out

@njit(cache=True, parallel=True)
def sparse_sweep(edges, starts, sorted_ids, which, r, n, nb, groups, max_h):
    """Evaluate the four-chart enclosure in two orientations, grouped by slope and occupied time level. The caller performs the transpose."""
    size = 32
    blocks = 2 * nb // size + 1
    result = np.zeros((groups, len(sorted_ids)), np.int64)
    for group in prange(groups):
        for ray in range(group, 2 * n, groups):
            k = ray // 2
            neg = ray % 2
            delta = np.zeros(2 * nb + 2, np.int64)
            slope = np.zeros(2 * nb + 2, np.int64)
            cols = np.empty(2 * nb + 1, np.int64)
            la = np.empty(r, np.int64)
            ha = np.empty(r, np.int64)
            for i in range(r):
                a = 2 * i - r
                b = a + 2
                la[i] = -b * (k + int(b > 0)) * nb
                ha[i] = (2 * n - a * (k + int(a < 0))) * nb
            offlo = np.empty(len(sorted_ids), np.int32)
            offhi = np.empty(len(sorted_ids), np.int32)
            touched = np.empty(2 * np.max(starts[1:] - starts[:-1]) + 2, np.int32)
            for t in range(len(which) - 1):
                if which[t] == which[t + 1]:
                    continue
                bsum = np.zeros(blocks, np.int64)
                ssum = np.zeros(blocks, np.int64)
                used = np.zeros(blocks, np.uint8)
                minimum = 2 * nb
                maximum = 0
                for z in range(which[t], which[t + 1]):
                    i = sorted_ids[z] // r
                    j = sorted_ids[z] % r
                    if neg:
                        j = r - 1 - j
                    off = 2 * n * j * nb
                    l = nb // 2 + (off + la[i]) // (2 * n * r)
                    u = nb // 2 + (off + ha[i]) // (2 * n * r)
                    offlo[z] = l
                    offhi[z] = u
                    minimum = min(minimum, l)
                    maximum = max(maximum, u)
                    for b in range(l // size, u // size + 1):
                        used[b] = 1
                c = 0
                m = 0
                nt = 0
                for z in range(starts[t], starts[t + 1]):
                    (x, y, X, Y, h) = edges[z]
                    (a, b, v, rate, hx) = jump_entries(x, y, X, Y, h, k, n, nb, neg)
                    if b <= minimum:
                        c += hx
                        continue
                    if a > maximum:
                        continue
                    if a <= minimum:
                        c += v
                        m += rate
                    else:
                        delta[a] += v
                        slope[a] += rate
                        bsum[a // size] += v
                        ssum[a // size] += rate
                        touched[nt] = a
                        nt += 1
                    if b <= maximum:
                        delta[b] += hx - v
                        slope[b] -= rate
                        bsum[b // size] += hx - v
                        ssum[b // size] -= rate
                        touched[nt] = b
                        nt += 1
                for b in range(minimum // size, maximum // size + 1):
                    if used[b]:
                        v = c
                        s = m
                        for j in range(b * size, min((b + 1) * size, 2 * nb + 1)):
                            v += delta[j]
                            s += slope[j]
                            cols[j] = max(0, v + s * j)
                    c += bsum[b]
                    m += ssum[b]
                for z in range(which[t], which[t + 1]):
                    length = 0
                    for j in range(offlo[z], offhi[z] + 1):
                        length = max(length, cols[j])
                    length = min(length, P * max_h)
                    upper = (length * MASS_SCALE + P * HEIGHT - 1) // (P * HEIGHT)
                    result[group, z] += upper * upper
                for z in range(nt):
                    j = touched[z]
                    delta[j] = 0
                    slope[j] = 0
    return result

def compute(h, phi, ids, r, n, nb, divs, depth, threads, progress=False):
    """Return four-chart squared chord sums, in the given sorted root order. Check fixed-width arithmetic bounds before the sweep."""
    assert r <= Q and Q % r == 0 and (nb >= 32) and (nb % 32 == 0) and (2 * n * P % (2 * nb) == 0)
    assert 1 <= n <= 65536 and nb <= 131072 and (divs <= 1048576) and (0 <= depth <= 6)
    assert 2 * n * r * nb < 2 ** 61
    assert int(h.max()) * P * MASS_SCALE < 2 ** 63 and 4 * n * (int(h.max()) * MASS_SCALE // HEIGHT + 1) ** 2 < 2 ** 63
    set_num_threads(threads)
    bins = root_levels(phi, ids, r, divs)
    order = np.argsort(bins, kind='stable')
    (labels, counts) = np.unique(bins, return_counts=True)
    which = np.r_[0, counts.cumsum()]

    @lru_cache(None)
    def node(x, y):
        return int(clock_value(phi, x * (Q // P), y * (Q // P), False))
    answer = np.empty(len(ids), np.int64)
    for a in range(0, len(labels), 256):
        b = min(len(labels), a + 256)
        chunks = []
        starts = [0]
        for t in labels[a:b]:
            es = sliced_edges(h, phi, (int(t) * Q + divs - 1) // divs, depth, node)
            chunks.append(np.asarray(es, np.int64).reshape(-1, 5))
            starts.append(starts[-1] + len(es))
        edges = np.concatenate(chunks)
        if len(edges):
            sizes = np.abs(edges[:, 4]) * (edges[:, 2] - edges[:, 0])
            largest = int(sizes.max())
            assert largest * (2 * n * P // nb + 2) < 2 ** 62
            sums = [int((sizes[starts[j]:starts[j + 1]] + 2).sum()) for j in range(len(starts) - 1)]
            assert max(sums) * (2 * nb + 3) * 8 < 2 ** 63
        pos = order[which[a]:which[b]]
        partial = sparse_sweep(edges, np.array(starts), ids[pos], which[a:b + 1] - which[a], r, n, nb, threads, int(h.max()))
        answer[pos] = partial.sum(axis=0)
        if progress and ((a // 256 + 1) % 8 == 0 or b == len(labels)):
            print("Grid", r, "checked", int(which[b]), "of", len(ids), "boxes", flush=True)
    tr = ids % r * r + ids // r
    ix = np.searchsorted(ids, tr)
    assert np.array_equal(ids[ix], tr)
    return answer + answer[ix]
