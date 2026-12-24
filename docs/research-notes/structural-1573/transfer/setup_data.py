from fractions import Fraction as F
from math import ceil,floor,isqrt,lcm
def parse(f):
    return [[F(x) for x in r.strip().split(',')]for r in open(f+'.csv')]
K=160
G=parse('density')
C=parse('clock')
D=[x for (x,) in parse('exponents')]
T=list(map(int,open('v.dat').read().split()))[25601:]
S=[[F(T[i*(K+1)+j],10**6) if T[i*(K+1)+j]<=1010000 else (C[i][j]+C[j][i])/2 for j in range(K+1)]for i in range(K+1)]
arr=lambda A:[x for r in A for x in r]
H=[floor(x*1000000)for x in arr(G)]
P=[ceil(x*100000)for x in arr(G)]
R=[round(x*1000000000)for x in arr(S)]
if __name__=='__main__':
    with open('early.dat','w')as f:print(K,*P,*T,*([0]*(K*K)),file=f)
