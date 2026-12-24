from math import floor
from fractions import Fraction as F
from pathlib import Path
import sys
c=[25763000,16994000,11754000,5805000,3956000,1895000,324000,0]
mass=F(402690119080084075584587,256000000000000000000000)
r=(F("1.573")/mass)**2
assert F('3.141592654')**2*F('0.30396355')<3
for j,v in enumerate(c):
 i,n,y,b=map(int,Path(f'obs{j}.log').read_text().split())
 assert i==j+1 and b==20*v and n==(131072 if j<7 else 2097152)
 w=(r*y+b)/10**9
 print(i,n,y,b,'full lower',float(w),'ppb',floor((w-1)*10**9))
 assert w>1
 assert ((F("1.572998")/mass)**2*y+b)>10**9
print('PASS eight-layer obstruction')
B1=F(484781576,742370000)*r
assert B1>F('.6530119') and (1-B1)/(2-B1)<F('.257603')
