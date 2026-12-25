"""Independent checks for the 1.57802 draft (shared moduli and two clocks).

usage: python3 -B audit.py ARCHIVE COMMAND

ARCHIVE is ntl_157802_full_replay_20261225.zip.
Needs Linux or WSL, Python 3.10+, NumPy and g++ (C++17, OpenMP, __int128). Uses a fresh temporary directory for each run.

  quick             table, identities, forest, peaks, chords, leaves and rare
  table             exact mass, line loads, exponent sums, one admissible parameter choice
  identities        exact rational checks of the multiplier formulas in shared_ja.md section 5
  forest            a second parser for the 120 subdivision files
  peaks             H at the highest known points and at the counterexample to the first table
  scan              H on a quarter-cell grid, then along edges next to the high values (about 45 CPU minutes)
  chords COUNT      chord envelopes of source/fullcheck against this evaluator, role by role
  leaves N [SEED]   N random certified leaves: recompute the bound and compare it with H at random points
  rare              the same for every leaf that used method H, f or u
  roots top         every leaf of the 60 roots with the highest H and of 8 roots around the corrected clock entry
  roots N           every leaf of N random roots
The evaluator uses floating point and samples points. It can find a violation. It cannot certify H<1.
"""
import tempfile
import ctypes, json, math, multiprocessing, os, random, subprocess, sys, time, zipfile
from fractions import Fraction as F
from hashlib import sha256
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORK = None
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "4")
ZIP_SHA = "607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe"
TABLE_SHA = "eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049"
M = 10**12
DEN = 1638400000  # denominator of leaf vertices in source/fullcheck
ROOTS = 23949
# Roots containing the largest values found by "scan", followed by the roots around the corrected clock entry (138,3).
TOP_ROOTS = [21717, 22013, 22320, 22024, 22000, 23887, 22104, 23263, 22400, 23886, 23172, 22012, 22308, 22711, 23006,
             23528, 22983, 23264, 23707, 23708, 20850, 22313, 22608, 16958, 17230, 22701, 22393, 22688, 22675, 22676,
             22996, 22026, 22270, 23127, 12657, 22322, 23142, 20609, 23682, 19765, 19479, 22507, 20899, 13113, 12874,
             18871, 3518, 22076, 22269, 22279, 19688, 19689, 22875, 3658, 22280, 3250, 3386, 11014, 11238, 22802,
             17438, 17439, 17440, 17714, 17716, 17715, 17441, 17713]
np = None


def say(*a):
    print(*a, flush=True)


def prepare(source):
    """Extract the pinned archive, export the tables, build the programs."""
    global np
    import numpy
    np = numpy
    source = Path(source).resolve()
    assert sha256(source.read_bytes()).hexdigest() == ZIP_SHA, "unexpected archive"
    archive = WORK / "archive"
    with zipfile.ZipFile(source) as z:
        for name in z.namelist():
            assert archive in (archive / name).resolve().parents, name
        z.extractall(archive)
    assert sha256((archive / "extended/candidate.npz").read_bytes()).hexdigest() == TABLE_SHA, "unexpected table"
    for label, name in (("table", "extended/candidate.npz"), ("old_table", "original/extended/candidate.npz")):
        out = WORK / label
        out.mkdir(exist_ok=True)
        data = np.load(archive / name, allow_pickle=False)
        for key in "GTUSW":
            (data[key].astype("f8") / M).tofile(out / (key + ".bin"))
    for target, src, flags in (("risk_cli", "risk_cli.cpp", []), ("risk_lib.so", "risk_lib.cpp", ["-shared", "-fPIC"])):
        subprocess.run(["g++", "-std=c++17", "-O3", "-march=native", "-fopenmp", *flags,
                        "-o", str(WORK / target), str(HERE / src)], check=True)
    return archive


def build_verifier(archive):
    if not all((archive / "fullcheck" / (x + ".so")).exists() for x in ("support", "total", "price", "axis")):
        subprocess.run(["sh", str(archive / "fullcheck/build_axis.sh"), "audit"], check=True)


