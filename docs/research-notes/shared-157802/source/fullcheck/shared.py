from patch import *
from functools import lru_cache
lib=c.CDLL(str(where/'price.so'))
red=lib.reduce21;red.restype=None
ass=lib.assemble;ass.restype=None
@lru_cache(None)
def table(v):
 assert 18<=v<=20
 A=np.asarray(matrix(v),dtype='i8')
 assert 3*M<A.min()<=A.max()<=6*M+60000
 b=[];d=[]
 for i in range(21):
  a=max(2*w[i],3*min(w[i],w[v]))
  b.append(a);d.append(6*M+60000-int(A[i,i])-a)
 assert min(b)>=0 and min(d)>=0
 for i in range(21):
  for j in range(i,21):
   same=laws[i]==laws[j]
   assert b[i]>=b[j] and (not same or d[i]>=d[j])
   assert 6*M+60000-int(A[i,j])==b[j]+(d[j] if same else 0)
 return A
def safe(b):
 assert b.flags.c_contiguous and b.dtype==np.int64 and b.min()>=0
 return b.max()<=100000000
def collapse(b,v):
 if not safe(b):return None
 assert b.shape[1:]==(3,2,21)
 h=np.empty((len(b),7),dtype='i8')
 A=table(v)
 red(ptr(b),len(b),ptr(A),ptr(h))
 return h
@lru_cache(maxsize=16)
def cached(root,parent,v,n,threads,zone):
 return collapse(chord(parent,(*root,v),n,threads,zone),v)
def barycentric(parent,z,g):
 (x,y),(u,v),(a,b)=parent
 det=(u-x)*(b-y)-(v-y)*(a-x); assert det!=0
 rows=[]
 for i,j in z:
  r,R=divmod(g*((i-x)*(b-y)-(j-y)*(a-x)),det)
  s,S=divmod(g*((j-y)*(u-x)-(i-x)*(v-y)),det)
  assert R==0 and S==0 and 0<=r<=g and 0<=s<=g-r
  rows.append([g-r-s,r,s])
 return np.array(rows,dtype='i8')
def ancestor(root,z,delta):
 if not delta:return z
 p=vertices(root)
 target=(max(x for x,y in z)-min(x for x,y in z))*(1<<delta)
 X=sum(x for x,y in z);Y=sum(y for x,y in z)
 size=D
 while size>target:
  for q in parts(p):
   xx=[x for x,y in q];yy=[y for x,y in q];d=[x-y for x,y in q]
   if 3*min(xx)<=X<=3*max(xx) and 3*min(yy)<=Y<=3*max(yy) and 3*min(d)<=X-Y<=3*max(d):
    p=q; break
  else:raise ValueError('triangle outside its root')
  size//=2
 assert size==target
 return p
axislib=c.CDLL(str(where/'axis.so'))
axislib.strip.restype=c.c_int64
axislib.tighten.restype=c.c_int
field=G
def cap_inputs(root,z):
 i,j,h=map(index,root)
 lo=int(S[i,j]);side=int(S[i+1-h,j+h]);tip=int(S[i+1,j+1])
 hi=978*10**9
 for x,y in z:
  a,b=index(x)-i*D,index(y)-j*D
  assert 0<=min(a,b)<=max(a,b)<=D and (a<=b if h else b<=a)
  hi=max(hi,((D-max(a,b))*lo+abs(a-b)*side+min(a,b)*tip+D-1)//D)
 return np.ascontiguousarray(z,dtype='i8'),hi
def tighten(H,h,u,n,ratio,B,g,root,z):
 Z,hi=cap_inputs(root,z)
 out=np.array([[x>>64,x%(1<<64)] for x in H],dtype='u8')
 count=axislib.tighten(ptr(field),ptr(S),ptr(Z),c.c_int64(hi),ptr(h),ptr(u),ptr(B),g,n,ratio,ptr(out))
 vals=[(int(x)<<64)+int(y) for x,y in out]
 assert max(vals)<=max(H)
 return vals,count
def merge(h,u,n,ratio,zone,G,g,v,plane=False,region=None):
 if h is None or not safe(u):return (F(1000),)*3 if plane else F(1000)
 assert len(u)==ratio*len(h) and u.shape[1:]==(3,2,1)
 assert 1<=ratio<=16 and 1<=g<=16
 assert G.shape==(3,3) and (G>=0).all() and (G.sum(axis=1)==g).all() and G.flags.c_contiguous and G.dtype==np.int64
 limits=[(4*n,8)] if not zone else [(n,1),(3*n//2,2),(3*n,4),(2*n,8)]
 start=0;H=[0]*3;out=np.empty((3,2),dtype='u8')
 for k,w0 in limits:
  assert k>0 and start+k<=len(h)
  ass(ptr(h[start:]),ptr(u[ratio*start:]),k,ratio,ptr(G),g,ptr(out))
  for j,(a,b) in enumerate(out):H[j]+=(int(a)*2**64+int(b))*w0
  start+=k
 assert start==len(h)
 if region is not None:
  assert plane and zone and v>=18 and n%32==0 and n*ratio<=8192
  assert int(W.min())>=30000
  H,_=tighten(H,h,u,n,ratio,G,g,*region)
 if plane:return tuple(F(2*w[v],M)+F(x,n*ratio*8*10**12)/F(314159265358979,10**14)**2 for x in H)
 return F(2*w[v],M)+F(max(H),n*ratio*8*10**12)/F(314159265358979,10**14)**2
def shared(root,z,v,n,ratio,delta,threads=1,zone=True):
 root=tuple(map(index,root));z=tuple(tuple(map(index,pt))for pt in z)
 n,ratio,delta,threads,v=map(index,(n,ratio,delta,threads,v))
 assert 18<=v<=20 and 0<=delta<=4
 p=ancestor(root,z,delta)
 g=1<<delta
 G0=barycentric(p,z,g)
 h=cached(root,p,v,n,threads,zone)
 if h is None:return F(1000)
 u=chord(z,(*root,v),n*ratio,threads,zone,True)
 return merge(h,u,n,ratio,zone,G0,g,v)
