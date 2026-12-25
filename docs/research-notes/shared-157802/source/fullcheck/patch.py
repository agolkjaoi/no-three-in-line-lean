from driver import *
from itertools import product
from operator import index
def universe():
 for i in range(160):
  for j in range(i+1):
   if G[i,j]>0:
    for h in range(1+(i!=j)):
     yield (i,j,h)
def vertices(parent):
 i,j,h=map(index,parent)
 return ((i*D,j*D),((i+1-h)*D,(j+h)*D),((i+1)*D,(j+1)*D))
def parts(z):
 a,b,c=z
 def mid(u,v):
  x,y=u[0]+v[0],u[1]+v[1]
  assert x%2==0 and y%2==0
  return x//2,y//2
 d,e,f=mid(a,b),mid(b,c),mid(c,a)
 return ((a,d,f),(d,b,e),(f,e,c),(d,e,f))
def roles(parent,z):
 i,j,h=map(index,parent)
 x0,y0=i*D,j*D
 tt=[]
 for x,y in z:
  x,y=index(x),index(y)
  u=x-x0;v=y-y0
  assert 0<=min(u,v)<=max(u,v)<=D and (v<=u if not h else u<=v)
  tt.append((D-max(u,v))*int(T[i,j])+abs(u-v)*int(T[i+1-h,j+h])+min(u,v)*int(T[i+1,j+1]))
 aa=[-10*M*D,978*10**9*D,1052*10**9*D,1120*10**9*D,10*M*D]
 first=sum(abs(2*i-2*j+1-2*h)>=2*t for t in cuts)
 return [v for v,l,r in zip([first,18,19,20],aa,aa[1:]) if min(tt)<r and max(tt)>=l]
def bound(parent,z,n,threads=4,zone=True):
 parent=tuple(map(index,parent))
 z=tuple(tuple(map(index,pt))for pt in z)
 n,threads=index(n),index(threads)
 rr=roles(parent,z)
 assert rr and G[parent[0],parent[1]]>0
 return max(score(chord(z,(*parent,v),n,threads,zone),v,n,zone)for v in rr)
def example(side=256):
 assert D%side==0
 r=D//side
 for xsgn,ysgn in product([-1,1],repeat=2):
  x,y=154*D,16*D+D//2
  a,b,c,d=(x,y),(x+xsgn*r,y),(x+xsgn*r,y+ysgn*r),(x,y+ysgn*r)
  for z in [(a,b,c),(a,d,c)]:
   yield ((153,16,0) if xsgn<0 else (154,16,1)),z
def demo(n=4096,nt=4,side=256):
 start=time.time()
 vals=[]
 for parent,z in example(side):
  v=bound(parent,z,n,nt)
  print(parent,z,v,float(v),flush=True);vals.append(v)
 top=max(vals)
 print("hard box halfwidth",F(1,side),"bins",15*n//2,"max",float(top),"time",round(time.time()-start,3))
 assert top<1
if __name__=='__main__':demo()
