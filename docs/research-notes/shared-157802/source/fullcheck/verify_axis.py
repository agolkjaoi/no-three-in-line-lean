"""Independent Python integer check of the new strip bounds and the replacement logic."""
from schedule import *
import random
A0=np.minimum.reduce([S[:-1,:-1],S[1:,:-1],S[:-1,1:],S[1:,1:]])
def ceildiv(x,d):return -(-x//d)
def verify(root,z,v,n,ratio,d):
 parent=ancestor(root,z,d)
 g=1<<d;B=barycentric(parent,z,g)
 h=cached(root,parent,v,n,1,True)
 u=unt(root,z,n*ratio,1)
 assert h is not None and safe(u)
 Z,hi=cap_inputs(root,z)
 i,j,_=root
 def direct(x,y):
  a=x-i*D;b=y-j*D
  return ceildiv((D-max(a,b))*int(S[i,j])+abs(a-b)*int(S[i+(a>b),j+(a<=b)])+min(a,b)*int(S[i+1,j+1]),D)
 assert hi==max([978*10**9]+[direct(*p) for p in z])
 original=merge(h,u,n,ratio,True,B,g,v,True)
 den=n*ratio*8*10**12*F(314159265358979,10**14)**2
 def nums(x):
  vals=[(k-F(2*w[v],M))*den for k in x]
  assert all(t.denominator==1 for t in vals)
  return list(map(int,vals))
 running=nums(original)
 blocklen=n*ratio//4;f=8*n*ratio;scale=1<<24
 checks=0;used=0
 for c0 in range(4):
  swap=c0//2
  X=[p[swap] for p in z];Y=[p[1-swap] for p in z]
  x=np.arange(160,dtype='i8')*D
  y=x[:,None]
  q=np.where(A0<hi,G,0)
  q=q if swap else q.T
  for lo in [0,1,2,4,8,16,32]:
   if lo>=blocklen:continue
   end=min(blocklen,max(1,2*lo))
   l,r=(-end,-lo) if c0%2 else (lo,end)
   vals=[height*f+t*(x+off-pivot) for off in [0,D] for height in (min(Y),max(Y)) for pivot in (min(X),max(X)) for t in [l,r]]
   mask=((y+D)*f>=np.minimum.reduce(vals))&(y*f<=np.maximum.reduce(vals))
   chordmax=ceildiv(int(np.where(mask,q,0).max(0).sum()),160*10**6)
   assert chordmax==axislib.strip(ptr(G),ptr(S),ptr(Z),c.c_int64(hi),swap,f,l,r)
   checks+=1
   for t in range(lo,end):
    k=c0*blocklen+(blocklen-1-t if c0%2 else t)
    group,s=divmod(k,ratio)
    row=list(map(int,h[group]))
    trial=[]
    for a,vec in enumerate(B.tolist()):
     y0,y1=[ceildiv(sum(vec[j]*row[1+2*j+e] for j in range(3)),g)for e in (0,1)]
     a0,a1=[ceildiv(row[0]*int(u[k,a,e,0])+ceildiv(y0*(ratio-s-e)+y1*(s+e),ratio),scale) for e in (0,1)]
     trial.append(running[a]-a0*a0-a0*a1-a1*a1+3*chordmax**2)
    if max(trial)<max(running):
     used+=1;running=trial
 out=merge(h,u,n,ratio,True,B,g,v,True,(root,z))
 assert nums(out)==running and max(out)<=max(original)
 return checks,used
if __name__=='__main__':
 rng=random.Random(978157802)
 pool=list(universe())
 mixed=[r for r in pool if len(roles(r,vertices(r)))>1]
 checks=used=cases=0
 for v in (18,19,20):
  a=[r for r in pool if v in roles(r,vertices(r))]
  for j in range(20):
   r=rng.choice(a if j<16 else [q for q in mixed if v in roles(q,vertices(q))])
   z=vertices(r)
   for _ in range(4+j%4):
    z=rng.choice([zz for zz in parts(z) if v in roles(r,zz)])
   t,b=verify(r,z,v,[512,768,1024,2048,4096][j%5],4 if j%5!=4 else 2,j%5)
   checks+=t;used+=b;cases+=1
 print('exact comparisons: triangles',cases,'bands',checks,'replaced bins',used)
