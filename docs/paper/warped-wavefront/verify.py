"""Check the warped-wavefront input and, optionally, recompute every angular box."""
import argparse
from fractions import Fraction as F
from hashlib import sha256
import json
from pathlib import Path
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "wavefront"))
from replay import D_STAR, check_sieve, terminal_loads


def digest_array(array):
    return sha256(array.astype("<i8").tobytes()).hexdigest()


def finite_allowance(height, nodes):
    # M=10^48. Bound the width of the extra band by 5/sqrt(M)
    # and the affected chord length by 14*(4k+1)*M^(-1/4).
    k = len(nodes)-1
    differences = [abs(row[i+1]-row[i]) for row in nodes for i in range(k)]
    coordinate_slope = F(k*max(differences), 10**6)
    assert 4*coordinate_slope <= 10**24
    return 4*D_STAR*height**2*F(14*(4*k+1), 10**12)


def discarded_mass(h, side, ids):
    import numpy as np
    # Each fine box intersects at most four density cells. Work in units
    # of 1/(20*side) along each coordinate.
    i, j = ids//side, ids%side
    u, v = i*20//side, j*20//side
    x = np.minimum(20, (u+1)*side - i*20)
    y = np.minimum(20, (v+1)*side - j*20)
    U, V = np.minimum(19,u+1), np.minimum(19,v+1)
    value = (x*y*h[u,v] + (20-x)*y*h[U,v] + x*(20-y)*h[u,V]
             + (20-x)*(20-y)*h[U,V])
    assert len(ids)*400*int(h.max()) < 2**63
    return F(int(value.sum()), (20*side)**2*10000)


def main():
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--bounds-only", action="store_true", help="use the recorded angular enclosures")
    mode.add_argument("--replay", action="store_true", help="recompute all angular enclosures")
    mode.add_argument("--controls", action="store_true", help="run rational controls and recheck a sample from each stage")
    parser.add_argument("--threads", type=int, default=6)
    parser.add_argument("--data-dir", type=Path, default=HERE, help="directory containing the paired input and cover record")
    args = parser.parse_args()
    if args.threads < 1:
        parser.error("a positive thread count is required")
    data = json.loads((args.data_dir/"input.json").read_text(encoding="ascii"))
    record = json.loads((args.data_dir/"record.json").read_text(encoding="ascii"))
    h, phi = data["heights"], data["clock"]
    assert data["height_denominator"] == 10000 and data["clock_denominator"] == 10**6
    assert len(h)==20 and all(len(row)==20 for row in h)
    assert len(phi) in (11,21) and all(len(row)==len(phi) for row in phi)
    assert all(type(v) is int and 0<=v<100000 for row in h for v in row)
    assert all(type(v) is int and abs(v)<200000 for row in phi for v in row)
    assert h==list(map(list,zip(*h))) and phi==list(map(list,zip(*phi)))
    assert sha256(json.dumps([h,phi]).encode()).hexdigest() == record["input_sha256"]
    scale = F(record["scale"])
    assert 0 < scale <= 1
    mass = F(sum(map(sum,h)), 400*10000)
    height = F(max(map(max,h)),10000)
    assert mass==F(data["mass"])==F(record["input_mass"]) and height==F(data["max_height"])
    assert scale*height <= 6  # Time intervals have length 6 and every rate is at most one.
    check_sieve()
    loads = terminal_loads(h)
    assert list(loads.values())==list(map(F,data["capacities"]))
    assert scale*max(max(loads.values()),height/7)<F(1995,1000) and scale*height/13<F(4,5)
    error = finite_allowance(height,phi)
    assert error==F(record["finite_error"])
    previous_side = None
    remaining = None
    largest = F(0)
    assert record["stages"]
    for level in record["stages"]:
        side = level["root_grid"]
        n = level["angles"]
        test = F(level.get("test_scale", str(scale)))
        assert test >= scale
        assert 20 <= side and 10**48 % side == 0
        if previous_side is None:
            assert level["checked"] == side**2
        else:
            assert side % previous_side == 0
            assert level["checked"] == prior_count*(side//previous_side)**2
        prior_count = level["unresolved"]
        assert 0 <= prior_count <= level["checked"]
        if args.replay:
            import numpy as np
            from enclose import compute
            if remaining is None:
                ids = np.arange(side**2, dtype=np.int64)
            else:
                factor = side//previous_side
                origin = (remaining//previous_side)*factor*side + (remaining%previous_side)*factor
                ids = np.sort(np.concatenate([origin+i*side+j for i in range(factor) for j in range(factor)]))
            assert digest_array(ids)==level["ids_sha256"]
            scores = compute(np.array(h), np.array(phi), ids, side, n, level["intercepts"],
                             level["time_divisions"], level["triangle_depth"], args.threads,
                             progress=True)
            assert digest_array(scores)==level["score_sha256"]
            limit = (1/test**2-error)*(2*n*10**10)/D_STAR
            good = scores <= (limit.numerator-1)//limit.denominator
            maximum = int(scores[good].max()) if np.any(good) else 0
            remaining = ids[~good]
            assert maximum==level["max_accepted_score"] and len(remaining)==prior_count
            print("Recomputed",len(ids),"boxes on grid",side,"with",len(remaining),"unresolved",flush=True)
        bound = scale**2*(level["max_accepted_score"]*D_STAR/(2*n*10**10)+error)
        largest = max(largest,bound)
        previous_side = side
    dropped = F(record["discarded_unscaled_mass"])
    assert 0<=dropped<=height*F(prior_count,side**2)
    if args.replay:
        assert dropped==discarded_mass(np.array(h),side,remaining)
    if prior_count==0:
        assert dropped==0
    retained = scale*(mass-dropped)
    assert largest==F(record["peak_finite_risk"])<1
    assert retained==F(record["retained_mass"])>F(record["coefficient"])
    if args.controls:
        import numpy as np
        from controls import check
        check(record,np.array(h),np.array(phi),args.threads)
    if args.bounds_only:
        print("Angular enclosures taken from the cover record.")
    if prior_count:
        print("Excluded final boxes",prior_count,"unscaled mass removed",dropped)
    print("Retained mass",retained,"finite risk upper",largest,"coefficient",record["coefficient"])


if __name__ == "__main__":
    main()
