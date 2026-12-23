"""A second line test. Integrate one primitive line at a time on the final grid."""
from fractions import Fraction as F
from math import gcd
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def read(path):
    return list(map(int, path.read_text().split()))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def density():
    raw = read(ROOT.parent / "layered-15716/base/r2040000_500.dat")
    delta = read(ROOT / "delta.dat")
    k = raw[0]
    require(k == 160 and len(delta) == k*k and len(raw) == 1+k*k+(k+1)**2, "grid size")
    t = raw[1+k*k:]
    gamma = F(25097652704, 25097634175)
    r, s = F(10000024, 10000000), F(1000475, 1000000)
    scale = 10**18 * gamma.denominator
    field = []
    additions = 0
    for i in range(k):
        row = []
        for j in range(k):
            h = raw[1+i*k+j]
            d = delta[i*k+j]
            g = r*(s*gamma*h+d)/100000
            if i == j == 45:
                g -= F(192, 10000)
            if h and 52 <= i <= 153 and 52 <= j <= 153 and all(
                    t[(i+x)*(k+1)+j+y] >= 1250000 for x in (0, 1) for y in (0, 1)):
                additions += 1
                g += F(387, 10000000)
            scaled = g*scale
            require(scaled.denominator == 1 and scaled >= 0, "inexact cell")
            row.append(int(scaled))
        field.append(row)
    require(additions == 9880, "addition region")
    require(field == [list(x) for x in zip(*field)], "transposition")
    num = sum(map(sum, field))
    require(F(num, scale*k*k) == F(78918708737397328780067521481,
                                   50195268350000000000000000000), "mass")
    print("Mass", F(num, scale*k*k))
    return field, scale


def main():
    table, scale = density()
    k = len(table)
    peak = F(max(map(sum, table)), k*scale)
    print("Axis maximum", peak)
    for b in range(1, 5):
        best = 0
        for a in range(-b, b+1):
            if not a or gcd(a, b) != 1:
                continue
            # Along column i, bY ranges between a*i+c and a*(i+1)+c.
            # Its span is at most b, so at most two open rows contribute.
            for c in range(-k*max(0, a), k*(b-min(0, a))+1):
                total = 0
                for i, row in enumerate(table):
                    low = a*i+c+min(0, a)
                    high = low+abs(a)
                    if high <= 0 or low >= k*b:
                        continue
                    j = low//b
                    left = min(high, (j+1)*b) - low
                    if j >= 0:
                        total += left*row[j]
                    if left < abs(a) and j+1 < k:
                        total += (abs(a)-left)*row[j+1]
                load = F(total, abs(a)*b*k*scale)
                if load > best:
                    best, at = load, (a, b, c)
        print("Non-axial height", b, "maximum", best, "at", at)
        peak = max(peak, best)
    tail = F(max(map(max, table)), 5*scale)
    print("Height >= 5 upper bound", tail)
    require(tail < peak < F(1999999502, 1000000000), "capacity")
    print("PASS maximum", peak, "slack", 2-peak)


if __name__ == "__main__":
    main()
