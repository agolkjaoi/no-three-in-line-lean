"""Integer bounds on the square-root clock and its triangular correction."""
import math
from numba import njit

Q = 20 * 2**20
PHI = 10**6


@njit(cache=True)
def isqrt(n):
    """Use a rounded floating-point start and correct to the exact integer square root."""
    r = int(math.sqrt(n))
    while r * r > n:
        r -= 1
    while (r + 1) * (r + 1) <= n:
        r += 1
    return r


@njit(cache=True)
def numerator(phi, x, y):
    """Return Q times the nodal interpolation in units of one millionth."""
    k = len(phi) - 1
    i = min(k - 1, k * x // Q)
    j = min(k - 1, k * y // Q)
    a = k * x - i * Q
    b = k * y - j * Q
    if a >= b:
        return (Q - a) * phi[i, j] + (a - b) * phi[i + 1, j] + b * phi[i + 1, j + 1]
    return (Q - b) * phi[i, j] + (b - a) * phi[i, j + 1] + a * phi[i + 1, j + 1]


@njit(cache=True)
def clock_value(phi, x, y, upper):
    """Enclose the clock at one integer vertex in units of 1/Q."""
    a = isqrt(x * Q)
    b = isqrt(y * Q)
    v = numerator(phi, x, y)
    if upper:
        return a + (a * a < x * Q) + b + (b * b < y * Q) - -v // PHI
    return a + b + v // PHI


@njit(cache=True)
def bound_time(phi, l, r, a, b, upper):
    """Enclose the clock on a rectangle inside one macro square. Include its intersections with the diagonal."""
    k = len(phi) - 1
    h = Q // k
    I = min(k - 1, l // h)
    J = min(k - 1, a // h)
    delta = (J - I) * h
    v0 = numerator(phi, l, a)
    v1 = numerator(phi, r, a)
    v2 = numerator(phi, l, b)
    v3 = numerator(phi, r, b)
    lo = min(v0, v1, v2, v3)
    hi = max(v0, v1, v2, v3)
    for (x, y) in [(l, l + delta), (r, r + delta), (a - delta, a), (b - delta, b)]:
        if l <= x <= r and a <= y <= b:
            z = numerator(phi, x, y)
            lo = min(lo, z)
            hi = max(hi, z)
    if upper:
        s = isqrt(r * Q)
        t = isqrt(b * Q)
        return s + (s * s < r * Q) + t + (t * t < b * Q) - -hi // PHI
    return isqrt(l * Q) + isqrt(a * Q) + lo // PHI


@njit(cache=True)
def upper_time(phi, x, y, X, Y):
    """Split the root rectangle across macro squares before taking its clock upper bound."""
    k = len(phi) - 1
    w = Q // k
    best = -10 * Q
    for i in range(min(k - 1, x // w), min(k - 1, X // w) + 1):
        for j in range(min(k - 1, y // w), min(k - 1, Y // w) + 1):
            l = max(x, i * w)
            r = min(X, (i + 1) * w)
            a = max(y, j * w)
            b = min(Y, (j + 1) * w)
            if l == r and x != X or (a == b and y != Y):
                continue
            best = max(best, bound_time(phi, l, r, a, b, True))
    return best
