"""Run every shard of a range. Default is a bounded pilot. Do not change --shards to resume."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os, argparse, sys, subprocess
p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--workers',type=int,default=2)
p.add_argument('--threads',type=int,default=2)
p.add_argument('--shards',type=int,default=8)
p.add_argument('--start',type=int,default=0)
p.add_argument('--stop',type=int,default=23949)
p.add_argument('--limit',type=int,default=100,help="per shard, 0 for unlimited")
p.add_argument('--out',type=Path,default=Path('progress35'))
p.add_argument('--audit',action='store_true')
a=p.parse_args()
if not(0<=a.start<a.stop<=23949 and 1<=a.workers<=a.shards<=a.stop-a.start and 1<=a.threads<=128 and a.limit>=0):p.error("check bounds")
os.environ["OPENBLAS_NUM_THREADS"]="1"
os.environ["OMP_DYNAMIC"]="FALSE"
a.out.mkdir(exist_ok=True,parents=True)
def worker(i):
 cmd=[sys.executable,'-B',str(Path(__file__).resolve().with_name('scan.py'))]
 for k in ['threads','shards','start','stop','limit','out']:cmd+=['--'+k,str(getattr(a,k))]
 cmd+=['--shard',str(i)]
 if a.audit:cmd+=['--audit']
 log=a.out/('job_%d_%d_%d_of_%d%s.log'%(a.start,a.stop,i,a.shards,'_audit'if a.audit else ''))
 with log.open('a')as f:
  x=subprocess.Popen(cmd,stdout=subprocess.PIPE,text=True)
  last=''
  for line in x.stdout:
   f.write(line);f.flush()
   last=line.rstrip()
  code=x.wait()
 print('shard',i,'return',code,last,flush=True)
 if code!=0:return 'error'
 if last.startswith('AUDITED RANGE '):return 'audited'
 if last.startswith('RANGE STORED '):return 'stored'
 return 'paused'
with ThreadPoolExecutor(max_workers=a.workers)as executor:
 status=list(executor.map(worker,range(a.shards)))
print({s:status.count(s)for s in sorted(set(status))},'range',a.start,a.stop)
if a.audit and all(s=='audited'for s in status):
 print('AUDITED ALL SHARDS FOR RANGE',a.start,a.stop)
elif a.audit or 'error'in status:sys.exit(2)
