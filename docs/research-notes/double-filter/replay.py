"""Recompute the integer enclosures in a temporary directory. See README.md."""
import argparse
import os
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
LATE = HERE / "late"
BASE = HERE.parent / "layered-15716"
PY = [sys.executable, "-B", "-S"]


def require(value, message):
    if not value:
        raise ValueError(message)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true",
                        help="also regenerate the original 52-layer early and late checks")
    args = parser.parse_args()
    require(__debug__, "Do not disable assertions")
    env = os.environ.copy()
    env.setdefault("OMP_NUM_THREADS", "4")
    print("OMP_NUM_THREADS", env["OMP_NUM_THREADS"], flush=True)
    subprocess.run(PY + [HERE / "count.py"], check=True)
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        basis = BASE / "base" / "r2040000_500.dat"
        (work / "d.dat").write_bytes((BASE / "delta.dat").read_bytes())

        def replay(source, *argv):
            exe = work / source.stem
            print("Replaying", source.name, flush=True)
            subprocess.run([env.get("CXX", "g++"), "-std=c++17", "-O3", "-fopenmp",
                            "-fsanitize=signed-integer-overflow", "-fno-sanitize-recover=all",
                            source, "-o", exe], cwd=work, check=True)
            with basis.open("rb") as data:
                return subprocess.run([exe, *argv], cwd=work, env=env, stdin=data,
                                      text=True, stdout=subprocess.PIPE, check=True).stdout

        def compare(result, expected, unordered=False):
            lines = expected.read_text(encoding="ascii").splitlines()
            actual = result.splitlines()
            if unordered:
                lines.sort()
                actual.sort()
            require(lines == actual, f"Mismatch in {expected.name}")
            print("Matched", expected.name, len(lines), "lines", flush=True)

        if args.full:
            for name, argv in (("early", []), ("late", ["d.dat"])):
                result = replay(BASE / (name + ".cpp"), *argv)
                print(result, end="", flush=True)
                require(result.splitlines()[-1] == "PASS", name)
        result = replay(LATE / "mask.cpp", "d.dat")
        compare(result, LATE / "mask-expected.txt")
        for name in ("weight.dat", "mask.dat"):
            require((work / name).read_bytes() == (LATE / name).read_bytes(), name)
            print("Matched", name, flush=True)
        compare(replay(LATE / "difference.cpp"), LATE / "bounds.txt", True)
        result = replay(HERE / "initial.cpp")
        print(result, end="", flush=True)
        compare(result, HERE / "initial-expected.txt")
        compare(replay(HERE / "prefix.cpp"), HERE / "prefix.dat", True)
    subprocess.run(PY + [HERE / "audit.py"], check=True)
    print("PASS double-filter replay", "(including 52 layers)" if args.full else "(extension only)")


if __name__ == "__main__":
    main()
