"""Exact patch arithmetic and transcript checks. Use python -B verify.py --replay to recompute the affected angles on Linux."""
from pathlib import Path
import sys, re, subprocess, argparse, os
from fractions import Fraction as Q
from math import gcd
from hashlib import sha256
from collections import defaultdict
from decimal import Decimal, localcontext

K=160
M=K*K*100000
G=Q(25097652704,25097634175)
Gplus=G*Q(2500000001,2500000000)
# case -> initial subdivision, initial bins, max subdivision, earliest changed time, exact gain
cases={'r2040000_500':(16,2560,1024,2040646,47460)}
def check(x,label='check'):
    if not x: raise ValueError(label)
def get(name,digest):
    b=Path(name).read_bytes().replace(b'\r\n',b'\n')
    check(sha256(b).hexdigest()==digest,name)
    return b.decode('ascii')
def make(case):
    a=list(map(int,get('input/v160.dat','601f729959721039814cd3906e85802f4ec5e40140bda44a66307cfc56495448').split()))
    check(len(a)==1+K*K+(K+1)**2 and a[0]==K)
    H=a[1:K*K+1]
    T=a[K*K+1:]
    check(sum(H)==4015621468 and max(map(abs,T))<=3000000)
    def t(i,j):return T[i*(K+1)+j]
    for i in range(K+1):
        for j in range(K+1):
            check(t(i,j)==t(j,i))
            if i<K and j<K:
                check(H[i*K+j]==H[j*K+i])
                check(t(i,j)!=t(i+1,j+1) or (t(i,j)!=t(i+1,j) and t(i,j)!=t(i,j+1)))
    base=sum(H); diff={}
    for line in Path(case+'.patch').read_text().splitlines():
        i,j,inc=map(int,line.split())
        check(0<=i<=j<K and inc and (i,j) not in diff)
        diff[i,j]=diff[j,i]=inc
    for (i,j),inc in diff.items():H[i*K+j]+=inc
    check(sum(H)==base+cases[case][4] and min(H)>=0 and max(H)<=875337)
    cut=min(t(i+u,j+v) for i,j in diff for u in (0,1) for v in (0,1))
    check(cut==cases[case][3])
    print('case',case,'changes',len(diff),'up',sum(z>0 for z in diff.values()),'down',sum(z<0 for z in diff.values()),'cut',cut,'gain',sum(diff.values()))
    data='160\n'+' '.join(map(str,H))+'\n'+' '.join(map(str,T))+'\n'
    tab=Path(case+'.dat')
    if tab.exists():check(data==tab.read_text(), 'modified table')
    else:tab.write_text(data,encoding='ascii',newline='\n')
    dg=sha256(data.encode('ascii')).hexdigest()
    check(dg=={'pilot':'9be1a26281869fdac6dc06f1c6b1cbdfda081889799c39987be4c1ab9a06c94a',
          'r2040000_500':'7edb3a11cde1d85101a68d6e3a7ca760240aa340c083fbd788352c98f86c73a0'}[case],'patched digest')
    print('table digest',dg)
    return H,t

def linecheck(H):
    # Parameterize a line by (x,y)=(b t, a t + c/b) in cell units.
    # For nonzero a, on each integer intercept c, use (x-i)*abs(a)
    # as the local variable. Its full range in a cell has length |a|.
    ans=[]
    for b in range(1,5):
        best=Q()
        for a in range(-b,b+1):
            if gcd(a,b)!=1:continue
            if not a:
                best=max(best,Q(max(sum(H[i*K:(i+1)*K]) for i in range(K)),K*100000))
                continue
            m=abs(a)
            sums=defaultdict(int)
            # Convolution of the two interval indicators in this coordinate.
            for index,z in enumerate(H):
                if not z:continue
                i,j=divmod(index,K)
                low=b*j-a*i-max(a,0)
                for l in range(1,b+m):
                    sums[low+l]+=z*min(l,m,b,b+m-l)
            best=max(best,Q(max(sums.values()),b*m*K*100000))
        ans.append(best)
    ans.append(Q(max(H),5*100000))
    for b,load in enumerate(ans,1):
        print('line',str(b)+('+' if b==5 else ''),load,'scaled',float(load*G))
    check(max(ans)*Gplus<2-3*Q(1,10**11),'capacity')
    print('largest line at final scale',max(ans)*Gplus)

def count(t,d,cut):
    # Generate the two types of small triangles from their four corner times.
    def time(i,j,x,y):
        return ((d-max(x,y))*t(i,j)+min(x,y)*t(i+1,j+1)
                +max(0,x-y)*t(i+1,j)+max(0,y-x)*t(i,j+1))
    total=0
    for i in range(K):
        for j in range(i,K):
            if max(t(i+u,j+v) for u in (0,1) for v in (0,1))<=cut: continue
            p=[[time(i,j,x,y)>cut*d for y in range(d+1)] for x in range(d+1)]
            for x in range(d):
                for y in range(x if i==j else 0,d):
                    pair=p[x][y] or p[x+1][y+1]
                    total+=int(pair or p[x][y+1])
                    if i!=j or x<y:total+=int(pair or p[x+1][y])
    return total
