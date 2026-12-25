"""Report a box lower bound on the original candidate, with no 1e-8 cushion."""
from fractions import Fraction as F
from pathlib import Path
import sys
def atan(x):
 y=sum((-1)**j*x**(2*j+1)/(2*j+1) for j in range(14))
 return y,y+x**29/29
assert 16*atan(F(1,5))[1]-4*atan(F(1,239))[0]<F(314159265358980,10**14)
path=Path(__file__).parent/'lower.log'
if len(sys.argv)>1:path=Path(sys.argv[1])
for line in path.read_text().splitlines():
 n,*d=map(int,line.split())
 assert len(d)==4 and 0<n<=2**24 and min(d)>=0
 score=F(1,10**7)+F(3*sum(d),n*10**13)/F(314159265358980,10**14)**2
 print(n,'H0 >=',score,'~',float(score))
 print('uniform scaling down to 1.578:',float(F(1,10**7)+(score-F(1,10**7))*F(1578*2560000000000,4039731200025609)**2))
assert score>1
