"""Fresh deterministic full replay on Linux / WSL with g++, OpenMP and Python 3."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time

from verify_result import evaluate,F

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--threads',type=int,default=4)
    p.add_argument('--receipt',type=Path)
    p.add_argument('--reference',action='store_true',help='also replay the separate selected-cell comparisons')
    a=p.parse_args()
    if a.threads<1:raise ValueError('positive thread count required')
    directory=Path(__file__).resolve().parent
    result=json.loads((directory/'result.json').read_text())
    assert result==evaluate(directory,F(result['factor']),F(result['claimed']))
    started=time.monotonic()
    flags=['g++','-O3','-std=c++17','-fopenmp','-fsanitize=undefined','-fno-sanitize-recover=all']
    with tempfile.TemporaryDirectory() as tmp:
        temp=Path(tmp);exe=temp/'replay';fresh=temp/'fresh.csv'
        subprocess.run([*flags,str(directory/'certify.cpp'),'-o',str(exe)],check=True)
        env=dict(os.environ,OMP_NUM_THREADS=str(a.threads),REPLAY_FINAL='1')
        subprocess.run([str(exe),str(directory),'0',str(result['reference_phases']),
            '512','1','4','4096',str(fresh),str(directory/'certificate.csv')],env=env,check=True)
        recorded=(directory/'certificate.csv').read_bytes()
        assert fresh.read_bytes()==recorded
        report=dict(fresh_replay_all_recorded_upper_units=True,phases=result['reference_phases'],
            orbit_representatives=result['reference_representatives'],reference_cells=result['reference_cells'],
            compiler=subprocess.check_output(['g++','-dumpfullversion'],text=True).strip(),ubsan=True,
            threads=a.threads,certificate_sha256=hashlib.sha256(recorded).hexdigest(),
            field_sha256=hashlib.sha256((directory/'field_units.txt').read_bytes()).hexdigest(),
            ranks_sha256=hashlib.sha256((directory/'full_rank.bin').read_bytes()).hexdigest(),
            elapsed_seconds=time.monotonic()-started)
        if a.reference:
            subprocess.run([sys.executable,str(directory/'check_capacity_sweep.py')],check=True)
            ref=temp/'reference'
            subprocess.run([*flags,'-I',str(directory),str(directory/'reference_compare.cpp'),'-o',str(ref)],check=True)
            fields=('phase','type','x','y','split','bins')
            with (directory/'certificate.csv').open() as source:
                recorded_rows={tuple(row[k] for k in fields):int(row['upper_units']) for row in csv.DictReader(source)}
            for row in json.loads((directory/'crosscheck.json').read_text())['cases']:
                args=[str(row[k]) for k in fields]
                assert recorded_rows[tuple(args)]==row['upper_units']
                got=int(subprocess.check_output([str(ref),str(directory),*args],env=env,text=True))
                assert got==row['upper_units']
        if a.receipt:a.receipt.write_text(json.dumps(report,indent=2)+'\n')
        print(json.dumps(report,indent=2))

if __name__=='__main__':main()
