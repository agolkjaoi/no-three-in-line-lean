"""Python integer reference for rank reduction and restriction."""
import math
from schedule import *
rng=np.random.default_rng(1578034)
R=2**24
def exactrow(row,A):
 b=[list(map(int,x)) for x in row.reshape(6,21)]
 h=list(map(sum,zip(*b)))
 if not any(h):return [0]*7
 active=[j for j in range(21) if h[j]]
 shift=0
 while (sum(h)>>shift)>100000:shift+=1
 h=[x>>shift for x in h]
 f=[sum(x*y for x,y in zip(r,h))for r in A]
 den=math.isqrt(6*M*sum(x*y for x,y in zip(f,h)))
 c=[(x*R+den-1)//den for x in f]
 eta=min(c[j]for j in active)
 return [eta]+[sum((x-eta)*y for x,y in zip(c,l))for l in b]
def verify(b,u,z,root,parent,g,v,n,ratio,zone):
 B=barycentric(parent,z,g)
 assert all(tuple(sum(int(B[i,j])*parent[j][k] for j in range(3))//g for k in range(2))==z[i] for i in range(3))
 h=collapse(b,v)
 assert h is not None
 A=matrix(v).tolist()
 for j,row in enumerate(b):assert exactrow(row,A)==h[j].tolist()
 result=merge(h,u,n,ratio,zone,B,g,v)
 H=[0]*3
 weights=([1]*n+[2]*(3*n//2)+[4]*(3*n)+[8]*(2*n))if zone else [8]*(4*n)
 for t,row in enumerate(h.tolist()):
  for j in range(3):
   y=[(sum(int(B[j,i])*row[1+2*i+e]for i in range(3))+g-1)//g for e in range(2)]
   for i in range(ratio):
    p=[]
    for e in [0,1]:
     x=((ratio-i-e)*y[0]+(i+e)*y[1]+ratio-1)//ratio
     x+=row[0]*int(u[t*ratio+i,j,e,0])
     p.append((x+R-1)//R)
    H[j]+=weights[t]*(p[0]**2+p[1]**2+p[0]*p[1])
 expected=F(2*w[v],M)+F(max(H),8*n*ratio*10**12)*F(10**14,314159265358979)**2
 assert result==expected
 assert merge(h,u,n,ratio,zone,B,g,v,True)==tuple(F(2*w[v],M)+F(x,8*n*ratio*10**12)*F(10**14,314159265358979)**2 for x in H)
 return len(b)
def run():
 tests=rows=0
 pool=list(universe())
 for v in [18,19,20]:
  root=next(r for r in pool if roles(r,vertices(r))==[v])
  for d in [0,1,2,3,4]:
   for zone,n,ratio in [(0,43,3),(1,32,2),(1,32,4),(1,32,16)]:
    p=vertices(root);z=p
    for _ in range(d):z=parts(z)[rng.integers(4)]
    assert p==ancestor(root,z,d)
    b=chord(p,(*root,v),n,2,zone)
    u=chord(z,(*root,v),n*ratio,2,zone,True)
    if ratio==16:
     b[:]=rng.integers(0,100000001,b.shape)
     u[:]=rng.integers(0,100000001,u.shape)
     b[:10]=0;b[3:6,:,0,1]=1;b[11]=100000000;u[11]=100000000
    rows+=verify(b,u,z,root,p,1<<d,v,n,ratio,zone)
    tests+=1
 print('independent integer agreement',tests,'cases',rows,'coarse bins')
 print('rank bound on closed box')
 for n,r in [(512,4),(1536,4)]:
  m=max(shared(root,z,20,n,r,0,2) for root,z in example(256))
  print(n,r,m,float(m),flush=True)
  if n==1536:assert m<1
 for depth in range(15):
  for _ in range(100):
   p=pool[rng.integers(len(pool))]
   lineage=[vertices(p)]
   for i in range(depth):lineage.append(parts(lineage[-1])[rng.integers(4)])
   for d in range(min(depth,4)+1):
    a=ancestor(p,lineage[-1],d)
    assert a==lineage[-1-d]
    barycentric(a,lineage[-1],1<<d)
 print('ancestor recovery 1500 paths')
if __name__=='__main__':run()