def risk(points, n, table="table", mode=""):
    """H and role at rows (x, y, i, j, upper, role); n slope midpoints per chart."""
    text = "\n".join("%.14f %.14f %d %d %d %d" % tuple(p) for p in points) + "\n"
    r = subprocess.run([str(WORK / "risk_cli"), str(WORK / table), str(n), mode], input=text, capture_output=True, text=True, check=True)
    out = np.array([list(map(float, line.split())) for line in r.stdout.splitlines()])
    assert len(out) == len(points) and np.isfinite(out).all()
    return out


def located(x, y):
    i, j = int(x), int(y)
    return (x, y, i, j, int(y - j > x - i), -1)


# ---------------------------------------------------------------- exact arithmetic

def table(archive):
    d = np.load(archive / "extended/candidate.npz", allow_pickle=False)
    G, W = d["G"], [int(x) for x in d["W"]]
    n = 160
    mass = F(sum(map(int, G.ravel())), M * n * n)
    assert mass == F(4039731200025609, 2560000000000000) > F(157802, 100000)
    say("mass", mass, float(mass))
    # Line loads: chord lengths by clipping, at every half-integer offset, for primitive directions (b,h) with b<=7.
    Gf, big, best = G / M, G.astype(object), []
    X, Y = np.indices((n, n))
    for b in range(1, 8):
        for h in range(-b, b + 1):
            if h == 0 or math.gcd(b, h) > 1:
                continue
            low = np.minimum.reduce([b * (Y + q) - h * (X + p) for p in (0, 1) for q in (0, 1)])
            first = int(low.min())
            load = np.zeros(2 * (int(low.max()) + b + abs(h) - first) + 1)
            for r2 in range(2 * (b + abs(h)) + 1):
                c = low + r2 / 2
                u, v = (b * Y - c) / h, (b * (Y + 1) - c) / h
                part = np.maximum(0, np.minimum(np.maximum(u, v), X + 1) - np.maximum(np.minimum(u, v), X)) * Gf / (n * b)
                np.add.at(load, (2 * (low - first) + r2).ravel(), part.ravel())
            k = int(load.argmax())
            best.append((load[k], b, h, F(k, 2) + first))

    def exact(b, h, c):
        cuts = sorted({F(x) for x in range(n + 1)} | {(b * y - c) / h for y in range(n + 1)})
        total = F(0)
        for u, v in zip(cuts, cuts[1:]):
            m = (u + v) / 2
            y = (c + h * m) / b
            if 0 <= m < n and 0 <= y < n:
                total += int(big[int(m)][int(y)]) * (v - u)
        return total / (n * b * M)
    best.sort(reverse=True)
    for value, b, h, c in best[:3]:
        e = exact(b, h, c)
        assert abs(float(e) - value) < 1e-11
        say("line load", (b, h), "offset", c, "=", e, float(e))
    axis = max(max(F(int(s), M * n) for s in G.sum(k)) for k in (0, 1))
    say("axis load", axis, float(axis), " height >= 8 at most", int(G.max()) / M / 8)
    assert max(axis, exact(*best[0][1:]), F(int(G.max()), 8 * M)) < 2
    # Exponents and the discount table.
    law = [i // 4 if i < 16 else i for i in range(21)]
    w = [F(x, M) for x in W]
    a = [w[4 * (i // 4)] if i < 16 else w[i] for i in range(21)]
    assert all(0 < y <= x for x, y in zip(a, w))
    e_star = max(x + y for x, y in zip(a, w))

    def lam(v, i, j):
        m = min(w[i], w[j])
        if law[i] == law[j]:
            return max(m / 2, min(w[v], m)) if law[i] == law[v] else m / 2
        return max(m / 3, min(w[v], m) / 2)
    every = [lam(v, i, j) for v in range(21) for i in range(21) for j in range(21)]
    say("max a+w =", float(e_star), " max a =", float(max(a)), " discounts from", float(min(every)), "to", float(max(every)))
    # One simultaneous choice of the auxiliary exponents, see FILTER_LEMMA_JA.md.
    kappa, theta, s, chi, eta = F(6, 100), F(15, 1000), F(3, 100), F(1, 100), F(1, 10**8)
    gap = 1 - e_star
    assert 0 < kappa < min(gap, 1 - max(every)) and 3 * theta < min(kappa, gap) and 2 * s < gap - kappa
    assert chi < min(theta, s, gap / 4) and 0 < eta < min(every)
    say("kappa=0.06 theta=0.015 s=0.03 chi=0.01 eta=1e-8 satisfy every inequality; 1-e* =", float(gap))
    assert max(a) > 1 - 2 * max(a)
    say("the older ranges a<kappa<1-2a (cluster_ja) and a<kappa<1-e, e=2a (layered.tex) are empty for a =", float(max(a)))


def identities(archive=None, cases=160):
    """Average of F over all residues equals D_ib; F(sigma)=0 for sigma!=0 below the threshold; F<=1+p/(2bR_x)."""
    rng = random.Random(4)

    def arcs(coef, shift, r, period):
        c, s, out = abs(coef), shift if coef > 0 else -shift, []
        for m in range(math.floor((s - r) / period) - 1, math.ceil((s + c * period + r) / period) + 2):
            lo, hi = max((m * period - r - s) / c, F(0)), min((m * period + r - s) / c, F(period))
            if hi > lo:
                out.append((lo, hi))
        return sorted(out)

    def common(P, Q):
        i = j = 0
        total = F(0)
        while i < len(P) and j < len(Q):
            lo, hi = max(P[i][0], Q[j][0]), min(P[i][1], Q[j][1])
            total += max(hi - lo, 0)
            if P[i][1] < Q[j][1]:
                i += 1
            else:
                j += 1
        return total
    averaged = vanished = 0
    for _ in range(cases):
        p, b = rng.choice([23, 31, 43, 61]), 0
        b = rng.randrange(1, 14)
        i = rng.choice([x for x in range(-b, b) if x and math.gcd(x, b) == 1])
        k = b - i
        if i * b * k % p == 0:
            continue
        rx, ry = F(1, rng.randrange(3, 40)), F(1, rng.randrange(3, 40))

        def value(s0, sigma):
            hit = common(arcs(i, s0 - i * i * sigma, rx, p), arcs(b, s0 - b * b * sigma, ry, p))
            return hit / p * (p / (2 * rx)) * (p / (2 * ry))
        s0 = F(rng.randrange(997 * p), 997)
        values = [value(s0, x) for x in range(p)]
        assert sum(values) / p == common(arcs(i, s0, rx, 1), arcs(b, s0, ry, 1)) / (2 * rx) / (2 * ry)
        assert max(values) <= 1 + F(p) / (2 * b * rx)
        averaged += 1
        rv = F(1, rng.randrange(3, 60))
        s0 = rv * F(rng.randrange(-100, 101), 100)
        if b * rx + abs(i) * ry + k * rv < 1:
            assert all(value(s0, x) == 0 for x in range(1, p))
            vanished += 1
    say("average over sigma equals D_ib exactly in", averaged, "cases; F vanishes for sigma != 0 in", vanished, "cases below the threshold")


# ---------------------------------------------------------------- subdivision files

def read_tree(archive, shard):
    raw = (archive / f"run157802/cover_0_{ROOTS}_{shard}_of_120.tree").read_bytes()
    head, tree = raw.split(b"\n", 1)
    header = json.loads(head)
    assert (header["shard"], header["shards"], header["start"], header["stop"]) == (shard, 120, 0, ROOTS)
    return tree


def leaves_of_shard(archive, shard, wanted=None):
    """{root: [(path, method), ...]} in depth-first order. Asserts that every byte is used and every split has four children."""
    tree, at, out = read_tree(archive, shard), 0, {}
    for root in range(shard, ROOTS, 120):
        stack, found = [""], []
        while stack:
            path = stack.pop()
            code = tree[at:at + 1]
            at += 1
            assert code and len(path) <= 14
            if code == b"S":
                stack.extend(path + k for k in "3210")
            else:
                assert code in b"ABCDEFGHIJKLMNOPabcdefghijqrstuvwx"
                found.append((path, code.decode()))
        if wanted is None or root in wanted:
            out[root] = found
    assert at == len(tree)
    return out


def forest(archive):
    count, roots, methods = 0, 0, {}
    for shard in range(120):
        for found in leaves_of_shard(archive, shard).values():
            roots += 1
            count += len(found)
            for _, m in found:
                methods[m] = methods.get(m, 0) + 1
    assert (roots, count) == (ROOTS, 15074340)
    say("roots", roots, "leaves", count, "no open leaf, every split complete; methods", dict(sorted(methods.items())))


# ---------------------------------------------------------------- the size of H

def peaks(archive=None):
    known = [(152.9999999, 10.15), (154.0000001, 16.72), (152.0595, 151.19), (159.253, 114.0000001), (154.0000001, 56.81),
             (157.0000001, 54.73), (158.0000001, 54.25)]
    pts = [located(*q) for q in known]
    say("H includes the 1e-8 cushion. Slopes per chart: 65536.")
    baseline = risk(pts, 65536, mode="uncushioned")
    scores = risk(pts, 65536)
    assert (scores[:,0] >= baseline[:,0]).all()
    say("First probe, without and with cushion: %.12f %.12f" % (baseline[0,0], scores[0,0]))
    for q, (h, v) in zip(known, scores):
        say("H = %.7f  role %d  at (%.7f, %.7f)" % (h, v, *q))
        assert h < 1
    bad = [(137.999999, 2.865, 137, 2, 0, -1)]
    old, new = risk(bad, 65536, "old_table", "uncushioned")[0, 0], risk(bad, 65536)[0, 0]
    say("at (137.999999, 2.865): old without cushion %.12f, corrected with cushion %.12f" % (old, new))
    assert old > 1.00016344 and new < 1


def scan(archive=None):
    G = np.fromfile(WORK / "table/G.bin").reshape(160, 160)
    T = np.fromfile(WORK / "table/T.bin").reshape(161, 161)
    eps, rows, seen = 1e-7, [], set()

    def stage(t):
        return int(t >= .978) + int(t >= 1.052) + int(t >= 1.12)
    for i in range(160):
        for j in range(i + 1):
            if G[i, j] <= 0:
                continue
            for up in ((0,) if i == j else (0, 1)):
                tri = np.array([[i, j], [i, j + 1] if up else [i + 1, j], [i + 1, j + 1]], float)
                tv = (T[i, j], T[i, j + 1] if up else T[i + 1, j], T[i + 1, j + 1])
                for a in range(5):
                    for b in range(5 - a):
                        w = np.array([a, b, 4 - a - b]) / 4 * (1 - 3 * eps) + eps
                        p, st = w @ tri, stage(w @ np.array(tv))
                        key = (round(p[0] * 16), round(p[1] * 16), st if st else (0, round((i - j) + (0.5 - up), 1)))
                        if key not in seen:
                            seen.add(key)
                            rows.append((p[0], p[1], i, j, up, -1))
    grid = np.c_[np.array(rows), risk(rows, 512)]
    say("quarter-cell grid:", len(rows), "points, 512 slopes per chart, largest H %.6f" % grid[:, 6].max())
    for v in range(21):
        m = grid[grid[:, 7] == v]
        k = m[:, 6].argmax()
        say("  role %2d  points %6d  largest %.6f at (%.4f, %.4f)" % (v, len(m), m[k, 6], m[k, 0], m[k, 1]))
    seen, rows, e = set(), [], 1e-7
    for r in grid[grid[:, 6] > 0.9990]:
        x, y = round(r[0] * 4) / 4, round(r[1] * 4) / 4

        def whole(q):
            return abs(q - round(q)) < 1e-9
        near = []
        for k in range(-3, 4):
            d = k / 16
            near += [(x, y + d)] * whole(x) + [(x + d, y)] * whole(y) + [(x + d, y + d)] * whole(x - y)
            near += [(x + d, y), (x, y + d)] if k in (-1, 1) else []
        for u, v in near:
            edge = whole(u) or whole(v) or whole(u - v)
            for sx in (-e, e):
                X, Y = u + sx, v + 3e-8
                if not (0 < X < 160 and 0 < Y < 160) or G[int(X), int(Y)] <= 0:
                    continue
                key = (round(u * 64), round(v * 64)) + (((sx > 0),) if edge else ())
                if key not in seen:
                    seen.add(key)
                    rows.append(located(X, Y))
    edges = np.c_[np.array(rows), risk(rows, 1024)]
    say("edges near values above 0.9990:", len(rows), "points, 1024 slopes per chart")
    for k in np.argsort(-edges[:, 6])[:8]:
        say("  H = %.6f at (%.7f, %.7f)" % (edges[k, 6], edges[k, 0], edges[k, 1]))
    assert max(grid[:, 6].max(), edges[:, 6].max()) < 1


# ---------------------------------------------------------------- against source/fullcheck

def use_verifier(archive):
    build_verifier(archive)
    sys.path.insert(0, str(archive / "fullcheck"))
    import schedule
    return schedule


def chords(archive, samples=512, seed=2):
    vf = use_verifier(archive)
    lib = ctypes.CDLL(str(WORK / "risk_lib.so"))
    lib.risk_open.restype = lib.risk_chords.restype = None
    lib.risk_open(str(WORK / "table").encode())
    rng, npr = random.Random(seed), np.random.default_rng(seed)
    roots = list(vf.universe())
    mixed = [r for r in roots if len(vf.roles(r, vf.vertices(r))) > 1]

    def bins(n):
        out = []
        for q, (l, r) in enumerate([(0, 1), (1, 4), (4, 16), (16, 32)]):
            f = n * (8 >> q)
            for chart in (0, 1):
                for sign in (1, -1):
                    a, b = l * f // 32, r * f // 32
                    a, b = (a, b) if sign > 0 else (-b, -a)
                    out += [(chart, k / f, (k + 1) / f) for k in range(a, b)]
        return np.array(out)

    def ptr(x):
        return ctypes.c_void_p(x.ctypes.data)
    cases, count, low, low_total = 0, 0, 1.0, 1.0
    assert samples > 0
    while cases < samples:
        root = rng.choice(mixed if cases % 4 == 0 else roots)
        z = vf.vertices(root)
        for _ in range(rng.randrange(12)):
            z = vf.parts(z)[rng.randrange(4)]
        v, n = rng.choice(vf.roles(root, z)), rng.choice([64, 128, 192, 256, 512])
        env, b = vf.chord(z, (*root, v), n, 2, True), bins(n)
        bary = npr.dirichlet([.4] * 3, len(b)) * (1 - 3e-9) + 1e-9
        a = npr.uniform(0, 1, len(b))
        a = np.where(npr.random(len(b)) < .2, npr.choice([1e-9, 1 - 1e-9], len(b)), a)
        P = np.ascontiguousarray(bary @ (np.array(z, float) / DEN))
        t = np.ascontiguousarray(b[:, 1] + a * (b[:, 2] - b[:, 1]))
        Q = np.ascontiguousarray(np.tile(np.array([*root, v], dtype=np.int32), (len(b), 1)))
        ch, mine = np.ascontiguousarray(b[:, 0].astype(np.int32)), np.zeros((len(b), 21))
        lib.risk_chords(len(b), ptr(P), ptr(Q), ptr(ch), ptr(t), ptr(mine))
        weight = np.c_[1 - a, a]
        low = min(low, (np.einsum("ijkl,ij,ik->il", env, bary, weight) / 1e6 - mine).min())
        if v >= 18:
            total = vf.chord(z, (*root, v), n, 2, True, True)
            low_total = min(low_total, (np.einsum("ijkl,ij,ik->il", total, bary, weight)[:, 0] / 1e6 - mine.sum(1)).min())
        cases += 1
        count += len(b)
        assert np.isfinite(mine).all()
        assert min(low, low_total) > -1e-9, (root, v, n)
    say("envelopes: %d triangles, %d slopes, 21 roles each. Smallest (envelope - chord): per role %.1e, total chord %.1e" % (cases, count, low, low_total))


def worker_start(archive):
    global VF
    os.environ["OMP_NUM_THREADS"] = "1"
    sys.path.insert(0, str(Path(archive) / "fullcheck"))
    import schedule
    VF = schedule
    VF.ROOTLIST = list(schedule.universe())


def recompute(job):
    """One root and some of its leaves: exact bounds, one flag per leaf, and the leaf vertices."""
    number, found = job
    root = VF.ROOTLIST[number]
    out = []
    for path, method in found:
        z = VF.vertices(root)
        for d in path:
            z = VF.parts(z)[int(d)]
        bound = VF.attempt(root, z, VF.decode(method.encode()), 1)
        out.append((float(bound), bool(bound < 1), z, len(VF.roles(root, z))))
    return number, root, out


def compare(archive, jobs, points, seed, label):
    build_verifier(archive)
    start, npr, rows, bounds, total = time.time(), np.random.default_rng(seed), [], [], 0
    with multiprocessing.get_context("spawn").Pool(min(len(jobs), int(os.getenv("WORKERS", "4"))), worker_start, (str(archive),)) as pool:
        for number, root, res in pool.imap(recompute, jobs):
            for bound, ok, z, roles in res:
                assert ok, (label, number, root, bound)
                total += 1
                for _ in range(points * roles):
                    x, y = (npr.dirichlet([.4] * 3) * (1 - 3e-6) + 1e-6) @ (np.array(z, float) / DEN)
                    rows.append((x, y, *root, -1))
                    bounds.append(bound)
    bounds = np.array(bounds)
    gap = bounds - risk(rows, 512)[:, 0]  # 512 slopes can be off by about 2e-4, so refine everything close
    order = np.argsort(gap)
    for k, slopes in ((order[:max(24, int((gap < 2.5e-4).sum()))], 4096), (None, 32768)):
        k = np.argsort(gap)[:24] if k is None else k
        gap[k] = bounds[k] - risk([rows[q] for q in k], slopes)[:, 0]
    say("%s: %d leaves recomputed, all below 1, largest bound %.12f" % (label, total, bounds.max()))
    say("  smallest (bound - H) over %d random points of these leaves: %.2e, after refining close points to 4096 and 32768 slopes; %.0f s"
        % (len(rows), gap.min(), time.time() - start))
    assert gap.min() > 0


def leaves(archive, number=400, seed=11):
    rng, pool = random.Random(seed), []
    shards = rng.sample(range(120), min(120, max(4, number // 25)))
    for s in shards:
        every = [(root, path, m) for root, found in leaves_of_shard(archive, s).items() for path, m in found]
        pool += rng.sample(every, min(len(every), number // len(shards) + 1))
    rng.shuffle(pool)
    compare(archive, [(r, [(path, m)]) for r, path, m in pool[:number]], 2, seed, "random leaves (seed %d)" % seed)


def rare(archive):
    jobs = []
    for s in range(120):
        for root, found in leaves_of_shard(archive, s).items():
            some = [x for x in found if x[1] in "Hfu"]
            if some:
                jobs.append((root, some))
    compare(archive, jobs, 1, 100, "every leaf with method H, f or u")


def roots(archive, which):
    chosen = TOP_ROOTS if which == "top" else random.Random(77).sample(range(ROOTS), int(which))
    found = {}
    for s in sorted({r % 120 for r in chosen}):
        found.update(leaves_of_shard(archive, s, set(chosen)))
    compare(archive, [(r, found[r]) for r in chosen], 1, 100, "all leaves of %d roots (%s)" % (len(chosen), "60 with the highest H, 8 around the corrected clock entry" if which == "top" else "random"))


def quick(archive):
    for job in (table, identities, forest, peaks, chords, leaves, rare):
        say("==", job.__name__)
        job(archive)
    say("ALL QUICK CHECKS FINISHED")


def main():
    global WORK
    if len(sys.argv) < 3 or not __debug__:
        raise SystemExit(__doc__)
    name, rest = sys.argv[2], sys.argv[3:]
    jobs = dict(quick=quick, table=table, identities=identities, forest=forest, peaks=peaks,
                scan=scan, rare=rare, chords=lambda a, n=512: chords(a, int(n)),
                leaves=lambda a, n=400, s=11: leaves(a, int(n), int(s)), roots=roots)
    if name not in jobs:
        raise SystemExit(__doc__)
    with tempfile.TemporaryDirectory(prefix="audit157802_") as tmp:
        WORK = Path(tmp).resolve()
        archive = prepare(sys.argv[1])
        jobs[name](archive, *rest)


if __name__ == "__main__":
    main()
