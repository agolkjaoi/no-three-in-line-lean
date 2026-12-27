"""Check the three-term lower bound, angular slack and quadratic rule.

Run with python -E -B -S test_three.py. All arithmetic is exact. The angular
implication assumes the geometric bounds for the cushioned coefficients.
"""

from fractions import Fraction as F
from math import comb


K = 10**9
Q0 = F(314159265358979, 10**14)**2 / 6
Q1 = F(164493406, 10**8)


# Integer polynomials in ascending order of degree.
def add(*terms):
    result = [0] * max(map(len, terms))
    for term in terms:
        for i, a in enumerate(term):
            result[i] += a
    return result


def mul(*terms):
    result = [1]
    for term in terms:
        product = [0] * (len(result) + len(term) - 1)
        for i, a in enumerate(result):
            for j, b in enumerate(term):
                product[i+j] += a*b
        result = product
    return result


def shift(p):
    """Coefficients of p(k+1) by binomial expansion."""
    return [sum(p[j] * comb(j, i) for j in range(i, len(p)))
            for i in range(len(p))]


def evaluate(p, k):
    return sum(a * k**i for i, a in enumerate(p))


def three_terms():
    # P = 21k^4 + 35k^2 + 4, D = k^2 P. Write R = N/(30D) for
    # R(k) = 1/k + 1/(2k^2) + (105k^2+154)/(30k P(k)).
    P = [4, 0, 35, 0, 21]
    D = mul([0, 0, 1], P)
    N = add(mul([15, 30], P), [0, 154, 0, 105])

    # Clear 30 D(k) D(k+1) in 1/k^2 - R(k) + R(k+1).
    # Hence the difference is 120/(D(k)D(k+1)) > 0 for every k >= 1.
    poly = add(mul([30], P, shift(D)), mul([-1], N, shift(D)), mul(shift(N), D))
    assert poly[0] == 3600 and not any(poly[1:])

    def R(k):
        return F(evaluate(N, k), 30 * evaluate(D, k))

    # Sum the inequality from k=4 to K, then bound the last endpoint.
    start = sum(F(1, k*k) for k in range(1, 4)) + R(4)
    assert start == F(1172509, 712800)
    assert 0 < R(K+1) < F(1, K)
    gap = start - F(1, K) - Q1
    assert gap == F(1649, 891000000000) > 0
    print("Polynomial identity verified. S_K exceeds Q1 by more than", gap)


def angular_slack():
    cushion = F(1, 10**8)
    gamma = F(1, 2*10**9)
    alpha_min = F(1, 8)
    assert 1 - F(872520289284, 10**12) >= alpha_min
    # beta + cushion >= (1+cushion)*beta for 0 <= beta <= 1.
    # The remaining slack is increasing in alpha, so test its left endpoint.
    gain = 1 - Q0 / ((1+cushion) * Q1)
    assert gain > 0 and alpha_min * gain > gamma
    assert 2*Q0*alpha_min / (1+cushion) < 2*Q1*(alpha_min-gamma)
    print("Cushioned angular bound implies gamma =", gamma, "for alpha >= 1/8")


def quadrature():
    # An affine change of variable carries these moments to every slope bin.
    rule = [(F(1, 4), F(4, 7)), (F(5, 6), F(3, 7))]
    assert all(0 < x < 1 and w > 0 for x, w in rule)
    for degree in range(3):
        assert sum(w*x**degree for x, w in rule) == F(1, degree+1)
    print("Two interior nodes integrate degrees 0, 1 and 2 exactly.")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Assertions are required.")
    three_terms()
    angular_slack()
    quadrature()
