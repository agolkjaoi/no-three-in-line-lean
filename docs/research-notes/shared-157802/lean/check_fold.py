"""Run python -E -B -S check_fold.py from the extracted project.

Use the corrected widths and synthetic nonnegative role enclosures.
Exercise integer compression, restriction and upward rounding against a
separate rational evaluation of all 21 channels. No C++ code is executed.
The examples do not certify the geometric enclosures or replay the forest.
"""
from ast import literal_eval
from collections import Counter
from fractions import Fraction as F
from hashlib import sha256
from io import BytesIO
from math import isqrt
import re
from zipfile import ZipFile

from check_data import DEFAULT, HERE, PIN, array

ROLES, VERTICES = range(21), range(3)
R, T, M = 2**24, 10**6, 10**12
D, K = 6*M, 6*M+60000
PI = F(314159265358979, 10**14)
LABEL = [i//4 if i < 16 else i for i in ROLES]
# Ten (coarse mesh, ratio, depth) triples in schedule.py and one stress
# case at the largest permitted ratio and barycentric denominator.
METHODS = [(512,4,1), (512,2,1), (512,4,2), (512,4,2), (768,4,2),
           (1024,4,2), (2048,4,1), (4096,2,0), (512,2,2), (512,4,3),
           (512,16,4)]


def widths():
    raw = DEFAULT.read_bytes()
    assert sha256(raw).hexdigest() == PIN
    with ZipFile(BytesIO(raw)) as z:
        w = array(z, "W", (21,), 21)
    src = (HERE/"NTL157"/"Table.lean").read_text("utf8")
    nums, = re.findall(r"^def widths : List ℕ := (\[[\s\d,]+\])$", src, re.M)
    assert w == tuple(literal_eval(nums)) == tuple(sorted(w, reverse=True))
    assert int(re.search(r"^def F : ℕ := (\d+)$", src, re.M)[1]) == D
    return w


def matrix(w, v):
    def entry(i, j):
        m = min(w[i], w[j])
        if LABEL[i] != LABEL[j]:
            return K-max(2*m, 3*min(w[v], m))
        return K-(max(3*m, 6*min(w[v], m)) if LABEL[i] == LABEL[v] else 3*m)

    A = [[entry(i, j) for j in ROLES] for i in ROLES]
    # The common and within-group layers give a second expression.
    common = [max(2*x, 3*min(w[v], x)) for x in w]
    extra = [3*min(w[i], w[v]) if LABEL[i] == LABEL[v] else 3*w[i]-common[i]
             for i in ROLES]
    for i in ROLES:
        for j in ROLES:
            charge = min(common[i], common[j])
            if LABEL[i] == LABEL[j]:
                charge += min(extra[i], extra[j])
            assert D//2 < A[i][j] == K-charge <= D
    return A


def examples():
    # Index endpoints by 2*vertex + side, then role.
    for name, size in (("empty", 0), ("cut", 100000), ("above", 100001)):
        B = [[0]*21 for _ in range(6)]
        B[2][1] = size
        yield name, B
    B = [[0]*21 for _ in range(6)]
    B[0][20], B[2][0] = 1, 10**6
    yield "dropped", B
    yield "mixed", [[((i+7)*(a+17)*7919) % 138041 if (i+a) % 4 else 0
                     for i in ROLES] for a in range(6)]
    yield "large", [[10**8]*21 for _ in range(6)]


def up(x, d):
    assert x >= 0 and d > 0
    z = (x+d-1)//d
    assert (z-1)*d < x <= z*d
    return z


def dot(x, y):
    return sum(a*b for a, b in zip(x, y, strict=True))


def compress(name, B, A, counts):
    m = list(map(sum, zip(*B)))
    active = [i for i in ROLES if m[i]]
    p = [0]*21
    if not active:
        assert name == "empty" and not any(map(any, B))
        counts["empty"] += 1
        return 0, [0]*6, p
    s = 0
    while sum(m) >> s > 100000:
        s += 1
    assert s == 0 or sum(m)//2**(s-1) > 100000
    if name in ("cut", "above"):
        assert s == int(name == "above")
    h = [x >> s for x in m]
    assert 0 < sum(h) <= 100000
    row = [dot(a, h) for a in A]
    square = D*dot(h, row)
    den = isqrt(square)
    assert 0 < den**2 <= square < (den+1)**2
    eta = 3*R
    for i in active:
        p[i] = up(row[i]*R, den)
        assert 0 < p[i] <= 2*R
        eta = min(eta, p[i])
        counts["dropped"] += h[i] == 0
    assert eta == min(p[i] for i in active) < 3*R
    counts["sentinel_replaced"] += 1
    E = [sum((p[i]-eta)*b[i] for i in active) for b in B]
    if name == "dropped":
        # Wrongly removing role 20 after shifting would miss the charge
        # at the first endpoint, where it is the only nonzero role.
        assert h[20] == 0 and p[20] > eta and E[0] > 0
        assert D*eta**2 < R**2*A[20][20] <= D*(eta+E[0])**2
    return eta, E, p


def child_rows(depth):
    rows = [(1,0,0), (0,1,0), (0,0,1)]
    for j in (3, 1, 0, 2)[:depth]:
        a, b, c = rows
        def add(x, y):
            return tuple(t+u for t, u in zip(x, y))
        d, e, f = add(a, b), add(b, c), add(c, a)
        rows = ((add(a, a),d,f), (d,add(b, b),e), (f,e,add(c, c)), (d,e,f))[j]
    g = 1 << depth
    assert all(sum(row) == g and min(row) >= 0 for row in rows)
    return rows, g


def child_values(B, G, g, w, k, m, num, den):
    """Evaluate all channels in one step, using unrounded parent weights."""
    b = [dot(w, col) for col in zip(*G)]
    u = den*k+num
    weights = [x*y for x in b for y in (m*den-u, u)]
    divisor = sum(w)*g*m*den
    assert sum(weights) == divisor
    return [dot(weights, col) for col in zip(*B)], divisor


def assemble(E, eta, G, g, m, k, U, counts):
    P = []
    for i, row in enumerate(G):
        x = [dot(row, E[e::2]) for e in (0,1)]
        carry = [up(v, g) for v in x]
        counts["carry"] += sum(v % g != 0 for v in x)
        for e in (0,1):
            j = k+e
            y = (m-j)*carry[0] + j*carry[1]
            z = up(y, m) + eta*U[2*i+e]
            p = up(z, R)
            counts["piece"] += y % m != 0
            counts["price"] += z % R != 0
            exact = F((m-j)*x[0]+j*x[1], g*m) + eta*U[2*i+e]
            assert exact/R <= p < exact/R + 1 + F(2, R)
            P.append(p)
    return P


def costs(A, B, packet, depth, m, width, n, counts):
    eta, E, p = packet
    G, g = child_rows(depth)
    # A synthetic true vector J equal to the parent interpolation divided
    # by q. The finer total bound uses ceil(sum J) at each child endpoint.
    peak = max(map(sum, B))
    q = 23 if peak > 2*10**8 else (2 if peak > 10**6 else 1)
    w = (2, 3, 6)
    H = [0]*3
    exact_cost = [F(0)]*3
    near = []
    length = F(width, 8*n*m)
    for k in range(m):
        U = []
        for i in VERTICES:
            a = [int(i == j) for j in VERTICES]
            for e in (0,1):
                val, d = child_values(B, G, g, a, k, m, e, 1)
                U.append(up(sum(val), d*q))
        assert max(U) <= 10**8
        P = assemble(E, eta, G, g, m, k, U, counts)
        # Evaluate at an interior pivot and an interior slope, without
        # shifting the data or rounding the three intermediate divisions.
        b, d = child_values(B, G, g, w, k, m, 3, 7)
        e, d0 = child_values([[x] for x in E], G, g, w, k, m, 3, 7)
        assert d == d0 and e[0] == dot(b, [x-eta for x in p])
        def fine(V):
            return F(4*dot(w, V[::2])+3*dot(w, V[1::2]), 7*sum(w))
        total = fine(U)
        assert F(sum(b), q*d) <= total
        raw = F(dot(b, p), q*d*R)
        full = raw*R + eta*(total-F(sum(b), q*d))
        full += F((q-1)*sum((p[i]-eta)*b[i] for i in ROLES), q*d)
        quote = (eta*total+F(e[0], d))/R
        energy = F(dot(b, [dot(a, b) for a in A]), D*(q*d)**2)
        assert quote == full/R and 0 <= raw <= quote <= fine(P)
        assert fine(P)-quote < 1 + F(2, R)
        assert energy <= raw**2 <= quote**2 <= fine(P)**2
        # Exact integral check by Simpson's rule, with the vertex-plane
        # comparison used when restricting a bound to a smaller triangle.
        def integral(x, y):
            return length*(x*x + 4*((x+y)*F(1,2))**2 + y*y)/(6*T*T)
        bills = [x*x+x*y+y*y for x, y in zip(P[::2], P[1::2])]
        vertex = [integral(x,y) for x,y in zip(P[::2], P[1::2])]
        a, b0 = (F(dot(w, P[h::2]), sum(w)) for h in (0,1))
        assert integral(a,b0) <= dot(w, vertex)/sum(w)
        if width == 1:
            cap = max(U)
            assert energy <= cap**2
            near.append((cap, bills, vertex))
        for i in VERTICES:
            H[i] += bills[i]
            exact_cost[i] += vertex[i]
        counts["fine"] += 1
    counts["coarse"] += 1
    return H, exact_cost, near


def plane(A, B, packet, n, m, depth, wv, counts):
    # Repeat one coarse example throughout each width band. Split into
    # words *before* multiplying by the relative angular width.
    bands = [(1,n), (2,3*n//2), (4,3*n), (8,2*n)]
    assert n % 32 == 0 and n*m <= 8192
    assert sum(width*size for width, size in bands) == 4*8*n
    H = [0]*3
    exact_cost = [F(0)]*3
    for width, size in bands:
        raw, exact, near = costs(A, B, packet, depth, m, width, n, counts)
        if width == 1:
            first = near
        for i in VERTICES:
            high, low = divmod(size*raw[i], 2**64)
            assert high < 2**64
            counts["high"] += high > 0
            H[i] += width*((high << 64) + low)
            exact_cost[i] += size*exact[i]
            assert exact_cost[i] == F(H[i], 3*8*n*m*T**2)
    # First positive near-axis packet. Each dyadic block uses one common
    # bound on sum J from all its total endpoints, in place of a geometric
    # strip calculation. Apply the same choice at all three vertices.
    left = 0
    while left < m:
        right = max(1, 2*left)
        block = first[left:right]
        cap = max(t[0] for t in block)
        for _, bills, vertex in block:
            trial = [x-y+3*cap**2 for x, y in zip(H, bills)]
            assert all(x >= y for x, y in zip(H, bills))
            if max(trial) < max(H):
                assert max(bills) > 3*cap**2
                H = trial
                for i in VERTICES:
                    exact_cost[i] += F(cap**2, 8*n*m*T**2) - vertex[i]
                counts["alternate"] += 1
        left = right
    # Check the integer plane conversion and both sides of the final
    # normalized budget. At the late roles modulus equals width.
    for x, c in zip(H, exact_cost):
        assert c == F(x, 3*8*n*m*T**2)
        score = F(2*wv, M) + F(x, 8*n*m*T**2)/PI**2
        assert (score <= 1) == (c <= PI**2/3 * (1-F(2*wv, M)))
        counts["over"] += score > 1
        counts["under"] += score <= 1
    counts["planes"] += 1


def direct_examples(w):
    """Cross-check the active matrix product with the three Simpson samples."""
    triples = tuple((a, b) for a in VERTICES for b in VERTICES if a <= b)
    d = 8*512
    packets = comparisons = 0
    for v in range(18):
        A = matrix(w, v)
        accum = Counter()
        integrated = Counter()
        for h, (_, B) in zip((1, 2, 4, 8, 1, 4), examples(), strict=True):
            active = [i for i in ROLES if any(row[i] for row in B)]
            rows = [[sum(A[i][j]*b[j] for j in active) for i in active] for b in B]
            for a, b in triples:
                z = sum(rows[2*a][t]*(2*B[2*b][i]+B[2*b+1][i]) +
                        rows[2*a+1][t]*(B[2*b][i]+2*B[2*b+1][i])
                        for t, i in enumerate(active))
                def at(x, y, k):
                    # Twice the affine height at k/2 in each of 21 channels.
                    u = [(2-k)*i+k*j for i, j in zip(B[2*x], B[2*x+1])]
                    t = [(2-k)*i+k*j for i, j in zip(B[2*y], B[2*y+1])]
                    return dot(u, [dot(row, t) for row in A])
                samples = [at(a,b,k) for k in range(3)]
                assert samples == [at(b,a,k) for k in range(3)]
                integral = F(h*dot(samples, [1,4,1]), d*6*4*D*T*T)
                assert integral == F(h*z, d*6*D*M)
                accum[a,b] += h*z
                integrated[a,b] += integral
                comparisons += 1
            packets += 1
        mu = w[4*LABEL[v] if v < 16 else v]
        cap = max(integrated.values())
        assert cap == F(max(accum.values()), d*6*D*M)
        score = F(mu+w[v], M) + 3*F(max(accum.values()), d)/(6*M*D)/PI**2
        assert score == F(mu+w[v], M)+cap/(PI**2/3)
        assert (score <= 1) == (cap <= PI**2/3*(1-F(mu+w[v], M)))
    assert (packets, comparisons) == (108, 648)
    print("PASS direct integer and Simpson examples", packets, comparisons)


def main():
    w = widths()
    direct_examples(w)
    stats = Counter()
    for v in (18,19,20):
        A = matrix(w, v)
        for name, B in examples():
            packet = compress(name, B, A, stats)
            stats["packets"] += 1
            for n, ratio, depth in METHODS:
                plane(A, B, packet, n, ratio, depth, w[v], stats)
    assert stats["packets"] == 18 and stats["planes"] == 18*len(METHODS)
    assert stats["empty"] == 3 and stats["sentinel_replaced"] == 15
    assert stats["coarse"] == 4*stats["planes"]
    assert stats["fine"] == 4*18*sum(r for _, r, _ in METHODS)
    assert all(stats[k] > 0 for k in ("dropped","carry","piece","price","alternate",
                                      "high","under","over"))
    print("PASS exact shared price and child assembly examples", dict(stats))
    print("Synthetic enclosures only. No geometric or machine-code certificate.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    main()
