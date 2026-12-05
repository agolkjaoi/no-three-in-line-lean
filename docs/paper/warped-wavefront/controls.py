"""Small analytic and exact-rational controls for the angular enclosure."""
from fractions import Fraction as F
from functools import lru_cache
from math import isqrt
from random import Random

import numpy as np
from clock_geometry import Q, upper_time
from enclose import P, compute, jump_entries, sliced_edges


def check_clock_and_polygons(heights, phi, rng):
    size = len(phi) - 1
    width = Q // size

    def correction(x, y):
        i, j = min(size-1,x//width), min(size-1,y//width)
        a, b = x-i*width, y-j*width
        common = min(a,b)
        value = ((width-max(a,b))*int(phi[i,j]) + (a-common)*int(phi[i+1,j])
                 + (b-common)*int(phi[i,j+1]) + common*int(phi[i+1,j+1]))
        return F(value*Q,width*10**6)

    for _ in range(120):
        x, y = rng.randrange(Q), rng.randrange(Q)
        X, Y = min(Q,x+rng.randrange(1,width)), min(Q,y+rng.randrange(1,width))
        bound = upper_time(phi,x,y,X,Y)
        for u, v in [(x,y),(X,Y),(x,Y),(X,y),(rng.randint(x,X),rng.randint(y,Y))]:
            gap = F(int(bound))-correction(u,v)
            squared = gap**2-Q*(u+v)
            assert gap>=0 and squared>=0 and squared**2>=4*Q**2*u*v

    @lru_cache(maxsize=None)
    def node(x, y):
        u, v = x*(Q//P), y*(Q//P)
        return isqrt(u*Q)+isqrt(v*Q)+correction(u,v)//1

    checked = 0
    for time in [Q//2, Q, 13*Q//10, 17*Q//10]:
        edges = sliced_edges(heights,phi,time,2,node)
        for _ in range(800):
            x, y = rng.randrange(1,P), rng.randrange(1,P)
            if x%(P//80)==0 or y%(P//80)==0 or node(x,y)+3>time:
                continue
            height = sum(h for l,a,r,b,h in edges
                         if l<=x<r and (y-a)*(r-l)>=(b-a)*(x-l))
            assert height >= heights[20*x//P,20*y//P]
            checked += 1
    assert checked > 0


def check(record, heights, clock, threads):
    rng = Random(749013)
    check_clock_and_polygons(heights,clock,rng)
    n, bins = 256, 2048
    for _ in range(4000):
        k, negative = rng.randrange(n), rng.randrange(2)
        half = rng.randrange(2)*(P//2)
        x = rng.randrange(half,half+P//2)
        X = rng.randrange(x+1,half+P//2+1)
        y, Y = rng.randrange(P), rng.randrange(P)
        weight = rng.randrange(-55000,55001)
        first, full, intercept, rate, total = jump_entries(x,y,X,Y,weight,k,n,bins,negative)
        if negative:
            y, Y, weight = P-y, P-Y, -weight
        slope = F(4*k+rng.randrange(5), 4*n)
        a, b = y-slope*(x-P//2), Y-slope*(X-P//2)
        line = a + F(rng.randrange(1001),1000)*(b-a)
        z = int(((line/P+F(1,2))*bins)//1)
        if not 0<=z<=2*bins:
            continue
        low, high = min(a,b), max(a,b)
        fraction = max(0,min(1,(line-low)/(high-low))) if low<high else 1
        value = weight*(X-x)*fraction
        bound = 0 if z<first else (intercept+rate*z if z<full else total)
        assert value<=bound
    constant = np.full((20,20),13000,np.int64)
    zeros = np.zeros((11,11),np.int64)
    corner = np.array([128**2-1],np.int64)
    scores = compute(constant, zeros, corner, 128, 128, 1024, 256, 1, threads)
    # For a constant density at (1,1) and the unwarped clock, both positive
    # charts have unit chord length and the negative charts vanish.
    assert F(int(scores[0]),128*10**10) >= 2*F(13,10)**2
    for level in record["stages"]:
        ids = np.array(level["sample_ids"],np.int64)
        sample = compute(heights,clock,ids,level["root_grid"],level["angles"],
                         level["intercepts"],level["time_divisions"],level["triangle_depth"],threads)
        assert sample.tolist()==level["sample_scores"]
    print("Clock boxes, polygon donors, rational ramps, analytic corner and recorded root samples passed.")
