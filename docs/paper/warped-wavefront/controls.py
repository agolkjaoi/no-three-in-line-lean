"""Small analytic and exact-rational controls for the angular enclosure."""
from fractions import Fraction as F
from random import Random

import numpy as np
from enclose import P, compute, jump_entries


def check(record, heights, clock, threads):
    rng = Random(749013)
    n, bins = 256, 2048
    for _ in range(4000):
        k, negative = rng.randrange(n), rng.randrange(2)
        x = rng.randrange(P//2)
        X = rng.randrange(x+1,P//2+1)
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
    print("Rational ramp controls, analytic corner and recorded root samples passed.")
