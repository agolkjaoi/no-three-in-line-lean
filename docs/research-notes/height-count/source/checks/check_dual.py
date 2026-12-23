"""Exact dual bound for the cubic line integral under the two axis caps.

The inputs are the integer coefficients of two polynomials.  The verification
uses only Python's standard library and integer or rational arithmetic.
"""
from fractions import Fraction as F
from math import comb, isqrt, lcm
from pathlib import Path


def chebyshev(d, a, b):
    """T_j(a*x+b), ascending powers of x, 0 <= j <= d."""
    out = [[1] + [0]*d, [b,a] + [0]*(d-1)]
    for j in range(2, d+1):
        row = out[-1]
        out.append([2*b*row[i] + (2*a*row[i-1] if i else 0) - out[-2][i]
                    for i in range(d+1)])
    return out[:d+1]


def transpose(A):
    return list(zip(*A))


def matmul(A, B):
    Bt = transpose(B)
    assert len(A[0]) == len(B)
    return [[sum(x*y for x,y in zip(row,col)) for col in Bt] for row in A]


def polynomial(P):
    # Return the monomial coefficients of scale * C(r,q).
    a, k = len(P)-1, len(P[0])-1
    R, Q = chebyshev(a, 2, -1), chebyshev(2*k, 1, 0)[::2]
    return matmul(matmul(transpose(R), P), Q)


def average(V):
    # Compute P(X,Y) in the even Chebyshev basis, with the original scale
    # and an additional common denominator.  First use the monomial basis.
    k = (len(V[0])-1)//2
    L = lcm(*range(1, len(V)+2*k+1))
    R = [[0]*(k+1) for _ in range(k+1)]
    for z in range(k+1):
        for i in range(z+1):
            j = z-i
            # Integrate V[l,2z] r^l (1-r/2)^(2i) (r/2)^(2j).
            w = sum(V[l][2*z] * sum((-1)**t * comb(2*i,t)
                                    * 2**(2*k-t-2*j) * (L//(l+t+2*j+1))
                                    for t in range(2*i+1))
                    for l in range(len(V)))
            v = comb(2*z, 2*j) * w
            R[i][j] += v
            R[j][i] += v
    # X^(2i) in T_{2j}(X), with the common denominator 2^(2k).
    B = [[(1+(j>0))*comb(2*i,i-j)*2**(2*k-2*i) if i>=j else 0
          for j in range(k+1)] for i in range(k+1)]
    U = matmul(matmul(transpose(B), R), B)
    assert U == [list(row) for row in transpose(U)]
    return U, L*2**(6*k+1)


def bernstein(n):
    # Matrix converting coefficients in powers to Bernstein coefficients.
    D = lcm(*(comb(n,j) for j in range(n+1)))
    return [[comb(i,j)*(D//comb(n,j)) for j in range(n+1)]
            for i in range(n+1)], D


def split(row, n):
    # Upper bounds on Bernstein coefficients on 2^n equal subintervals.
    if n == 0:
        return [row]
    a, b = [row[0]], [row[-1]]
    while len(row) > 1:
        row = [(x+y+1)//2 for x,y in zip(row,row[1:])]
        a.append(row[0])
        b.append(row[-1])
    return split(a,n-1) + split(b[::-1],n-1)


def ceildiv(n, d):
    return -(-n//d)


def cubic_penalty(V, scale, r, q):
    # Tensor Bernstein coefficients on [0,1]^2. Round upwards to 1/scale.
    T, B = bernstein(len(V)-1)
    U, D = bernstein(len(V[0])-1)
    R = matmul(matmul(T, V), transpose(U))
    E = [[ceildiv(z,B*D) for z in row] for row in R]
    S = 0
    # Subdivide q, then r. Jensen's inequality is used on each small box.
    for rows in zip(*(split(row,q) for row in E)):
        for column in zip(*rows):
            for poly in split(column,r):
                for x in poly:
                    if x > 0:
                        S += x * (isqrt(x*scale)+1)
    return F(S,scale**2 * 2**(r+q) * len(E) * len(E[0]))


def axis_penalty(U, D, scale, m, depth):
    # Effective m after subtracting all mixed terms, and the integral of A.
    k = len(U)-1
    mixed = sum(abs(z) for row in U[1:] for z in row[1:])
    B = [-2*z for z in U[0]]
    B[0] = m*D-U[0][0]
    V = matmul([B], chebyshev(2*k,1,0)[::2])[0]
    Z, E = bernstein(2*k)
    H = [ceildiv(sum(a*b for a,b in zip(row,V)), 2*D*E) for row in Z]
    A = sum(max(0,z) for block in split(H,depth) for z in block)
    return F(m*D-mixed,D*scale), F(A,scale*2**depth*len(H))


def certificate(fn, r=6, q=7, depth=10):
    with open(fn, encoding="ascii") as f:
        scale, m = map(int, next(f).split())
        rows = [list(map(int,line.split())) for line in f if line.strip()]
    assert scale > 0 and len(set(map(len,rows))) == 1
    V = polynomial(rows)
    U, D = average(V)
    M, A = axis_penalty(U, D, scale, m, depth)
    S = cubic_penalty(V, scale, r, q)
    return M, A, S


def pi_squared_upper():
    def series(d, n):
        return sum(F((-1)**k,(2*k+1)*d**(2*k+1)) for k in range(n+1))
    # Machin formula, alternating sums with the required parity.
    p = 16*series(5,10) - 4*series(239,3)
    bound = F("9.869604402")
    assert 0 < p and p*p < bound
    return bound


def lower(M, A, S, c):
    U = 2*c*c*((3*M-2*S)*c-12*A)
    return max(F(0), U/pi_squared_upper())


