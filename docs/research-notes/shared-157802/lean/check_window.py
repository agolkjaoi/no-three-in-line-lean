"""Compare the 12-value strip test with the bounding-box calculation.

Use one deterministic saved shared-method leaf per shard. All geometry,
clocks, index ranges and upper roundings use integers. This is a sample of
strip caps. It does not decide whether a cap replaces a bin or passes a leaf.
Run python -E -B -S check_window.py with the two embedded archives.
"""
from collections import Counter
from check_mirror import (array, read, members, DEFAULT, PIN, HERE, TREES, SHARDS,
                          SPLIT, TICKS, ROOTS)
from check_fold import METHODS

D = 1638400000
W = 160
DEN = W*10**6


def data():
    with read(DEFAULT, PIN) as z:
        g = array(z, "G", (160,160), 160*160)
        t = array(z, "T", (161,161), 161*161)
        s = array(z, "S", (161,161), 161*161)
    roots = [(i,j,h) for i in range(W) for j in range(i+1)
             if g[W*i+j] for h in range(1+(i != j))]
    assert len(roots) == ROOTS
    low = [min(s[k] for k in (a,a+1,a+161,a+162))
           for i in range(W) for j in range(W) for a in (161*i+j,)]
    return g,t,s,roots,low


def selected(shard, buf, roots, T, S):
    # Skip initial subtrees without decoding coordinates. A preorder split
    # consumes one pending node and adds four. Stop at the first usable leaf.
    offset = 0
    first = (shard*47) % 117
    for _ in range(first):
        todo = 1
        while todo:
            todo += 3 if buf[offset] == SPLIT else -1
            offset += 1
    for index in range(shard+first*SHARDS, ROOTS, SHARDS):
        i,j,h = roots[index]
        a = 161*i+j
        root = tuple((D*x,D*y,D*T[k],D*S[k]) for x,y,k in
                     ((i,j,a),(i+1-h,j+h,a+(1-h)*161+h),(i+1,j+1,a+162)))
        stack = [(root,None)]
        while stack:
            tri,parent = stack.pop()
            code = buf[offset]
            offset += 1
            if code == SPLIT:
                x,y,z = tri
                def half(p,q):
                    assert all((u+v)%2 == 0 for u,v in zip(p,q))
                    return tuple((u+v)//2 for u,v in zip(p,q))
                d,e,f = half(x,y),half(y,z),half(z,x)
                stack.extend((child,tri) for child in ((d,e,f),(f,e,z),(d,y,e),(x,d,f)))
                continue
            if code < ord("a") or max(z[2] for z in tri) < TICKS[0]*D:
                continue
            inherited = code >= ord("q")
            region = parent if inherited else tri
            key = code - ord("q" if inherited else "a")
            assert region and 0 <= key < (8 if inherited else 10)
            n,ratio,_ = METHODS[key]
            H = max(TICKS[0], max((z[3]+D-1)//D for z in region))
            return index,region,H,8*n*ratio,inherited
    raise AssertionError(("no shared sample",shard))


def compare(g,low,tri,H,f,chart,l,r,stats):
    # Points are measured in grid-cell units times D.
    pts = [(z[chart],z[1-chart]) for z in tri]
    xmin,xmax = min(x for x,y in pts),max(x for x,y in pts)
    ymin,ymax = min(y for x,y in pts),max(y for x,y in pts)
    old = strict = new = 0
    for i in range(W):
        a,b = i*D-xmax,(i+1)*D-xmin
        lo = ymin*f+min(a*l,a*r,b*l,b*r)
        hi = ymax*f+max(a*l,a*r,b*l,b*r)
        vals = [y*f+t*(d*D-x) for x,y in pts for t in (l,r) for d in (i,i+1)]
        x,y = min(vals),max(vals)
        assert lo <= x <= y <= hi
        L = max(0,(lo-1)//(D*f))
        R = min(159,hi//(D*f))
        def price(j):
            p = W*j+i if chart else W*i+j
            return g[p] if low[p] < H else 0
        J = range(L,R+1)
        base = max((price(j) for j in J), default=0)
        mid = max((price(j) for j in J if lo < (j+1)*D*f and j*D*f < hi),default=0)
        tight = max((price(j) for j in J if x < (j+1)*D*f and j*D*f < y),default=0)
        # Independent integer range implied by the two strict inequalities.
        start,end = max(0,x//(D*f)),min(159,(y-1)//(D*f))
        assert L <= start and end <= R
        assert tight == max((price(j) for j in range(start,end+1)),default=0)
        assert 0 <= tight <= mid <= base
        strict += mid
        old += base
        new += tight
        stats["slabs"] += 1
        stats["lower_max"] += tight < base
    old,strict,new = ((v+DEN-1)//DEN for v in (old,strict,new))
    assert 0 <= new <= strict <= old
    stats["strict_box"] += strict < old
    stats["coupled"] += new < strict
    stats["both"] += new < strict < old
    stats["strict_drop"] += old - strict
    stats["coupled_drop"] += strict - new
    stats["base_ticks"] += old
    stats["final_ticks"] += new
    stats["touch_axis"] += (l == 0 or r == 0) and new < old
    stats["blocks"] += 1
    stats["lower_cap"] += new < old
    stats["max_drop"] = max(stats["max_drop"],old-new)


def main():
    stats = Counter()
    g,T,S,roots,low = data()
    seen = set()
    with read(HERE/"pivot_trees.zip", TREES) as z:
        for shard,buf in members(z):
            idx,tri,H,f,parent = selected(shard,buf,roots,T,S)
            assert idx not in seen
            seen.add(idx)
            stats["parent"] += parent
            assert f//32 >= 64
            for chart in (0,1):
                for r in (1,2,4,8,16,32,64):
                    l = r//2
                    compare(g,low,tri,H,f,chart,l,r,stats)
                    compare(g,low,tri,H,f,chart,-r,-l,stats)
    assert len(seen) == SHARDS == 120
    assert stats["slabs"] == W*stats["blocks"] == W*SHARDS*28
    assert stats["lower_cap"] == stats["strict_box"]+stats["coupled"]-stats["both"]
    assert stats["base_ticks"] - stats["final_ticks"] == stats["strict_drop"]+stats["coupled_drop"]
    print("PASS strip windows on", len(seen), "distinct saved roots", dict(stats))
    print("Sampled caps only. No angular replay or accepted score implied.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    main()
