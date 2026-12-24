"""Reconstruct the exact integer inputs and both solvers. Run --help for replay options."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import re
import shutil
import subprocess as sp
import sys
from urllib.request import urlopen

if not __debug__:
    raise SystemExit("Enable Python assertions.")
ROOT = Path(__file__).resolve().parent
EVIDENCE = ROOT / "evidence"
PIN = "cd104994c78e1ee00438546f65556e89fe9f1cdb"
URL = ("https://raw.githubusercontent.com/Alswek123/no-three-in-line-ordered-sweeps/"
       + PIN + "/followup/sweeps/ordinary160/")
HASH = {
    "sector.cpp": "437786a10615beea7ade2ccbb5c875cea53be78b0d3c6a2f7e5c52e6d1451f85",
    "v160.dat": "601f729959721039814cd3906e85802f4ec5e40140bda44a66307cfc56495448",
    "fast.cpp": "2d1f4a2334acc199785919192fe1536830365770b30b6c37da3206a0bf1257a6",
    "obstruction.cpp": "8ceb6f142dcd1e72fcda7bf506d4865e601cb80da7fe577ae93cd843de295d15",
    "early.dat": "15cb8e7dc222be83afd302cd8c03d75aa750ed10f886df31db92780ef0e9c85c",
    "board.dat": "0c777812a3c4ba18ae801f5b2fab51c2245b59a06aecda9bd8115ca1d6f4d109",
    "fineboard.dat": "d6d5a1fde3708fd814aa41b5c71f8f9ef14cc3b4005d92a1e98b75157f9ba1f9",
}


def checked(name, data):
    data = data.replace(b"\r\n", b"\n")
    if sha256(data).hexdigest() != HASH[name]:
        raise ValueError("Unexpected SHA-256 for " + name)
    return data


def get_input(name, source, cache):
    path = cache / name
    if source:
        data = (source / name).read_bytes()
    elif path.exists():
        data = path.read_bytes()
    else:
        with urlopen(URL + name, timeout=60) as resp:
            data = resp.read()
    data = checked(name, data)
    path.write_bytes(data)
    return data


def assemble(template, base, target):
    # @sector ranges refer to one-based lines, including both endpoints.
    parts = []
    for row in template.read_bytes().replace(b"\r\n", b"\n").splitlines(keepends=True):
        if row.startswith(b"// @sector "):
            lo, hi = map(int, row.split()[2:])
            assert 1 <= lo <= hi <= len(base)
            parts.extend(base[lo-1:hi])
        elif row == b"// @empty-comment\n":
            parts.append(b"        // \n")  # Preserve the bytes of the recorded run.
        else:
            parts.append(row)
    target.write_bytes(checked(target.name, b"".join(parts)))


def python(folder, name, *args):
    sp.run([sys.executable, "-B", "-S", name, *args], check=True, cwd=folder)


def build(folder, name):
    flags = ["-O3", "-march=native", "-std=c++20"] if name in ("fast", "obstruction") else ["-O3", "-std=c++17"]
    sp.run(["g++", *flags, "-fopenmp", "-fsanitize=signed-integer-overflow",
            "-fno-sanitize-recover=all", name + ".cpp", "-o", name], cwd=folder, check=True)


def run_early(folder):
    for name, log, target in [("first", "first", "577400"),
                              ("second_weighted", "second", "637900"), ("third", "third", None)]:
        build(folder, name)
        with (folder / "early.dat").open("rb") as inp:
            cmd = ["./" + name] + ([target] if target else [])
            run = sp.run(cmd, cwd=folder, stdin=inp, capture_output=True, check=True)
        actual = run.stderr if target else run.stdout
        (folder / (log + ".new")).write_bytes(actual)
        # OpenMP can pick a different representative of a tie.
        def norm(data):
            return re.sub(rb" at \d+ \d+ ", b" ", data.replace(b"\r\n", b"\n"))
        assert norm(actual) == norm((EVIDENCE / (log + ".log")).read_bytes())
        print("PASS", name, flush=True)


def run_witnesses(folder):
    build(folder, "obstruction")
    for i in range(8):
        out = sp.check_output(["./obstruction", str(i), str(2**(21 if i == 7 else 17))], cwd=folder)
        (folder / f"obs{i}.new").write_bytes(out)
        assert out.split() == (folder / f"obs{i}.log").read_bytes().split()
        print("PASS comparison", i + 1, flush=True)


def run_late(folder, cell):
    records = {}
    for row in (EVIDENCE / "verified.log").read_text().splitlines():
        fields = row.split()
        records[tuple(map(int, fields[:2]))] = fields[:10]
    if cell and tuple(cell) not in records:
        raise SystemExit("Cell outside the 10,954 eligible cells (use x >= y).")
    build(folder, "fast")
    if cell:
        row = sp.check_output(["./fast"], cwd=folder, text=True, input="%d %d\n" % tuple(cell))
        assert len(row.splitlines()) == 1 and row.split()[:10] == records[tuple(cell)]
        print("PASS cell", row.strip())
    else:
        print("Starting full cover. Progress is written to work/check/recomputed.log", flush=True)
        with (folder / "all.in").open("rb") as inp, (folder / "recomputed.log").open("wb") as out:
            sp.run(["./fast"], cwd=folder, stdin=inp, stdout=out, check=True)
        python(folder, "audit.py", "--log", "recomputed.log")
        for row in (folder / "recomputed.log").read_text().splitlines():
            assert row.split()[:10] == records[tuple(map(int, row.split()[:2]))]
        print("PASS all integer records match")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source", type=Path, help="Local ordinary160 directory with sector.cpp and v160.dat")
    ap.add_argument("--early", action="store_true", help="Recompute the three early layers")
    ap.add_argument("--comparison", action="store_true", help="Recompute eight coordinate-sum witnesses")
    g = ap.add_mutually_exclusive_group()
    g.add_argument("--late", action="store_true", help="Recompute all later cells (several hours)")
    g.add_argument("--cell", type=int, nargs=2, metavar=("X", "Y"), help="Recompute just one later cell")
    g.add_argument("--all", action="store_true", help="Run all three recomputations")
    args = ap.parse_args()
    os.environ.setdefault("OMP_NUM_THREADS", "10")
    work = ROOT / "work"
    trans, check = work / "transfer", work / "check"
    for folder in (trans, check):
        folder.mkdir(parents=True, exist_ok=True)
        for path in (ROOT / folder.name).iterdir():
            if path.is_file():
                shutil.copyfile(path, folder / path.name)
    for name in ["all.in", "verified.log", *(f"obs{i}.log" for i in range(8))]:
        shutil.copyfile(EVIDENCE / name, check / name)
    (trans / "v.dat").write_bytes(get_input("v160.dat", args.source, work))
    lines = get_input("sector.cpp", args.source, work).splitlines(keepends=True)
    for name in ("fast.cpp", "obstruction.cpp"):
        assemble(check / (name + ".in"), lines, check / name)
    python(trans, "setup_data.py")
    python(trans, "verify.py")
    python(check, "prep.py")
    for file in (trans / "early.dat", check / "board.dat", check / "fineboard.dat"):
        checked(file.name, file.read_bytes())
    print("PASS pinned files, reconstructed solvers and inputs", flush=True)
    for name, q in [("first", "577400"), ("second", "637900"), ("third", "")]:
        rows = (EVIDENCE / (name + ".log")).read_text().splitlines()
        assert rows[-1].split() == ["PASS", *q.split()] and rows[-2].endswith("unresolved=0")
    python(check, "audit.py")
    python(check, "summarize.py")
    if args.early or args.all:
        run_early(trans)
    if args.comparison or args.all:
        run_witnesses(check)
    if args.late or args.cell or args.all:
        run_late(check, args.cell)


if __name__ == "__main__":
    main()
