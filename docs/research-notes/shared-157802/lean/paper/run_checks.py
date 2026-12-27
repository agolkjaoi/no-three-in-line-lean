"""Reproduce all local finite tests, without external packages or network access."""

from pathlib import Path
import subprocess
import sys

TESTS = (
    "check_reduction", "check_circle", "check_counts", "test_fixed_prime",
    "test_filter_edges", "test_phase_edges", "check_large", "check_sweep",
    "test_sweep_edges", "check_quadratic", "test_design",
    "test_mesh", "test_kernel", "test_finite_filter", "test_short",
    "test_residue", "test_direction", "test_dual", "test_shift",
    "check_ntl_lean", "test_three", "test_ticks", "test_difference",
    "test_excess", "test_score",
)


def main():
    root = Path(__file__).resolve().parent
    if not __debug__:
        raise SystemExit("Assertions are required. Remove Python optimization flags.")
    for name in TESTS:
        script = f"{name}.py"
        print(f"\n[{script}]", flush=True)
        args = ["candidate.npz"] if name == "check_ntl_lean" else []
        subprocess.run([sys.executable, "-E", "-B", "-S", str(root / script), *args],
                       cwd=root, check=True)
    print(f"\nAll {len(TESTS)} finite test suites passed. No full angular replay or Lean build.")


if __name__ == "__main__":
    main()
