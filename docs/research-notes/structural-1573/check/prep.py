import sys
sys.path.insert(0,"../transfer")
from os import chdir
chdir("../transfer")
from setup_data import *
chdir("../check")
u={b:F(K*K,50000*(104**2-(154-b)**2)) for b in range(55,126,10)}
gg=[G[i][j]+(sum(u[b] for b in u if min(i,j)<b) if min(i,j)>=50 and max(i,j)<154 else 0) for i in range(K)for j in range(K)]
with open('board.dat','w')as f:
    print(K,*[ceil(g*10**5)for g in gg],*R,*T,*[floor(g*10**5)for g in gg],file=f)
assert all(S[i][j]==F(T[161*i+j],10**6) or T[i*161+j]>1010000 for i in range(161) for j in range(161))
assert all(r==t*1000 or t>1010000 for r,t in zip(R,T))
with open('fineboard.dat','w')as f:
    print(K,*[ceil(g*10**5)for g in gg],*R,*T,*[floor(g*10**7)for g in gg],file=f)
assert F("3.141592654")**2*F(".30396355")<3
assert all(not (T[i*161+j]==T[(i+1)*161+j+1] and T[i*161+j] in (T[(i+1)*161+j],T[i*161+j+1])) for i in range(K)for j in range(K))
assert sum(gg)/K**2==F(402690119080084075584587,256000000000000000000000)
assert all(g==gg[(i%K)*K+i//K]for i,g in enumerate(gg))
assert all(abs(s-F(r,10**9))<=F(1,2*10**9)for s,r in zip(arr(S),R))
assert all(D[i]==D[7]for i in range(7,13))
assert [floor(x*10**8)for x in [F('.297'),F('.181')]+D[2:7]]==[29700000,18100000,11711484,5769433,3912332,1854900,287583]
assert D[7]<=F(5,10**8)
