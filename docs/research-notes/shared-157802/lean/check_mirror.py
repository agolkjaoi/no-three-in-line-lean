"""Check the geometry and role masks of the saved pivot trees.

Uses standard-library integer arithmetic. The optional argument is the
original full replay ZIP, for a bytewise provenance check. This program
does not infer an angular inequality from any leaf code.
"""
from collections import Counter
from hashlib import sha256
from io import BytesIO
from json import loads
from pathlib import Path
import sys
from zipfile import ZipFile

from check_data import DEFAULT, HERE, PIN, array

SOURCE = "607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe"
TREES = "ef4c706efbfb99a8f7a1db9d6ef0c7c9a9f56a36cb973ed00bfb9539e089069c"
HEADER = "ff6349b8e15cebcf04f13a17703e93cbef6b807f10369c696cd8ee36adbc5670"
STEPS = (12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76)
TICKS = (978*10**9, 1052*10**9, 1120*10**9)
DEPTH = 14
SCALE = 1 << DEPTH
LEAVES = frozenset(b"ABCDEFGHIJKLMNOPabcdefghijqrstuvwx")
SPLIT = ord("S")
ROOTS, SHARDS = 23949, 120


def read(path, pin):
    buf = path.read_bytes()
    if sha256(buf).hexdigest() != pin:
        raise ValueError(f"unexpected archive {path.name}")
    return ZipFile(BytesIO(buf))


def roots():
    with read(DEFAULT, PIN) as z:
        g = array(z, "G", (160,160), 160*160)
        t = array(z, "T", (161,161), 161*161)
    assert min(t) > -10**13 and max(t) < 10**13
    seen = set()
    out = []
    for i in range(160):
        for j in range(i+1):
            if not g[160*i+j]:
                continue
            for h in range(1+(i != j)):
                root = i, j, h
                mate = j, i, 1-h
                assert root not in seen and mate not in seen
                seen.update((root, mate))
                offset = i-j
                dist = min(abs(offset), abs(offset+1-2*h))
                early = sum(dist >= x for x in STEPS)
                assert early == sum(abs(2*offset+1-2*h) >= 2*x for x in STEPS)
                a = 161*i+j
                # On a fixed source triangle the interpolated field is affine.
                vals = (t[a], t[a+(1-h)*161+h], t[a+162])
                out.append((early, *(v*SCALE for v in vals)))
    assert seen == {(i,j,h) for i in range(160) for j in range(160)
                    for h in (0,1) if g[160*i+j] > 0}
    assert len(out) == ROOTS
    return out


def members(z):
    keys = [f"cover_0_{ROOTS}_{i}_of_{SHARDS}.tree" for i in range(SHARDS)]
    assert sorted(z.namelist()) == sorted(keys)
    for i, key in enumerate(keys):
        rec = z.read(key)
        head, body = rec.split(b"\n", 1)
        assert loads(head) == dict(sha256=HEADER, shard=i, shards=SHARDS, start=0, stop=ROOTS)
        yield i, body


def walk(pool, records):
    c0, c1, c2 = (v*SCALE for v in TICKS)
    sizes = [0]*(DEPTH+1)
    costs = [0]*21
    codes = Counter()
    # Ancestor offsets of the saved shared-price methods a..j and q..x.
    gaps = (1,1,2,2,2,2,1,0,2,3)
    family = Counter()
    more = extra = 0
    parent = [None]*(DEPTH+1)
    splits = mixed = count = 0
    for shard, data in records:
        idx = 0
        for k in range(shard, ROOTS, SHARDS):
            first, a, b, c = pool[k]
            count += 1
            stack = [(0, a, b, c)]
            while stack:
                level, a, b, c = stack.pop()
                assert idx < len(data), (shard, k, "premature end")
                token = data[idx]
                idx += 1
                if token == SPLIT:
                    assert level < DEPTH
                    assert ((a+b) | (b+c) | (c+a)) & 1 == 0
                    d, e, f = (a+b)//2, (b+c)//2, (c+a)//2
                    parent[level+1] = (min(a,b,c), max(a,b,c))
                    level += 1
                    # Push in reverse order for depth-first traversal.
                    stack.extend(((level,d,e,f),(level,f,e,c),(level,d,b,e),(level,a,d,f)))
                    splits += 1
                    continue
                assert token in LEAVES, (shard, k, token)
                lo, hi = min(a,b,c), max(a,b,c)
                n = 0
                if lo < c0:
                    costs[first] += 1
                    n += 1
                if hi >= c0 and lo < c1:
                    costs[18] += 1
                    n += 1
                if hi >= c1 and lo < c2:
                    costs[19] += 1
                    n += 1
                if hi >= c2:
                    costs[20] += 1
                    n += 1
                assert n >= 1
                early, late = lo < c0, hi >= c0
                if token <= ord("P"):
                    assert token <= ord("H")
                    mode = "original"
                elif token <= ord("j"):
                    mode = "shared"
                    assert level >= gaps[token-ord("a")]
                else:
                    mode = "restricted"
                    assert level >= 1+gaps[token-ord("q")]
                    p, q = parent[level]
                    assert p <= lo <= hi <= q
                    d = ((p < c0) + (q >= c0 and p < c1) +
                         (q >= c1 and p < c2) + (q >= c2)) - n
                    assert d >= 0
                    more += d > 0
                    extra += d
                family[mode, early, late] += 1
                mixed += n > 1
                sizes[level] += 1
                codes[token] += 1
        assert idx == len(data), (shard, "trailing records")
    assert count == ROOTS
    assert splits == 5016797 and sum(sizes) == count+3*splits == 15074340
    assert sizes == [195,1235,12380,87066,2871122,9859335,1813174,399739,29206,888,0,0,0,0,0]
    assert costs == [10636,10456,6073,9122,75501,27982,11538,8968,94252,30634,14197,
                     13710,118922,42862,14098,15192,54283,85551,590185,491402,13380559]
    assert sum(costs) == 15106123 and mixed == 31783
    assert len(codes) == 21
    print("PASS 120 complete shards covering", count, "roots,", splits, "splits,", sum(sizes), "leaves")
    print("Leaves at depths 0..14", sizes)
    print("Retained role counts", costs)
    print("Role checks", sum(costs), "multi-role leaves", mixed, "different leaf codes", len(codes))
    assert family == {("original", True, False): 629560,
                      ("restricted", False, True): 1354028,
                      ("restricted", True, True): 5907,
                      ("shared", False, True): 13076335,
                      ("shared", True, True): 8510}
    assert more == extra == 2713
    print("Counts by (method, early possible, late possible)", sorted(family.items()))
    print("Parent masks with extra roles", more, "extra tests before caching", extra)
    print("Structural checks only. No angular prices computed.")


if __name__ == "__main__":
    if not __debug__ or len(sys.argv) > 2:
        raise SystemExit("Run python -E -B -S check_mirror.py [full_replay.zip] with assertions on.")
    with read(HERE/"pivot_trees.zip", TREES) as z:
        if len(sys.argv) == 2:
            with read(Path(sys.argv[1]), SOURCE) as original:
                assert all(z.read(k) == original.read("run157802/"+k) for k in z.namelist())
                print("PASS exact tree member provenance")
        walk(roots(), members(z))
