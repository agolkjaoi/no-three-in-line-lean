"""Rebuild the three-order certificates. See README.md for the shared input."""
import argparse
from hashlib import sha256
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
BASIS = HERE.parent / "layered-15716" / "base" / "r2040000_500.dat"
HASH = "7edb3a11cde1d85101a68d6e3a7ca760240aa340c083fbd788352c98f86c73a0"


def same(actual, expected, label):
    if actual != expected:
        raise ValueError(f"Mismatch in {label}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--angles", action="store_true", help="early and overlap bounds")
    parser.add_argument("--late", action="store_true", help="bands and terminal cover")
    parser.add_argument("--integral", action="store_true", help="cubic integration")
    parser.add_argument("--all", action="store_true", help="rebuild all three groups")
    args = parser.parse_args()
    if not __debug__:
        raise ValueError("Re-enable assertions")
    if not BASIS.is_file():
        raise FileNotFoundError("Run python3 -B -S ../layered-15716/prepare.py first")
    v = BASIS.read_bytes().replace(b"\r\n", b"\n")
    same(sha256(v).hexdigest(), HASH, "patched ordinary160 basis")
    print("Patched basis", HASH, flush=True)
    env = dict(os.environ)
    env.setdefault("OMP_NUM_THREADS", "6")
    py = [sys.executable, "-B", "-S"]

    def rebuild(name, extra=None, *, argv=(), table=None, ties=False, stderr=False):
        with tempfile.TemporaryDirectory() as td:
            work = Path(td)
            print("Rebuilding", name, flush=True)
            shutil.copyfile(HERE / "delta.dat", work / "delta.dat")
            exe = work / "test"
            subprocess.run([env.get("CXX", "g++"), "-O3", "-std=c++17", "-fopenmp",
                            "-fsanitize=signed-integer-overflow", "-fno-sanitize-recover=all",
                            HERE / (name + ".cpp"), "-o", exe], cwd=work, check=True)
            data = v.decode("ascii") + "\n"
            if extra:
                data += (HERE / extra).read_text() + "\n"
            result = subprocess.run([exe, *argv], input=data, text=True, cwd=work,
                                    capture_output=True, env=env, check=True)
            actual = (result.stderr if stderr else result.stdout).splitlines()
            log = "weighted" if name == "second_weighted" else name
            expected = (HERE / (log + ".log")).read_text().splitlines()
            if ties:
                def unpin(lines):
                    return [re.sub(r" at \d+ \d+", "", line) for line in lines]
                actual, expected = unpin(actual), unpin(expected)
            same(actual, expected, name)
            if table:
                same(sorted(result.stdout.splitlines()),
                     sorted((HERE / table).read_text().splitlines()), table)
            if name == "late":
                same((work / "tiers.dat").read_text().splitlines(),
                     (HERE / "tiers.dat").read_text().splitlines(), "tiers.dat")
            print("PASS", name, flush=True)

    if args.angles or args.all:
        rebuild("first", "delta.dat", stderr=True, ties=True, table="first.dat")
        rebuild("second", argv=["781500"], stderr=True, ties=True, table="strong.dat")
        rebuild("second_weighted", "dnew.dat", stderr=True, ties=True, table="weighted.dat")
        rebuild("third")
        rebuild("diagonal", stderr=True)
        rebuild("witness")
        rebuild("strongmix")
        rebuild("increment")
    if args.late or args.all:
        rebuild("late")
    with tempfile.TemporaryDirectory() as td:
        work = Path(td)
        (work / "v.dat").write_bytes(v)
        for name in ("first.dat", "strong.dat", "weighted.dat", "delta.dat", "dnew.dat",
                     "tiers.dat", "strongmix.log", "increment.log", "witness.log",
                     "audit.py", "check.py"):
            shutil.copyfile(HERE / name, work / name)
        shutil.copytree(HERE / "entropy", work / "entropy")
        if args.integral or args.all:
            subprocess.run(py + ["entropy/verify.py", "--full"], env=env, check=True, cwd=work)
        subprocess.run(py + ["audit.py", "v.dat", "dnew.dat", "delta.dat",
                             "strong.dat", "weighted.dat"], cwd=work, check=True)
        subprocess.run(py + ["check.py"], cwd=work, check=True)
    print("PASS", "full three-order replay" if args.all else "selected checks")


if __name__ == "__main__":
    main()
