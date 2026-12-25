"""Recheck a single reported extremal leaf per shard (not a full replay)."""
from pathlib import Path
import ast,sys
base=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(base/'fullcheck'))
from schedule import universe,vertices,parts,decode,attempt,F
rootlist=list(universe())
assert len(rootlist)==23949
peak=F(0);winner=None
for j in range(120):
 log=(base/'run157802'/f'job_0_23949_{j}_of_120_audit.log').read_text().splitlines()
 assert log[-1].startswith('AUDITED RANGE') and log[-2].startswith('MAXIMUM ')
 _,exact,_,info=log[-2].split(' ',3)
 i,root,path,code=ast.literal_eval(info)
 assert rootlist[i]==root and i%120==j and all(d in '0123'for d in path)
 z=vertices(root)
 for d in path:z=parts(z)[int(d)]
 value=attempt(root,z,decode(code),1)
 assert value==F(exact) and value<1,(j,value,exact)
 if value>peak:peak=value;winner=info
print('120 reported leaves recomputed. Peak:',peak,float(peak),winner)
print('1 - peak:',1-peak,float(1-peak))
