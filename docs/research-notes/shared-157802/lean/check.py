"""Offline kernel checks. Standard library Python 3.10+ and Lean v4.32.2.

Set MATHLIB_PACKAGES to a Lake packages directory with built dependencies.
No argument builds everything in dependency order and writes build/AUDIT.json.
Pass short module names to rebuild just those files against build/ instead.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
DEFAULT = HERE / ".lake/packages"
PACKAGES = Path(os.environ.get("MATHLIB_PACKAGES", DEFAULT)).resolve()
BASE = HERE / "build"
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}


def axiom_reports(log):
    """Lean prints a separate message for theorems that use no axioms."""
    pattern = r"^'([^'\n]+)' (?:depends on axioms:\s*\[([^\]]*)\]|does not depend on any axioms)$"
    return [(name, uses.split(", ") if uses else [])
            for name, uses in re.findall(pattern, log, re.M)]


def compiler():
    explicit = os.environ.get("LEAN_BIN")
    if explicit:
        return Path(explicit).resolve()
    return Path(subprocess.check_output(["elan", "which", "lean"], cwd=HERE,
                                       text=True, encoding="utf-8").strip())


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("names", nargs="*")
    parser.add_argument("--jobs", type=int, default=2)
    opt = parser.parse_args()
    assert sys.flags.optimize == 0
    lean = compiler()
    version = subprocess.check_output([str(lean), "--version"], text=True, cwd=HERE).strip()
    if "version 4.32.2," not in version:
        raise SystemExit("Use the toolchain in lean-toolchain.")
    deps = json.loads((HERE / "lake-manifest.json").read_text("utf8"))["packages"]
    rev = next(p["rev"] for p in deps if p["name"] == "mathlib")
    mathlib = PACKAGES / "mathlib"
    libs = [PACKAGES / p["name"] / ".lake/build/lib/lean" for p in deps]
    if not (mathlib / ".lake/build/lib/lean/Mathlib").is_dir():
        raise SystemExit("Supply a built MATHLIB_PACKAGES directory, or use Lake as in README.md.")
    if (mathlib / ".git").exists():
        actual = subprocess.check_output(["git", "-C", str(mathlib), "rev-parse", "HEAD"],
                                         text=True).strip()
        if rev != actual:
            raise SystemExit(f"Expected Mathlib {rev}, found {actual}.")
    else:
        raise SystemExit("This audit requires the pinned Mathlib Git checkout.")
    print(version, "\nMathlib", rev, flush=True)
    BASE.mkdir(exist_ok=True)
    files = {p.stem: p for p in sorted((HERE/"NTL157").glob("*.lean"))}
    files["NTL157"] = HERE / "NTL157.lean"
    inputs = {k: p.read_text("utf-8") for k, p in files.items() if p.exists()}
    full = not opt.names
    modules = set(files if full else opt.names)
    if not modules <= inputs.keys():
        raise SystemExit(f"Unknown modules: {modules - inputs.keys()}")
    dependencies = {m: set(re.findall(r"^import NTL157\.(\w+)", inputs[m], re.M))
                    for m in modules}
    if full and dependencies["NTL157"] != (modules - {"NTL157"}):
        raise SystemExit("The root must include every checked module.")
    tmp = tempfile.TemporaryDirectory(prefix="audit-", dir=BASE) if full else None
    destination = Path(tmp.name) if tmp else BASE
    (destination/"NTL157").mkdir(exist_ok=True)
    env = dict(os.environ, LEAN_PATH=os.pathsep.join(str(p) for p in [destination, *libs] if p.is_dir()))

    def build(name):
        source = files[name]
        rel = source.relative_to(HERE)
        out = destination / rel.with_suffix(".olean")
        p = subprocess.run([str(lean), "-j2", "-o", str(out), str(rel)],
                           cwd=HERE, env=env, capture_output=True, text=True, encoding="utf-8")
        log = p.stdout + p.stderr
        (destination / (name + ".log")).write_text(log, "utf-8")
        if p.returncode or "warning:" in log or "error:" in log:
            print(log, end="", flush=True)
            raise RuntimeError(f"Lean failed or warned in {name}")
        found = axiom_reports(log)
        for theorem, uses in found:
            if set(uses) - ALLOWED:
                raise RuntimeError(f"Unexpected axioms in {theorem}: {uses}")
        if inputs[name].count("#print axioms") != len(found) or not found:
            raise RuntimeError(f"Axiom report missing for {name}")
        if source.read_text("utf-8") != inputs[name]:
            raise RuntimeError(f"Source changed during build: {name}")
        if not full:
            print(log, end="", flush=True)
        print(f"PASS {name}  ({len(found)} reports)", flush=True)
        return name, dict(sha256=sha256(source.read_bytes()).hexdigest(),
                          axioms={th: uses for th, uses in found})

    report = {}
    with ThreadPoolExecutor(max_workers=(max(1, opt.jobs) if full else 1)) as executor:
        while modules:
            ready = sorted(m for m in modules if dependencies[m].isdisjoint(modules))
            if not ready:
                raise RuntimeError("Cyclic dependencies")
            report.update(executor.map(build, ready))
            modules.difference_update(ready)
    if full:
        for name, row in report.items():
            if sha256(files[name].read_bytes()).hexdigest() != row["sha256"]:
                raise RuntimeError(f"Source changed during audit: {name}")
        for f in destination.rglob("*"):
            if f.is_file():
                target = BASE / f.relative_to(destination)
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(f, target)
        tmp.cleanup()
        audit = dict(compiler=version, mathlib=rev, modules=report)
        (BASE/"AUDIT.json").write_text(json.dumps(audit, indent=2, sort_keys=True)+"\n",
                                       encoding="utf-8")
        print(f"Clean build: {len(report)} modules, " +
              f"{sum(len(r['axioms']) for r in report.values())} axiom reports.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without Python optimization flags.")
    run()
