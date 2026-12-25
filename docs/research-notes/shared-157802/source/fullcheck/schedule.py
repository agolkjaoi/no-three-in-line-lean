from shared import *
from previous import attempt as old_attempt,choose as old_choose
meshes=[(512,4,1),(512,2,1),(512,4,2),(512,4,2),(768,4,2),(1024,4,2),(2048,4,1),(4096,2,0),(512,2,2),(512,4,3)]
primary=[16,17,18,19,20,21,22,23,13,14,15]
second={17:16,19:20,20:21,21:22,22:23,23:13,13:14,14:15}
@lru_cache(maxsize=1)
def unt(root,z,n,threads):
 # All three late roles use the same S and T0 for the total chord.
 return chord(z,(*root,20),n,threads,True,True)
@lru_cache(maxsize=64)
def line(root,z,k,threads):
 n,r,d=meshes[k-16]
 rr=roles(root,z)
 assert rr
 P=ancestor(root,z,d)
 G0=barycentric(P,z,1<<d)
 cap=[F(0)]*3
 U=None
 for v in rr:
  if v<18:
   value=score(chord(z,(*root,v),n*r,threads,True),v,n*r,True)
   cap=[max(b,value)for b in cap]
  else:
   H=cached(root,P,v,n,threads,True)
   if H is None:return (F(1000),)*3
   if U is None:U=unt(root,z,n*r,threads)
   vec=merge(H,U,n,r,True,G0,1<<d,v,True,(root,z))
   cap=[max(x,y)for x,y in zip(cap,vec)]
 return tuple(cap)
def restrict(root,z,k,threads):
 assert 32<=k<40
 gap,idx=1,k-32
 p=ancestor(root,z,gap)
 coef=line(root,p,16+idx,threads)
 g=1<<gap
 rows=barycentric(p,z,g)
 return tuple(sum(int(a)*x for a,x in zip(row,coef))/g for row in rows)
def attempt(root,z,k,threads):
 if k<16:return old_attempt(root,z,k,threads)
 if k>=32:return max(restrict(root,z,k,threads))
 return max(line(root,z,k,threads))
def encode(k):
 return bytes([65+k]) if k<16 else bytes([97+k-16])
def decode(b):
 if b'A'<=b<=b'P':return b[0]-65
 if b'a'<=b<bytes([97+len(meshes)]):return b[0]-97+16
 if 113<=b[0]<121:return b[0]-97+16
 return None
def reset():
 cached.cache_clear()
 unt.cache_clear()
 line.cache_clear()
def choose(root,z,depth,threads):
 if max(roles(root,z))<18:return old_choose(root,z,depth,threads)
 if depth<4:return b'S'
 k=primary[depth-4]
 if depth>4 and primary[depth-5]>=16:
  code=32+primary[depth-5]-16
  if attempt(root,z,code,threads)<1:return encode(code)
 if depth==5 and attempt(root,z,24,threads)<1:return encode(24)
 if depth==7 and attempt(root,z,25,threads)<1:return encode(25)
 val=attempt(root,z,k,threads)
 if val<1:return encode(k)
 if depth==14:return b'?'
 if k in second and val<F(100023,100000):
  k2=second[k]
  if attempt(root,z,k2,threads)<1:return encode(k2)
 return b'S'
