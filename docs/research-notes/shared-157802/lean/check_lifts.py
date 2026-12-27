"""Exact spot checks for MeshLift and LabelCRT. Run python -E -B -S check_lifts.py.

The left side uses one CRT polynomial and the original joint site offsets
at zero slope. The right side uses a signed pivot tick, a common carry
and just the predecessor-prime form at the displacement. These are
finite arithmetic tests, with no claims about asymptotics or the table.
"""
from fractions import Fraction
from itertools import product

B, M = 2001, 11
G, P = B*M, 3*5
STEPS = ((2, -1), (3, 1), (4, -3), (5, 2), (2, 3), (-2, 1))
# Pivot label, predecessor label, pivot prime, predecessor prime.
ROLES = ((9, 1, 5, 3), (1, 9, 3, 5), (1, 1, 3, 3), (9, 9, 5, 5))


def evaluate(form, point):
    a, b, c = form
    x, y = point
    return a*x*x + b*x*y + c*y*y


def forms(p):
    nonzero = [v for v in product(range(p), repeat=2) if v != (0, 0)]
    return [f for f in product(range(p), repeat=3)
            if all(evaluate(f, v) % p for v in nonzero)]


def crt(f3, f5):
    # Search the fifteen residues independently for each coefficient.
    return tuple(next(k for k in range(P) if k % 3 == a and k % 5 == b)
                 for a, b in zip(f3, f5))


def joint_lift(label, t):
    # Find the global lift by exhaustive search, independently of fixed_shift.
    j = next(j for j in range(M) if (P*j + label*t) % M == 0)
    return B*P*j - M*label**2


def joint_offset(lift, polynomial, point):
    # Label.site.offset in the joint period, before any projection.
    return (lift - G*evaluate(polynomial, point)) % (G*P)


def fixed_shift(p, c, x, u, z, t, b, i):
    # Both predecessors carry x. The carry is independent of every form,
    # and of both the line origin and the displacement.
    j = ((c-x)*t*pow(p, -1, M)) % M
    fixed = (b-i)*(u + M*(c*c-x*x) + B*p*j)
    phase = M*(b-i)*(c*c-x*x) + (b-i)*z + B*(b-i)*(c-x)*t
    carry, remainder = divmod(fixed-phase, G)
    assert remainder == 0
    return phase, carry


def direct_kernel(n, r, s, w):
    count = sum((x-y-w) % n == 0 for x in range(-r, r) for y in range(-s, s))
    return Fraction(n*count, 4*r*s)


def fiber_kernel(n, r, s, w):
    # Count possible first ticks by division rather than scanning pairs.
    count = sum((r-1-w-y)//n - (-r-1-w-y)//n for y in range(-s, s))
    return Fraction(n*count, 4*r*s)


def run():
    if not __debug__:
        raise RuntimeError("Assertions must be enabled")
    fs, gs = forms(3), forms(5)
    assert (len(fs), len(gs)) == (6, 40)
    draws = [(crt(f, g), {3: f, 5: g}) for f, g in product(fs, gs)]
    cases = kernels = nonzero = wrong_sign = lost_carry = 0
    signs = set()
    for c, x, p0, p in ROLES:
        period = G*p
        radius = B*p0
        for t, (b, i) in product(range(M), STEPS):
            pivot_lift, other_lift = joint_lift(c, t), joint_lift(x, t)
            for z, k in ((-radius, 0), (-1, 1), (0, 0), (radius-1, P//p0-1)):
                u = (z + G*p0*k) % (G*P)
                assert (u+radius) % (G*p0) - radius == z
                phase, carry = fixed_shift(p, c, x, u, z, t, b, i)
                signs.add((carry > 0) - (carry < 0))
                for m, (poly, local) in enumerate(draws):
                    # Cover a nonzero direction, a vanishing reduction,
                    # and mixed signs of the two Cartesian coordinates.
                    origin = (m % 7 + 11, m % 5 + 7)
                    dx, dy = ((2, -1), (p, 0), (-1, 3))[m % 3]
                    point = lambda h: (origin[0]+h*dx, origin[1]+h*dy)
                    pivot = joint_offset(pivot_lift, poly, origin)
                    left = (u - pivot + joint_offset(other_lift, poly, point(i))) % period
                    right = (u - pivot + joint_offset(other_lift, poly, point(b))) % period
                    raw = b*left - i*right
                    q = evaluate(local[p], (dx, dy)) % p
                    change = i*b*(b-i)*q
                    lifted = phase + G*(carry+change)
                    assert (raw-lifted) % period == 0, (b, i, c, x, p, t, u, poly)
                    cases += 1
                    wrong_sign += (raw-(lifted-2*G*change)) % period != 0
                    lost_carry += (raw-(lifted-G*carry)) % period != 0
                    if m % 29 == 0:
                        value = direct_kernel(period, 7, 5, raw)
                        assert value == fiber_kernel(period, 7, 5, lifted)
                        kernels += 1
                        nonzero += value > 0
    assert signs == {-1, 0, 1} and wrong_sign and lost_carry and 0 < nonzero < kernels
    print(f"PASS {len(draws)} CRT form pairs, {cases} lift identities")
    print(f"PASS {kernels} exact kernel comparisons ({nonzero} positive)")
    print(f"Detected reversed quadratic sign in {wrong_sign} cases and omitted carry in {lost_carry}")


if __name__ == "__main__":
    run()
