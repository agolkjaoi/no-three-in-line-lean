"""Replay the rescaled 715-phase input with the published exact-arithmetic routines."""
from fractions import Fraction as F
from pathlib import Path
import hashlib
import json
import sys

SUPPLEMENT = Path(__file__).resolve().parents[1] / "715-phase"
sys.path.insert(0, str(SUPPLEMENT))
from verify_result import UNITS, RISK_UNIT, THRESHOLD, capacity, load


def main():
    if not __debug__:
        raise SystemExit("Run Python with assertions enabled.")
    hashes = json.loads((SUPPLEMENT / "SHA256.json").read_bytes())
    for name in ("field_units.txt", "full_rank.bin", "certificate.csv", "result.json", "verify_result.py"):
        assert hashlib.sha256((SUPPLEMENT / name).read_bytes()).hexdigest() == hashes[name]

    receipt = json.loads((SUPPLEMENT / "result.json").read_bytes())
    field, ranks, rows, _ = load(SUPPLEMENT)
    old_factor = F(receipt["factor"])
    extra = F(100003, 100000)
    factor = old_factor * extra
    assert len(rows) == 60968 and max(ranks) + 1 == 715

    # Fix the published mask before increasing durations. Each row is one orbit.
    keep = [row for row in rows if row[0] * RISK_UNIT * old_factor**2 <= THRESHOLD]
    assert len(keep) == 60967 and sum(row[2] for row in keep) == 242172
    mass = factor * UNITS * sum(row[1] for row in keep) / (4 * 256**2)
    risk = factor**2 * RISK_UNIT * max(row[0] for row in keep)
    assert mass == F(receipt["adopted_mass"]) * extra
    assert risk == F(receipt["max_kept_angular_risk"]) * extra**2
    target = F(75603, 50000)
    assert mass > target

    heavy, ordinary, tail = [factor * cap for cap in capacity(field)]
    assert heavy < F(399, 200) < 2
    assert max(ordinary, tail) < F(4, 5) < 1 - F(1, 8)
    r_star, d, gamma = (F(x, 10**7) for x in (9999996, 9999998, 9999999))
    xi = zeta = F(1, 10**8)
    assert risk < r_star < d < gamma < 1
    assert 0 < xi < d and 0 < zeta and 1 - d - 2*xi - zeta > 0
    print("715 phases, 60,968 angular rows, 242,172 retained typed cells")
    for name, value in [("mass", mass), ("risk upper", risk), ("designated capacity", heavy),
                        ("ordinary capacity", ordinary), ("tail capacity", tail), ("target", target)]:
        print(f"{name} = {value}")


if __name__ == "__main__":
    main()
