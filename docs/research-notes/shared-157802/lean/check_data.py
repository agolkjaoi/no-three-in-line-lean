"""Compare the literal width vector and scalar mass with the corrected input.

This is external input validation. Lean operates on the literals in its source.
No arbitrary array deserialization, NumPy, solver or network access is used.
"""
import argparse
from ast import literal_eval
from fractions import Fraction
from hashlib import sha256
from io import BytesIO
from pathlib import Path
import re
from struct import unpack
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent
PIN = "eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049"
DEFAULT = HERE / "candidate.npz"
if not DEFAULT.is_file():
    DEFAULT = HERE / "paper" / "candidate.npz"


def array(z, name, shape, count):
    buf = z.read(name + ".npy")
    assert buf[:8] == b"\x93NUMPY\x01\x00"
    end = 10 + int.from_bytes(buf[8:10], "little")
    assert literal_eval(buf[10:end].decode("ascii").strip()) == {
        "descr": "<i8", "fortran_order": False, "shape": shape}
    return unpack("<" + str(count) + "q", buf[end:])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("path", type=Path, nargs="?", default=DEFAULT)
    path = ap.parse_args().path
    if path.suffix.lower() == ".zip":
        with ZipFile(path) as z:
            data = z.read("extended/candidate.npz")
    else:
        data = path.read_bytes()
    assert sha256(data).hexdigest() == PIN
    with ZipFile(BytesIO(data)) as z:
        w = array(z, "W", (21,), 21)
        g = array(z, "G", (160, 160), 160*160)
    table = (HERE/"NTL157/Table.lean").read_text("utf-8")
    assembly = (HERE/"NTL157/Assembly.lean").read_text("utf-8")
    widths = re.findall(r"^def widths : List ℕ := (\[[\s\d,]+\])$", table, re.M)
    assert len(widths) == 1 and tuple(literal_eval(widths[0])) == w
    pairs = re.findall(r"^def tableMass : ℝ := (\d+) / (\d+)$", assembly, re.M)
    assert len(pairs) == 1 and min(g) >= 0
    mass = Fraction(sum(g), 160*160*10**12)
    assert mass == Fraction(*map(int, pairs[0]))
    print("Pinned candidate", PIN)
    print("21 widths and mass from 25,600 cells match Lean literals:", mass)


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions must be enabled.")
    main()
