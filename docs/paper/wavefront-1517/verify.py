"""Verify the rational 40 by 40 input for the conditional 1.517 corollary."""
import argparse
from fractions import Fraction as F
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "wavefront"))
from replay import D_STAR, adjusted_source, check_sieve, load_input, terminal_loads


def enclosure_source(archive, threads):
    _, upstream = load_input(archive)
    source = adjusted_source(upstream, 999920000, threads, fine=True)
    old = "N = 20, W = 1 << 22,"
    assert source.count(old) == 1
    return source.replace(old, "N = 40, W = 1 << 21,")


def main():
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--bounds-only", action="store_true", help="use the recorded angular enclosure")
    group.add_argument("--archive", type=Path, help="recompute the entire angular enclosure with the pinned supplement")
    parser.add_argument("--threads", type=int, default=6, choices=range(1, 65), metavar="1..64")
    args = parser.parse_args()
    record = json.loads((HERE / "certificate.json").read_text(encoding="ascii"))
    field = record["density"]
    assert len(field) == 40 and all(len(row) == 40 for row in field)
    assert record["denominator"] == 10000
    assert all(type(h) is int and 0 <= h <= 1000000 for row in field for h in row)
    raw = " ".join(str(h) for row in field for h in row)
    assert sha256(raw.encode("ascii")).hexdigest() == record["input_sha256"] == "4aaa6681fb716638dc7e286de333e63580b6148a39e573fd06c50e71d83f6601"
    check_sieve()
    loads = terminal_loads(field)
    mass = F(sum(map(sum, field)), 40**2 * 10000)
    height = F(max(map(max, field)), 10000)
    assert mass == F(record["mass"]) == F(12136071, 8000000) > F(1517, 1000)
    assert height == F(record["max_density"])
    assert list(loads.values()) == list(map(F, record["loads_1_to_6"]))
    assert max(max(loads.values()), height/7) < F(1995, 1000) and height/13 < F(4, 5)
    expected = tuple(record[key] for key in ("cover_bound","root_boxes","leaves","depth"))
    assert expected == (999919986, 1347083, 1010121, 12)
    if args.archive is not None:
        source = enclosure_source(args.archive, args.threads)
        with TemporaryDirectory() as tmp:
            c = Path(tmp)/"enclose.c"
            exe = Path(tmp)/"enclose"
            c.write_text(source, encoding="ascii")
            subprocess.run(["cc", "-std=c11", "-O3", "-march=native", "-fopenmp",
                            "-fsanitize=undefined", "-fno-sanitize-recover=all", str(c), "-o", str(exe)], check=True)
            def execute(data):
                return tuple(map(int, subprocess.check_output([str(exe)], input=data, text=True).split()))
            corner = 40 * 2**21
            lo, hi = execute(" ".join(["13000"]*1600 + [str(corner)]*2))
            assert 10**9 < lo <= hi
            assert execute(raw) == expected
        print("Recomputed complete angular cover", expected, flush=True)
    else:
        print("Using recorded angular cover", expected)
    finite = F(expected[0],10**9)*(D_STAR/2)/F(30396357,10**8) + 64*(D_STAR/2)*height**2/10**9
    assert finite == F(record["finite_risk_upper"]) < F(99995,100000)
    print("Mass", mass, "maximum designated capacity", max(max(loads.values()), height/7),
          "finite risk upper bound", finite, flush=True)


if __name__ == "__main__":
    main()
