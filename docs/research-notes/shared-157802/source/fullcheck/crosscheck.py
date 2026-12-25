from patch import *
import random
def directions(n,zone):
 if not zone:return np.array([(d,k/n,(k+1)/n)for d in range(2) for k in range(-n,n)])
 bins=[]
 for q,(l,r)in enumerate([(0,1),(1,4),(4,16),(16,32)]):
  f=n*(8>>q)
  for d in range(2):
   for s in (1,-1):
    a,b=l*f//32,r*f//32
    if s<0:a,b=-b,-a
    bins.extend((d,k/f,(k+1)/f)for k in range(a,b))
 return np.array(bins)
def reference(P,chart,t):
 lib=c.CDLL(str(where/'reference.so')).score_var;lib.restype=None
 out=np.empty((len(P),22))
 arr=[T/M,S/M,G/M,np.ascontiguousarray(chart),np.r_[16.,32.,46.,62.,76.,(U/M).ravel()]]
 assert all(x.dtype==np.float64 and x.flags.c_contiguous for x in arr+[out,P,t])
 lib(*map(ptr,arr),len(P),ptr(P),1,ptr(out),ptr(t))
 return out
rng=np.random.default_rng(3267);roots=list(universe());random.Random(752).shuffle(roots)
pools=[[] for i in range(21)]
for r in roots:
 zs=vertices(r)
 v=roles(r,zs)
 if len(v)==1:pools[v[0]].append(r)
ct=0;gap=0
for v in range(21):
 for size,zone,n in [(1,False,157),(5,True,192),(8,False,321)]:
  r=pools[v][size%len(pools[v])]
  zz=vertices(r)
  for _ in range(size):zz=parts(zz)[rng.integers(4)]
  h=chord(zz,(*r,v),n,3,zone)
  b=directions(n,zone)
  bary=rng.dirichlet([.5]*3,len(b));a=rng.uniform(1e-5,1-1e-5,len(b))
  pts=bary@np.array(zz)/D
  t=b[:,1]+a*(b[:,2]-b[:,1])
  ref=reference(pts,b[:,0],t)
  assert np.all(ref[:,0]==v)
  ub=np.einsum('ijkl,ij,ik->il',h,bary,np.c_[1-a,a])/1.e6
  e=(ref[:,1:]-ub).max()
  gap=max(gap,e)
  assert e<1.e-7,(v,size,r,e)
  if v>=18:
   btot=chord(zz,(*r,v),n,3,zone,True)
   utot=np.einsum("ijkl,ij,ik->il",btot,bary,np.c_[1-a,a])[:,0]/1.e6
   assert (ref[:,1:].sum(1)-utot).max()<1.e-7
  ct+=len(b)
print('floating checks on interiors, all 21 roles:',ct,'directions, largest component excess',gap)

p,z=next(example())
assert roles(p,z)==roles(p,np.array(z))==[20]
assert bound(np.array(p),np.array(z),512)==bound(p,z,512)>1
print('NumPy scalar and native integer inputs agree')
for v in (18,19,20):
 n=32
 for zone in (False,True):
  x=rng.integers(0,500000,(4*n*15//8 if zone else 4*n,3,2,21),dtype=np.int64)
  y=x.sum(axis=-1,keepdims=True)
  assert coefficients(x,v,n,zone)==[a+b for a,b in zip(coefficients(x,v,n,zone,1),coefficients(y,v,n,zone,2))]
print('split exact coefficient identity verified on synthetic inputs')
