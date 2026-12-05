"""Replay the wavefront enclosure and check its transfer to the four-type theorem.

Run under Linux with Python 3 and an OpenMP C compiler, from any directory.
The full replay uses the rStation paper 133 version 3 supplement supplied via --archive.
"""

import argparse
from fractions import Fraction as F
from hashlib import sha256
import json
from math import gcd
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
TABLE_HASH = "314837ec5b6fd698cee4b0e471c96fc72007af47255a4ae511cbf6b5b9328721"
ARCHIVE_HASH = "358faf24dfd6bbe41fd9075e19dce913a2399f8e90bf95696c272eaf0f0c89d0"
DENSITY_SCALE = 10_000
SIZE = 20
D_STAR = F(30397, 50000)


def upper_decimal(x):
    units = -(-x.numerator * 10**12 // x.denominator)
    return f"{units // 10**12}.{units % 10**12:012}"


def load_input(archive):
    if sha256(archive.read_bytes()).hexdigest() != ARCHIVE_HASH:
        raise ValueError("Unrecognized archive")
    with ZipFile(archive) as bundle:
        base = json.loads(bundle.read("rho_pillar1.json"))
        source = bundle.read("pillar1_enclose.c").decode("ascii")
    field = [[v * 10052 // 10000 for v in row] for row in base]
    return field, source


def boosted_late_cells(field):
    # sqrt(i/20) + sqrt(j/20) >= 11/10 iff the inequality below holds.
    def is_late(i, j):
        gap = 121 - 5*(i+j)
        return gap <= 0 or 100*i*j >= gap*gap

    return [[v*9987*(201 if is_late(i,j) else 200)//2000000
             for j,v in enumerate(row)] for i,row in enumerate(field)]


def terminal_loads(field, cutoff=6):
    # For slope r/q, let z=r*x in cell units. Then r*x and q*y
    # differ by an integer at every extremal intercept through a vertex.
    # Sweeping the reflected field handles the opposite sign.
    size = len(field)
    assert size > 0 and all(len(row) == size for row in field)
    assert all(field[i][j] == field[j][i] for i in range(size) for j in range(size))
    result = {h: F(0) for h in range(1, cutoff + 1)}
    result[1] = F(max(map(sum, field)), size * DENSITY_SCALE)
    for q in range(1, cutoff + 1):
        for r in range(1, q + 1):
            if gcd(q, r) != 1:
                continue
            for rows in (field, [row[::-1] for row in field]):
                for c in range(-size * r, size * q + 1):
                    left, stop = max(0, -c), min(size*r, size*q-c)
                    mass = 0
                    while left < stop:
                        i, j = left // r, (left+c) // q
                        right = min((i+1)*r, (j+1)*q-c, stop)
                        mass += (right-left) * rows[i][j]
                        left = right
                    load = F(mass, size*q*r*DENSITY_SCALE)
                    result[q] = max(result[q], load)
    return result


def adjusted_source(source, ceiling, threads, fine=False, tiles=()):
    # Set the target, refinement limits and parallelism on the archival code.
    changes = {
        "depth > 7 ? 7 : depth": "depth > 9 ? 9 : depth",
        "upper <= 998000000": f"upper <= {ceiling}",
        "depth == 14 || result->boxes >= 100000":
            "depth == 18 || result->boxes >= 3000000",
        "num_threads(2)": f"num_threads({threads})",
    }
    if fine:
        # At more than 4096 slope bins some unclipped products in crossings()
        # exceed 64 bits. The shifted crossing coordinates still fit in Int.
        for factor in ("d*high", "d*low", "D*high", "D*low"):
            assert factor in source
            source = source.replace(factor, "(Wide)" + factor)
        changes["Int product = h*steps;"] = "Wide product = (Wide)h*steps;"
        initial = "Int upper = kernel(b, steps, 1);"
        changes[initial] = initial + f"""
    if (upper > {ceiling} && depth >= 12) {{
        upper = min(upper, kernel(b, depth >= 14 ? 16384 : 8192, 1));
    }}"""
    if tiles:
        location = "Int i = cell/TILES, j = cell%TILES;"
        condition = " && ".join(f"cell != {16*i+j}" for i,j in tiles)
        changes[location] = f"if ({condition}) continue;\n        " + location
    for old, new in changes.items():
        if source.count(old) != 1:
            raise ValueError(f"Unexpected source for {old}")
        source = source.replace(old, new)
    return source


def check_sieve():
    primes = []
    for p in range(3, 5000, 2):
        if all(p % q for q in primes if q*q <= p):
            primes.append(p)
    denominator = 10**18
    upper = 3*denominator//4
    for p in primes:
        # Round upwards after each multiplication by (1 - 1/p^2).
        upper = (upper*(p*p-1) + p*p-1)//(p*p)
    assert len(primes) == 668 and F(upper, denominator) <= D_STAR


def main():
    if not __debug__:
        raise RuntimeError("Run with Python assertions enabled")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--threads", type=int, default=6)
    parser.add_argument("--bounds-only", action="store_true",
                        help="Check finite arithmetic with the recorded angular bound")
    parser.add_argument("--archive", type=Path,
                        help="Local copy of the unmodified rStation paper 133 v3 supplement")
    parser.add_argument("--tile", action="append", default=[],
                        help="Check only a specified upper-triangle coarse tile, i,j")
    parser.add_argument("--coarse", action="store_true",
                        help="Stop at 4096 bins to reproduce the first pass of the audit")
    args = parser.parse_args()
    if not args.bounds_only and args.archive is None:
        parser.error("Supply --archive for the angular replay or use --bounds-only")
    if not 1 <= args.threads <= 64:
        parser.error("--threads must be between 1 and 64")
    tiles = [tuple(map(int, tile.split(","))) for tile in args.tile]
    if any(len(t) != 2 or not 0 <= t[1] <= t[0] < 16 for t in tiles):
        parser.error("Expected tile i,j with 0 <= j <= i < 16")
    check_sieve()
    field = json.loads((HERE / "density.json").read_text(encoding="ascii"))
    assert len(field) == SIZE and all(len(row) == SIZE for row in field)
    assert all(type(v) is int and 0 <= v <= 7*DENSITY_SCALE for row in field for v in row)
    numerators = " ".join(str(v) for row in field for v in row)
    assert sha256(numerators.encode("ascii")).hexdigest() == TABLE_HASH
    if args.archive is not None:
        base, source = load_input(args.archive)
        assert boosted_late_cells(base) == field
    ceiling = 999970000
    loads = terminal_loads(field)
    tail = F(max(map(max, field)), 7*DENSITY_SCALE)
    mass = F(sum(map(sum, field)), SIZE**2*DENSITY_SCALE)
    assert mass == F(3030029,2000000) and mass > F(151501,100000)
    print(f"Mass = {mass} ({float(mass):.12f})", flush=True)
    print("Loads at heights 1..6 =", [str(x) for x in loads.values()], flush=True)
    print("Tail from height 7 <=", tail, flush=True)
    assert max(loads.values()) < F(1995, 1000) and tail < F(9,10)
    # Compare exact rational chart multipliers directly: the C upper sum
    # uses 30396357/1e8 (not the irrational 3/pi^2).
    risk = F(ceiling, 10**9)*(D_STAR/2)/F(30396357, 10**8)
    assert risk < 1
    print(f"If enclosure passes, causal risk <= {upper_decimal(risk)}", flush=True)
    # On an M x M mesh with M=10**36 the deadline discretization adds
    # at most 64*(D_STAR/2)*B**2*M**(-1/4). See README.md.
    assert max(map(max,field)) <= 7*DENSITY_SCALE
    mesh_error = 64*(D_STAR/2)*7**2/F(10**9)
    assert risk + mesh_error == F(47493932914570122721,47494307812500000000)
    assert risk + mesh_error < F(999995,10**6)
    print(f"Conditional finite-schedule risk <= {upper_decimal(risk+mesh_error)}", flush=True)
    if args.bounds_only:
        return
    with TemporaryDirectory() as tmp:
        src = Path(tmp)/"enclose.c"
        exe = Path(tmp)/"enclose"
        src.write_text(adjusted_source(source, ceiling, args.threads,
                                       fine=not args.coarse, tiles=tiles))
        subprocess.run(["cc", "-std=c11", "-march=native", "-O3", "-fopenmp",
                        "-fsanitize=undefined", "-fno-sanitize-recover=all",
                        str(src), "-o", str(exe)], check=True)
        # At (1,1) for uniform density 1.3 the two positive-slope charts
        # contribute a unit major-coordinate chord. Its true risk exceeds 1.
        corner = SIZE * 2**22
        control = " ".join(["13000"]*(SIZE*SIZE) + [str(corner)]*2)
        check = subprocess.run([str(exe)], input=control, text=True, check=True,
                               stdout=subprocess.PIPE)
        lower, upper = map(int, check.stdout.split())
        assert 10**9 < lower <= upper
        result = subprocess.run([str(exe)], input=numerators, text=True, check=True,
                                stdout=subprocess.PIPE)
        bound, boxes, leaves, depth = map(int, result.stdout.split())
        assert 0 < bound <= ceiling and boxes >= leaves > 0
        label = f"PARTIAL angular replay on {tiles}" if tiles else "Angular replay"
        print(f"{label}: upper={bound}/10^9 boxes={boxes} leaves={leaves} depth={depth}", flush=True)
        if tiles:
            return
        actual = F(bound, 10**9)*(D_STAR/2)/F(30396357, 10**8) + mesh_error
        print(f"Verified finite-schedule risk <= {upper_decimal(actual)}", flush=True)


if __name__ == "__main__":
    main()