def stages(lines,first,d,n,maxd):
    visits=leaves=0; peak=Q(); count=first
    while count:
        check(d<=maxd and next(lines)==f'D {d} N {n} count {count}','level')
        row=next(lines)
        match=re.fullmatch(r'accepted (\d+) max (\d+) digest (\d+) remaining (\d+)(?: worst (\d+) at (\d+) (\d+) ([01]))?(?: elapsed \S+)?',row)
        check(match is not None,row)
        num,v,h,left,w,x,y,u=map(int,match.groups('0'))
        check(num+left==count and h<2**64 and bool(num)==bool(v) and v*303964<n*10**18)
        if left:check(w*303964>=n*10**18 and x<=y<K*d and (x<y or u==1))
        else:check(w==0)
        visits+=count;leaves+=num;peak=max(peak,Q(v,n*10**12))
        count=4*left;d*=2;n=min(32768,2*n)
    check(next(lines)==f'PASS triangles {visits} leaves {leaves}')
    check(4*leaves==3*visits+first)
    return visits,leaves,peak

def old():
    r=get('input/records.txt','4a2423da55d9b4d40ed476c5b1923eaa29a16d5b9901dbfad313ab6080e99961')
    lines=iter(r.splitlines()); vals=[]
    for i in range(32):
        check(next(lines)==f'part {i} of 32')
        check(next(lines)=='mass 4015621468/2560000000')
        first=sum((2*j+1)*20**2 for j in range(i,K,32))
        vals.append(stages(lines,first,20,2240,640))
    check(next(lines,None) is None)
    peak=max(x[2] for x in vals)
    check(peak==Q(1842323432599,560000000000))
    print('published transcripts, 32 sectors:',sum(x[0] for x in vals),sum(x[1] for x in vals),peak)
    return peak

def run(case,H,t,transcript):
    lines=iter(transcript.splitlines())
    d,n,maxd,cut,_=cases[case]
    check(next(lines)==f'cut {cut}')
    check(next(lines)==f'mass {sum(H)}/{M}')
    first=count(t,d,cut)
    visits,leaves,peak=stages(lines,first,d,n,maxd)
    check(next(lines,None) is None)
    print('local initial, visits, leaves, peak',first,visits,leaves,peak)
    q=max(old(),peak)
    def at(x,m):
        return sum(Q((-1)**i,(2*i+1)*x**(2*i+1)) for i in range(m))
    pi=16*at(5,18)-4*at(239,7)
    slack=1-3*G**2*q/pi**2
    check(slack>3*Q(1,10**11))
    mass=G*sum(H)/M
    print('angular slack exceeds',Q(int(slack*10**15),10**15))
    print('mass',mass,'gain',mass-Q(1568603294,10**9))
    with localcontext() as ctx:
        ctx.prec=36
        print('mass decimal',Decimal(mass.numerator)/mass.denominator)
        pi0=Q('3.14159265358')
        common=1-3*Gplus**2*Q(10**6,303964)/pi0**2
        check(pi0<pi and q<Q(10**6,303964) and common>3*Q(1,10**11),'final scaling')
        print('final common angular slack >',Q(int(common*10**16),10**16))
        final=Gplus*sum(H)/M
        print('final mass',final,'decimal',Decimal(final.numerator)/final.denominator)
        print('final gain over 1.568603294',final-Q(1568603294,10**9))
        if case=='r2040000_500': check(final>Q('1.5686218337'),'claim')
        else: check(final>Q('1.5686042711'),'pilot claim')
    print('PASS')
if __name__=='__main__':
    os.chdir(Path(__file__).resolve().parent)
    parser=argparse.ArgumentParser()
    parser.add_argument('--case',choices=cases,default='r2040000_500')
    parser.add_argument('--replay',action='store_true')
    parser.add_argument('--prepare',action='store_true')
    parser.add_argument('--threads',type=int,default=8)
    args=parser.parse_args()
    case=args.case
    H,t=make(case)
    linecheck(H)
    if args.prepare:
        old()
        print('initial',count(t,cases[case][0],cases[case][3]))
        sys.exit()
    log=Path(case+'.log').read_text(encoding='utf-8-sig')
    run(case,H,t,log)
    if args.replay:
        subprocess.run([sys.executable,'-B','make_local.py'],check=True)
        subprocess.run([os.environ.get('CXX','g++'),'-std=c++20','-O3','-ftrapv','-pthread','local.cpp','-o','local'],check=True)
        cmd=['./local',case+'.dat',str(args.threads),*map(str,cases[case][:4]),'0']
        fresh=subprocess.run(cmd,text=True,stdout=subprocess.PIPE,check=True).stdout
        print(fresh)
        run(case,H,t,fresh)
        check(re.sub(' elapsed [^\\n]+','',fresh)==re.sub(' elapsed [^\\n]+','',log),'transcript mismatch')
