"""Verify one-step restriction by the explicit midpoint formula. Test active late roles."""
from schedule import *
import random
def main():
 codes=list(range(16+len(meshes)))+list(range(32,40))
 assert all(decode(encode(k))==k for k in codes)
 assert decode(b'S')==decode(b'?')==None
 rows=[r for r in universe()if min(roles(r,vertices(r)))>=18]
 rng=random.Random(63352);cnt=uses=0
 for i,root in enumerate(rng.sample(rows,24)):
  z=vertices(root)
  for j in range(4+i%3):z=parts(z)[rng.randrange(4)]
  k=primary[i%3]
  v=roles(root,z)
  assert len(v)>=1
  a,b,c0=line(root,z,k,1)
  x,y,w0=(a+b)/2,(b+c0)/2,(c0+a)/2
  expect=[(a,x,w0),(x,b,y),(w0,y,c0),(x,y,w0)]
  for u,ex in zip(parts(z),expect):
   val=restrict(root,u,k+16,1)
   assert val==ex
   cnt+=1
   uses+=int(max(a,b,c0)>=1 and max(val)<1)
  if i<6:
   tot=[chord(z,(*root,v0),256,1,True,True)for v0 in range(18,21)]
   assert (tot[0]==tot[1]).all()and(tot[0]==tot[2]).all()
  reset()
  assert line(root,z,k,2)==(a,b,c0)
 print('codes',len(codes),'midpoint comparisons',cnt,'parent failed / child certified',uses)
if __name__=='__main__':main()
