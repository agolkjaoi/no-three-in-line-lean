"""Parse the saved forest without using the search or the verifier libraries.
This checks covering topology, the digest, and the replay receipts. It does
not establish the numerical inequalities by itself.
"""
from collections import Counter
from fractions import Fraction
import hashlib,json,re,sys
from pathlib import Path
p=Path(__file__).resolve().parents[1]
base=p/'run157802'
src=p/'fullcheck'
def validate(first=0,last=23949,count=120,check=True):
    h=hashlib.sha256()
    for name in ('axis.cpp','driver.py','price.cpp','previous.py','shared.py','schedule.py','support.cpp','hinge.h','patch.py','scan.py','candidate.npz'):
        h.update(((src if name!='candidate.npz' else p/'extended')/name).read_bytes())
    stats=Counter(); depths=Counter();complete=set();peak=Fraction(0);worst=None
    for j in range(count):
        suffix='%d_%d_%d_of_%d'%(first,last,j,count)
        data=(base/('cover_'+suffix+'.tree')).read_bytes()
        header,tree=data.split(b'\n',1)
        assert json.loads(header)==dict(start=first,stop=last,shard=j,shards=count,sha256=h.hexdigest())
        ix=0
        def piece(d):
            nonlocal ix
            assert ix<len(tree) and d<=14
            b=chr(tree[ix]);ix+=1;stats[b]+=1
            if b=='S':
                assert d<14
                return sum(piece(d+1) for k in range(4))
            assert b in 'ABCDEFGHIJKLMNOPabcdefghijqrstuvwx', (suffix,ix,b)
            depths[d]+=1
            return 4**(14-d)
        for index in range(first+j,last,count):
            assert piece(0)==4**14 and index not in complete
            complete.add(index)
        assert ix==len(tree)
        if check:
            log=(base/('job_'+suffix+'_audit.log')).read_text().splitlines()
            assert 'AUDITED RANGE' in log[-1] and 'unresolved 0' in log[-1]
            assert int(re.search('saved_read ([0-9]+)',log[-1])[1])==len(tree)
            assert int(re.search('checked_leaves ([0-9]+)',log[-1])[1])==len(tree)-tree.count(b'S')
            assert log[-2].startswith('MAXIMUM ')
            val=Fraction(log[-2].split()[1])
            assert 0<val<1
            if peak<val:peak=val;worst=log[-2]
    assert complete==set(range(first,last))
    nodes=sum(stats.values());leaves=sum(depths.values())
    assert leaves==3*stats['S']+last-first and nodes==stats['S']+leaves
    print('source and table hash',h.hexdigest())
    print('roots',len(complete),'nodes',nodes,'splits',stats['S'],'leaves',leaves)
    print('depths',sorted(depths.items()))
    print('codes',sorted(stats.items()))
    if check:print('worst replayed bound',worst)
    print('PASS', 'replay logs and topology' if check else 'topology only')
if __name__=='__main__':
    if not __debug__:raise SystemExit('Assertions required')
    validate(check='--structure-only' not in sys.argv)
