"""Rational bounds for the two-width square in shared_ja.md, section 8."""
from fractions import Fraction as F


def inverse_tan(x):
    # Each pair of consecutive partial sums brackets arctan(x), 0<x<1.
    z = sum((-1)**j * x**(2*j+1)/(2*j+1) for j in range(12))
    return z, z + x**25/25


a0, a1 = inverse_tan(F(1, 5))
b0, b1 = inverse_tan(F(1, 239))
pi0, pi1 = 16*a0 - 4*b1, 16*a1 - 4*b0
c = F('1.2983')
q0, q1 = 6*c*c/(pi1*pi1), 6*c*c/(pi0*pi0)
u, t = F('.48'), F('.441')
a, b = F('.354'), F('.303')
eps = F('0.000001')


def chord(x):
    # F(x)=x+(1-x)log(1-x). The omitted tail has absolute value <=x^41/41.
    upper = x-(1-x)*sum(x**j/j for j in range(1, 41))
    return upper - x**41/41, upper


fu0, fu1 = chord(u)
ft0, ft1 = chord(t)
first = 2*a + q1*(1-a)*t
second = a+b + q1*(1-b)*u
last = 2*eps + q1*(1-(b*fu0 + (a-b)*ft0)/2)
assert first < F('.99993')
assert second < F('.99983')
assert last < F('.99996')
assert c < 2

A = F('1.00050')
D0 = (A-q1*u)/(2-q1*u)
D1 = (A-q0*u)/(2-q0*u)
lip = (2-A)*q1*u/(2-q1*u)**2
assert D0 > F(1, 3)
assert lip < 2*D0/3
equal = q0*(1-D1*fu1/2-eps)
small = q0*(1-fu1/6-eps)
assert equal > A
assert small > F('1.00080')
for label, value in [('first upper', first), ('second upper', second),
                     ('last upper', last), ('equal lower', equal),
                     ('small lower', small)]:
    print(label, '%.12f' % float(value))
print('PASS')
