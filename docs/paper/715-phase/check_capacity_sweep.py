"""Independent terminal capacity check by sweeping projected rectangle corners."""
from collections import defaultdict
from fractions import Fraction
import json
from math import gcd
from pathlib import Path


def maximum_chord(field, dx, dy):
    """Unnormalised major-coordinate chord in coarse grid coordinates."""
    if dy == 0:
        return max(sum(field[x][y] for x in range(16)) for y in range(16))
    if dx == 0:
        return max(sum(column) for column in field)
    slopes = defaultdict(int)
    a, b = abs(dx), abs(dy)
    for x in range(16):
        for y in range(16):
            weight = field[x][y]
            if not weight:
                continue
            # K = dx*y - dy*x. Each rectangle contributes a trapezoid in K.
            first = dx*y - dy*x + min(0, dx) + min(0, -dy)
            slopes[first] += weight
            slopes[first+a] -= weight
            slopes[first+b] -= weight
            slopes[first+a+b] += weight
    previous = min(slopes)
    slope = value = best = 0
    for knot, jump in sorted(slopes.items()):
        value += (knot-previous)*slope
        assert value >= 0
        best = max(best, value)
        slope += jump
        previous = knot
    assert slope == value == 0
    return Fraction(best, min(a, b))


def main():
    base = Path(__file__).resolve().parent
    result = json.loads((base/'result.json').read_text())
    weights = list(map(int, (base/'field_units.txt').read_text().split()))
    scale = Fraction(result['factor'])*Fraction(249, 250*10**8)
    pair_fields = {
        (r, s): [[weights[256*r+16*x+y]+weights[256*s+16*x+y]
                  for y in range(16)] for x in range(16)]
        for r in range(4) for s in range(r+1, 4)
    }
    maxima = [Fraction(0), Fraction(0)]
    row_count = 0
    for dx in range(8):
        for dy in range(-7, 8):
            if (dx == 0 and dy <= 0) or gcd(dx, abs(dy)) != 1:
                continue
            h = max(dx, abs(dy))
            shift = (dx % 2) + 2*(dy % 2)
            for (r, s), field in pair_fields.items():
                if r ^ s != shift:
                    continue
                cap = scale*maximum_chord(field, dx, dy)/(32*h)
                maxima[h > 3] = max(maxima[h > 3], cap)
                row_count += 1
    tail = scale * max(max(map(max, field)) for field in pair_fields.values()) / 16
    assert row_count == 144 and len(pair_fields) == 6
    for key, cap in zip(('heavy_capacity_upper', 'ordinary_capacity_upper', 'tail_upper'), [*maxima, tail]):
        assert cap == Fraction(result[key])
        print(key, cap)
    print('All 144 finite rows and six tail pairs checked.')


if __name__ == '__main__':
    main()
