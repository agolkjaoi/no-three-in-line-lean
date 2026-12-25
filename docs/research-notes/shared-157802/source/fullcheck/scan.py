"""Append-only depth-first cover. Independent shard files. Rerun with --audit to check saved pass decisions."""
from patch import *
import argparse,fcntl,json
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--shards',type=int,default=1)
parser.add_argument('--shard',type=int,default=0)
parser.add_argument('--start',type=int,default=0,help='first parent index, inclusive')
parser.add_argument('--stop',type=int,default=None,help='parent index, exclusive')
parser.add_argument('--limit',type=int,default=100,help='new tree nodes to visit this call. 0 means unlimited')
parser.add_argument('--threads',type=int,default=4)
parser.add_argument('--out',type=Path,default=Path('progress35'))
parser.add_argument('--audit',action='store_true')
opt=parser.parse_args()
roots=list(universe())
assert len(roots)==23949
stop=len(roots) if opt.stop is None else opt.stop
assert 0<=opt.start<stop<=len(roots) and 0<=opt.shard<opt.shards<=stop-opt.start and opt.limit>=0
assert 1<=opt.threads<=128
jobs=list(range(opt.start+opt.shard,stop,opt.shards))
tag=hashlib.sha256()
for fn in ('axis.cpp','driver.py','price.cpp','previous.py','shared.py','schedule.py','support.cpp','hinge.h','patch.py','scan.py','candidate.npz'):
 tag.update(((path if fn=="candidate.npz" else where)/fn).read_bytes())
head=json.dumps(dict(start=opt.start,stop=stop,shard=opt.shard,shards=opt.shards,sha256=tag.hexdigest()),sort_keys=True).encode()+b'\n'
file=opt.out/('cover_%d_%d_%d_of_%d.tree'%(opt.start,stop,opt.shard,opt.shards))
from schedule import choose,attempt,decode
def execute(f):
 fcntl.flock(f.fileno(),fcntl.LOCK_EX|fcntl.LOCK_NB)
 f.seek(0)
 if not f.read(1):
  assert not opt.audit
  f.write(head);f.flush()
 f.seek(0)
 if f.readline()!=head:raise RuntimeError('table, code or range changed; choose a fresh --out')
 start=time.monotonic();saved=f.read();used=written=passed=unknown=0
 def log(status,j,trail):
  print(status,'parent',j,'of',len(roots),'path',trail or '-','saved_read',used,'new',written,'checked_leaves' if opt.audit else 'saved_leaves',passed,'unresolved',unknown,'sec',round(time.monotonic()-start,3),flush=True)
 peak=F(0);at=None
 for number,j in enumerate(jobs,1):
  root=roots[j];stack=[('',vertices(root))]
  while stack:
   trail,z=stack.pop()
   if used<len(saved):
    b=saved[used:used+1];used+=1
    if opt.audit and decode(b) is not None:
     score0=attempt(root,z,decode(b),opt.threads)
     if score0>=1:raise RuntimeError((j,trail,'audit failed'))
     if score0>peak:peak=score0;at=(j,root,trail,b)
   elif opt.audit:
    log('INCOMPLETE',j,trail);return 2
   else:
    if opt.limit and written>=opt.limit:
     log('PAUSED',j,trail);return 0
    b=choose(root,z,len(trail),opt.threads)
    f.write(b);written+=1
    if written%2048==0:f.flush();log('RUNNING',j,trail)
   if b==b'S':
    assert len(trail)<14
    stack.extend(reversed([(trail+str(k),zz)for k,zz in enumerate(parts(z))]))
   elif b==b'?':
    unknown+=1
    print('OPEN',j,root,trail,flush=True)
    if unknown>=16 and not opt.audit:
     f.flush();log('NEEDS REVIEW',j,trail);return 2
   elif decode(b) is not None:passed+=1
   else:raise ValueError('invalid record')
  if not opt.audit:f.flush()
  log('ROOT_DONE_'+str(number),j,'')
 if used!=len(saved):raise ValueError('extra records')
 if opt.audit:print('MAXIMUM',str(peak),float(peak),at,flush=True)
 log('OPEN LEAVES' if unknown else ('AUDITED RANGE' if opt.audit else 'RANGE STORED'),jobs[-1],'')
 return 2 if unknown else 0
if opt.audit:
 with open(file,'rb')as f:rc=execute(f)
else:
 opt.out.mkdir(parents=True,exist_ok=True)
 with open(file,'a+b')as f:rc=execute(f)
raise SystemExit(rc)
