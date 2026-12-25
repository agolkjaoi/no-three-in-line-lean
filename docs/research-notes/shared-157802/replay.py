"""Check the public archive and its source mirror. No network or installation."""
import argparse
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parent
ARCHIVE = ROOT / "ntl_157802_full_replay_20261225.zip"
SHA = "607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe"


def unpack(folder):
    if sha256(ARCHIVE.read_bytes()).hexdigest() != SHA:
        raise ValueError("Unexpected ZIP digest")
    with zipfile.ZipFile(ARCHIVE) as z:
        names = z.namelist()
        manifest = z.read("SHA256SUMS").decode("utf8").splitlines()
        hashes = dict(reversed(record.split("  ", 1)) for record in manifest)
        if (len(names) != len(set(names)) or len(hashes) != len(manifest)
                or set(names) != set(hashes) | {"SHA256SUMS"}):
            raise ValueError("Unexpected archive contents")
        for name in names:
            dest = (folder / name).resolve()
            if folder not in dest.parents:
                raise ValueError(name)
            data = z.read(name)
            if name != "SHA256SUMS" and sha256(data).hexdigest() != hashes[name]:
                raise ValueError(name)
            if (name.startswith(("theory/", "fullcheck/", "review/", "original/witness/"))
                    or name in ("replay.sh", "SHA256SUMS")):
                if (ROOT / "source" / name).read_bytes() != data:
                    raise ValueError("Archive and source differ for " + name)
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(data)
    print("Verified ZIP, internal hashes and public source copies.", flush=True)


def run(folder, mode):
    unpack(folder)
    if mode == "records":
        subprocess.run([sys.executable, "-B", "-S", "review/validate_forest.py"],
                       cwd=folder, check=True)
        print("Structure and saved reports checked. No angular bounds recomputed.")
    else:
        subprocess.run(["sh", "replay.sh", mode], cwd=folder, check=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mode", nargs="?", choices=("records", "quick", "full"),
                        default="records")
    mode = parser.parse_args().mode
    work = ROOT / "work"
    work.mkdir(exist_ok=True)
    if mode == "full":
        out = Path(tempfile.mkdtemp(dir=work)).resolve()
        print("Keeping full replay files in", out, flush=True)
        run(out, mode)
    else:
        with tempfile.TemporaryDirectory(dir=work) as temp:
            run(Path(temp).resolve(), mode)
