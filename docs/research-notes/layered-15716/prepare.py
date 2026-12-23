"""Fetch or import the immutable ordinary160 inputs and check the local patch.

Python 3.10+ standard library. This command does not compile or run upstream code.
"""
import argparse
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
from urllib.request import urlopen

HERE = Path(__file__).resolve().parent
PIN = "cd104994c78e1ee00438546f65556e89fe9f1cdb"
URL = ("https://raw.githubusercontent.com/Alswek123/no-three-in-line-ordered-sweeps/"
       + PIN + "/followup/sweeps/ordinary160/")
HASHES = {
    "sector.cpp": "437786a10615beea7ade2ccbb5c875cea53be78b0d3c6a2f7e5c52e6d1451f85",
    "v160.dat": "601f729959721039814cd3906e85802f4ec5e40140bda44a66307cfc56495448",
    "records.txt": "4a2423da55d9b4d40ed476c5b1923eaa29a16d5b9901dbfad313ab6080e99961",
}

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--source", type=Path, help="local ordinary160 directory (avoids network access)")
    args = ap.parse_args()
    dst = HERE / "base" / "input"

    def read(name):
        if args.source:
            data = (args.source / name).read_bytes()
        else:
            with urlopen(URL + name, timeout=60) as response:
                data = response.read()
        return data.replace(b"\r\n", b"\n")

    def get(name):
        local = dst / name
        if not args.source and local.is_file():
            data = local.read_bytes().replace(b"\r\n", b"\n")
        elif name == "records.txt":
            with ThreadPoolExecutor(max_workers=4) as pool:
                logs = pool.map(read, (f"records/sector{j:02d}.txt" for j in range(32)))
                data = b"".join(item.rstrip(b"\n") + b"\n" for item in logs)
        else:
            data = read(name)
        if sha256(data).hexdigest() != HASHES[name]:
            raise ValueError(f"Unexpected {name}. Check the source commit and local cache.")
        return data

    inputs = {name: get(name) for name in HASHES}
    dst.mkdir(exist_ok=True)
    for name, data in inputs.items():
        path = dst / name
        if path.exists():
            if path.read_bytes().replace(b"\r\n", b"\n") != data:
                raise ValueError(f"Refusing to overwrite a different {name}")
        else:
            path.write_bytes(data)
        print("SHA256", name, HASHES[name], flush=True)
    subprocess.run([sys.executable, "-B", "-S", str(HERE / "base" / "verify.py")], check=True)

if __name__ == "__main__":
    main()
