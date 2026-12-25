import numpy as np, ctypes as c, time, os
from fractions import Fraction as F
from pathlib import Path
where=Path(__file__).resolve().parent
path=where.parent/'extended'
import hashlib
if not __debug__:raise SystemExit("do not disable assertions")
if hashlib.sha256((path/'candidate.npz').read_bytes()).hexdigest()!="eb46b16095a3d0dab21e42f5fc607f5814b5fa6526ab7587c16e194410b01049":raise SystemExit("unexpected table")
data=np.load(path/'candidate.npz')
def arctan(x):
 u=sum((-1)**j*x**(2*j+1)/(2*j+1)for j in range(16))
 return u,u+x**33/33
assert F(314159265358979,10**14)<16*arctan(F(1,5))[0]-4*arctan(F(1,239))[1]
T,U,S,G,W=[np.ascontiguousarray(data[k])for k in 'TUSGW']
assert __debug__
assert all(a.shape==(161,161) and np.max(abs(a.astype(float)))<1.e15 for a in (T,U,S))
assert (abs(T)<5*10**12).all()
assert G.shape==(160,160) and G.min()>=0 and G.max()<12*10**12
assert all(a.dtype==np.int64 for a in (T,U,S,G,W))
D=1638400000;M=10**12
cuts=[12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76]
laws=[i//4 if i<16 else i for i in range(21)]
w=list(map(int,W))
assert len(w)==21 and min(w)>0 and 2*max(w)<M and w==sorted(w,reverse=True)
fn=c.CDLL(str(where/'support.so')).chord;fn.restype=None
def ptr(a):return c.c_void_p(a.ctypes.data)
total_lib=c.CDLL(str(where/'total.so'))
totalfn=total_lib.chord;totalfn.restype=None
totalcombo=total_lib.combine_total;totalcombo.restype=None
assert (S[:160,:160].shape==(160,160))
assert all(np.array_equal(S[i:i+2,j:j+2],T[i:i+2,j:j+2]) if T[i:i+2,j:j+2].min()<978*M//1000 else S[i:i+2,j:j+2].min()>=978*M//1000 for i in range(160)for j in range(160))
def chord(z,patch,n,threads=4,zone=False,total=False):
 z=np.ascontiguousarray(z,dtype='i8');i,j,h,v=patch
 assert z.shape==(3,2) and z.min()>=0 and z.max()<=D*160 and 1<=n<=65536 and 1<=threads<=128
 assert 0<=i<160 and 0<=j<160 and h in (0,1) and 0<=v<21
 if zone:assert n%32==0 and n<=8192
 bins=4*n if not zone else 4*n*15//8
 assert not total or v>=18
 b=np.zeros((bins,3,2,1 if total else 21),dtype='i8')
 (totalfn if total else fn)(*[ptr(f)for f in (T,U,S,G,z)],int(i),int(j),int(h),int(v),int(n),ptr(b),int(threads),int(zone))
 return b
def matrix(v):
 def price(i,j):
  m=min(w[i],w[j])
  if laws[i]==laws[j]:
   lam=max(m*3,6*min(w[v],m)) if laws[i]==laws[v] else m*3
  else:lam=max(m*2,3*min(w[v],m))
  return 6*M+60000-lam
 return np.array([[price(i,j)for j in range(21)]for i in range(21)],dtype=object)
combo=c.CDLL(str(where/'support.so')).combine;combo.restype=None
def coefficients(b,v,n,zone=False,mode=0):
 assert b.shape==((4*n*15//8 if zone else 4*n),3,2,1 if mode==2 else 21) and b.min()>=0
 if b.max()>100000000:return None
 A=np.asarray(matrix(v),dtype='i8')
 assert b.flags.c_contiguous and b.dtype==np.int64
 m=int(A.min());assert m>0
 if mode==1:A-=m
 out=np.empty((6,2),dtype='u8')
 start=0;z=[0]*6
 for f,k in ([(n,4*n)] if not zone else [(8*n,n),(4*n,3*n//2),(2*n,3*n),(n,2*n)]):
  assert k%4==0 and len(b)>=start+k
  if mode==2:totalcombo(ptr(b[start:]),k//4,c.c_int64(m),ptr(out))
  else:combo(ptr(b[start:]),k//4,ptr(A),ptr(out))
  for i,(x,y)in enumerate(out):z[i]+=(int(x)*2**64+int(y))*(n*8//f)
  start+=k
 assert start==len(b)
 return [F(x,n*8)for x in z]
def finish(v,z):
 if z is None:return F(1000)
 return F(w[laws[v]*4 if v<16 else v]+w[v],M)+3*max(z)/(6*M*6*10**12)/F(314159265358979,10**14)**2
def score(b,v,n,zone=False):
 return finish(v,coefficients(b,v,n,zone))
def divided(z,patch,n,threads,zone,n_total=None):
 v=patch[3]
 if n_total is None:n_total=n
 e=coefficients(chord(z,patch,n,threads,zone),v,n,zone,1)
 f=coefficients(chord(z,patch,n_total,threads,zone,True),v,n_total,zone,2)
 return finish(v,None if e is None or f is None else [x+y for x,y in zip(e,f)])
