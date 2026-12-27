"""Compare the Lean sources and pinned inputs with the recorded audit.

Run with Python 3.10 or later. This is an integrity check, not a Lean build
or a proof that the external angular inequalities hold.
"""
import argparse
from hashlib import sha256
import json
import re

from check import ALLOWED
from check_data import HERE, PIN
from check_mirror import TREES


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def digest(path):
    return sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compare", action="store_true",
                        help="also compare the results of a full check.py run")
    args = parser.parse_args()
    audit = json.loads((HERE / "AUDIT.json").read_text("utf-8"))
    manifest = json.loads((HERE / "lake-manifest.json").read_text("utf-8"))
    rev = next(p["rev"] for p in manifest["packages"] if p["name"] == "mathlib")
    require(audit["mathlib"] == rev, "Mathlib revision differs")
    version = (HERE / "lean-toolchain").read_text("utf-8").strip().split(":v")[-1]
    require(f"version {version}," in audit["compiler"], "Lean version differs")
    records = audit["modules"]
    files = {p.stem: p for p in (HERE / "NTL157").glob("*.lean")}
    files["NTL157"] = HERE / "NTL157.lean"
    require(files.keys() == records.keys(), "Lean module list differs")
    imports = re.findall(r"^import NTL157\.(\w+)$", files["NTL157"].read_text("utf-8"), re.M)
    require(sorted(imports) == sorted(files.keys() - {"NTL157"}), "Root imports differ")
    seen = {}
    total = 0
    for name, path in sorted(files.items()):
        record = records[name]
        require(digest(path) == record["sha256"], f"Source hash differs in {name}")
        reports = record["axioms"]
        labels = re.findall(r"^#print axioms (\S+)", path.read_text("utf-8"), re.M)
        require(labels and len(labels) == len(reports), f"Report count differs in {name}")
        matches = set()
        for label in labels:
            names = [th for th in reports if th == label or th.endswith("." + label)]
            require(len(names) == 1, f"Missing or ambiguous report for {name}.{label}")
            matches.add(names[0])
        require(matches == reports.keys(), f"Unexpected report in {name}")
        for th, used in reports.items():
            uses = set(used)
            require(uses <= ALLOWED, f"Unexpected axiom in {th}")
            require(seen.setdefault(th, uses) == uses, f"Inconsistent reports for {th}")
        total += len(reports)
    require("NTL157.Node.target_of_cells" in seen, "Missing final implication")
    require(digest(HERE / "paper/candidate.npz") == PIN, "Candidate hash differs")
    require(digest(HERE / "pivot_trees.zip") == TREES, "Tree hash differs")
    if args.compare:
        path = HERE / "build/AUDIT.json"
        require(path.is_file(), "Run check.py without module names first")
        fresh = json.loads(path.read_text("utf-8"))
        require(fresh["mathlib"] == rev and f"version {version}," in fresh["compiler"],
                "Rebuilt toolchain or Mathlib revision differs")
        require(fresh["modules"] == records, "Rebuilt source hashes or axiom reports differ")
        print("PASS comparison with build/AUDIT.json")
    print(f"PASS {len(files)} Lean modules, {total} recorded reports, {len(seen)} declarations")
    print("Pinned inputs match. This check does not run Lean or replay angular bounds.")


if __name__ == "__main__":
    main()
