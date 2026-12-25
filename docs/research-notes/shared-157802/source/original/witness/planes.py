from pathlib import Path
from fractions import Fraction as F
import hashlib,numpy as np
root=Path(__file__).resolve().parent
source=root.parent/'extended/candidate.npz'
assert hashlib.sha256(source.read_bytes()).hexdigest()=='a5a9c7ca100a66740f26262d335807d20aa3a49a01a44a653cf07c1dd2b01b9b'
f=np.load(source)
G,S,T,W=(f[k] for k in 'GSTW')
M=10**12;D=10**8
X,Y=138*D-100,286500000
I,J=X//D,Y//D
assert G[I,J]>0 and X%D>Y%D+2 and X%D<D-1 and Y%D>1
cuts=[12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76]
limits=[-10*M,978*10**9,1052*10**9,1120*10**9,10*M]
def field(F,i,j,h):
 f0=int(F[i,j]); f1=int(F[i+1-h,j+h]); f2=int(F[i+1,j+1])
 a,b=(f2-f1,f1-f0) if h else (f1-f0,f2-f1)
 return a,b,D*f0+a*(X-D*i)+b*(Y-D*j)
a,b,c=field(S,I,J,0)
deadline=c-abs(a)-abs(b)
assert int(np.min(T[I:I+2,J:J+2]))>limits[3] and deadline>limits[1]*D
def pieces():
 for i,j in np.argwhere(G>0).tolist():
  dx,dy=X-D*i,Y-D*j
  if int(S[i:i+2,j:j+2].min())*D>=deadline:continue
  box=[(-1,0,dx),(1,0,D-dx),(0,-1,dy),(0,1,D-dy)]
  def emit(v,planes):
   adjusted=[(a,b,c-abs(a)-abs(b)) for a,b,c in planes]
   return ' '.join(map(str,[i,j,int(G[i,j]),v,len(planes),*[val for row in adjusted for val in row]]))
  def tag(t):return sum(t>=l for l in limits[1:-1])
  stage=tag(int(T[i:i+2,j:j+2].min()))
  if (stage==tag(int(T[i:i+2,j:j+2].max())) and int(S[i:i+2,j:j+2].max())*D<deadline and
      (stage or abs(i-j) not in cuts)):
   v=stage+17 if stage else sum(abs(i-j)>=s for s in cuts)
   yield emit(v,box)
   continue
  for h in range(2):
   sign=2*h-1
   tri=box+[(sign,-sign,sign*(dy-dx))]
   vt=[(i,j),(i+1-h,j+h),(i+1,j+1)]
   tt=[int(T[p]) for p in vt]
   ss=[int(S[p]) for p in vt]
   if min(ss)*D>=deadline:continue
   a,b,c=field(S,i,j,h)
   if max(ss)*D>=deadline:tri.append((a,b,deadline-c))
   a,b,c=field(T,i,j,h)
   for st in range(tag(min(tt)),tag(max(tt))+1):
    lo,hi=limits[st:st+2]
    faces=tri.copy()
    if min(tt)<lo:faces.append((-a,-b,c-D*lo))
    if max(tt)>=hi:faces.append((a,b,D*hi-c))
    v=st+17 if st else sum(abs(2*i-2*j+1-2*h)>=2*s for s in cuts)
    yield emit(v,faces)
def law(j):return j//4 if j<16 else j
def price(i,j):
 m=int(min(W[i],W[j]));v=min(int(W[20]),m)
 d=(max(3*m,6*v) if law(i)==20 else 3*m) if law(i)==law(j) else max(2*m,3*v)
 return 6*M-d
if __name__=='__main__':
 rows=list(pieces())
 with (root/'proof.in').open('w',newline='\n') as out:
  print(X,Y,D,len(rows),file=out)
  for i in range(21):print(*(price(i,j) for j in range(21)),file=out)
  for row in rows: print(row,file=out)
 print('pieces',len(rows),'cost',2*int(W[20]),'density',G[I,J])
