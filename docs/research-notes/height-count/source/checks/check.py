"""Numerical corollaries only. From this folder: python3 -B -S check.py"""
from fractions import Fraction as F
from pathlib import Path
from tempfile import TemporaryDirectory
from subprocess import run
from primal import bound
from check_dual import certificate,lower
import os
if not __debug__:raise ValueError('Do not disable assertions.')
base=Path(__file__).resolve().parent
def grid(name):
    with TemporaryDirectory() as tmp:
        run([os.getenv('CXX','g++'),'-std=c++17','-O3','-fsanitize=signed-integer-overflow',
             '-fno-sanitize-recover=all',str(base/'chords.cpp'),'-o',tmp+'/chords'],check=True)
        cwd=os.getcwd()
        try:
            os.chdir(tmp)
            return bound(str(base/name))
        finally:
            os.chdir(cwd)
def dual(name,c):
    t=certificate(base/name)
    low=lower(*t,c)
    m,a,h=t
    print(name,"1e-12 M floor, A_0 ceiling, H ceiling, J floor",
          m*10**12//1,-(-a*10**12//1),-(-h*10**12//1),low*10**12//1,flush=True)
    return low
def main():
    c=F('1.6')
    m,t=grid('pr1.60001.dat')
    b,w=grid('pr1.645.dat')
    u=F('1.129120')
    j=F('1.128959')
    d=F('1.644999')
    U=F('1.233680')
    assert m>c and t*(c/m)**3<u
    assert b>d and w<U
    assert dual('dual_160.dat',c)>j
    s=F('2.25873')
    assert 27*j>8*U and 27*j*j*U<(3*j+s*(d-c))**3
    alpha=F('.30686')
    assert alpha*(1+s)<1
    assert c-alpha*u==F('1.2535182368') and c-alpha*j==F('1.25356764126')
    d0=F('1.171617')
    assert d0+dual('dual_low.dat',d0)>c
    print('PASS. Numerical corollaries only.')
if __name__=='__main__':main()
