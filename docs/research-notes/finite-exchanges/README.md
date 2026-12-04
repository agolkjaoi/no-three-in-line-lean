# Finite grids above 1.522 points per unit of side length

On the integer grids of side **40,037**, **44,453** and **48,149**, each of the point sets below has more than $1.522n$ points and no three collinear. For each grid there is also a family of small exchanges that reaches the same threshold. Any subset of a family can be applied. These finite results capture a candidate route to an asymptotic bound. The current manuscript claim for all sufficiently large grids is $1.51206n$. This research note and its software were prepared with AI assistance and are unrefereed. [Asymptotic corollary](../../paper/715-corollary/README.md)

| Side $n$ | Moves needed for $1.522n$ | Independent moves | Points from these moves | Largest set verified here |
| ---: | ---: | ---: | ---: | ---: |
| 40,037 | 445 | [478](data/moves-40037.json) | 61,004 | [61,104 points](data/points-40037.csv.gz) |
| 44,453 | 493 | [493](data/moves-44453.json) | 67,658 | [67,688 points](data/points-44453.csv.gz) |
| 48,149 | 534 | [568](data/moves-48149.json) | 73,352 | [73,374 points](data/points-48149.csv.gz) |

## The starting set and the three moves

Write $n=4p+1$, with $p$ prime and $p\equiv1\pmod{12}$. Use the square ring $R(k)$ of Kamenetsky in its standard orientation, taking its $6(p-1)$ ring points. In the coordinates $0\le x,y\le4p$, form the lifts $x=u+ip$, $y=v+jp$ with $uv=k\bmod p$, $1\le u,v<p$ and $0\le i,j<4$. Omit the middle four tiles. Keep a point when the parity of $x+y$ is even for a square $u$ modulo $p$, and odd otherwise. The first levels $k$ on the three boards are respectively 7, 5 and 2. [D. Kamenetsky, *A super-polylogarithmic excess in the no-three-in-line problem*, §2](https://arxiv.org/html/2612.02903v1#S2)

A pair consists of $(x,y)$ and $(4p-x,4p-y)$. Each move deletes $d$ old pairs and adds $d+1$ new ones, with $d=0,1,2$. Distinct moves have disjoint deletions and additions. In the tightest example, $n=44{,}453$, the three kinds occur 200, 178 and 115 times, giving exactly the 493 moves required. On the largest board the family gives 73,352 points. Combining two other legal configurations gave the separately downloadable 73,374-point set, or $1.5238945772\ldots n$ points. It removes 435 pairs from the ring and adds 1,014 pairs in the central open square; their products $xy\bmod p$ take 905 values. This board used the first prime at least 12,000 congruent to 1 modulo 12, and the least positive quadratic nonresidue.

To see why a certificate covers **every subset** of the moves, classify a potential triple by how many of its points are new. The old ring and the full set of new points are each checked for collinearity. If a new point is on a line through two old points, its own move must delete at least one of those old points. If two new points share a line with an old point, at least one of their moves must delete that old point. These conditions exclude every triple whenever the moves that introduce its new points are applied.

The ring plus $m$ independent moves gives $6(p-1)+2m$ points, so $m\ge\lceil0.044p+3.761\rceil$ suffices on that board. To transfer this approach to all sufficiently large sides, it would suffice to find $(0.044+\eta)p$ such moves for some fixed $\eta>0$ on a sequence of eligible primes with successive ratios tending to one. Embedding each configuration into the intervening larger grids would then absorb the gaps. Establishing this uniform supply of compatible moves remains open.

## What two unmodified rings can supply

For each entry in the table, we allowed every point from $R(k)\cup R(\ell)$, including arbitrary asymmetric selections. The exact maximum equals the size of **one** ring. Each linked certificate covers the stated pair of levels separately.

| $p$ | $k$ | Second levels $\ell$ | Exact maximum for each union |
| ---: | ---: | --- | ---: |
| 10,009 | 7 | [10,002](data/cover-10009-10002.csv.gz), [11](data/cover-10009-11.csv.gz), [28](data/cover-10009-28.csv.gz) | 60,048 |
| 11,113 | 5 | [11,108](data/cover-11113-11108.csv.gz), [10](data/cover-11113-10.csv.gz), [20](data/cover-11113-20.csv.gz) | 66,672 |
| 12,037 | 2 | [12,035](data/cover-12037-12035.csv.gz), [5](data/cover-12037-5.csv.gz), [8](data/cover-12037-8.csv.gz) | 72,216 |

For the upper bound let $U$ be one such union. Use its half-turn symmetry, or both axis reflections when $\ell=-k\bmod p$. Each point orbit has size $g$, respectively 2 or 4. Given any legal subset, let $z_i$ be the fraction selected in orbit $i$. Each listed line contains four distinct points of $U$. If $a_{Li}$ counts its points in orbit $i$, averaging the capacity of its images under the group gives $\sum_i a_{Li}z_i\le2$, including for asymmetric selections.

Each line carries an integer weight $w_L>0$. Set $B_i=\sum_L w_La_{Li}$ and $Q=10^9$. Summing the line inequalities and using $0\le z_i\le1$ gives $Q\sum_i z_i\le 2\sum_L w_L+\sum_i(Q-B_i)_+$. Since $\sum_i B_i=4\sum_L w_L$, the selected set has size at most

$$
|U|/2 + \frac{g}{2Q}\sum_i |B_i-Q|.
$$

For all nine files the second term is strictly less than one by integer arithmetic. The two levels are disjoint and the first ring attains $|U|/2$, proving the table. Other level pairs, larger unions and insertions outside the union are open to separate analysis.

## Replay and data formats

From the repository root, with Python 3.10 or later, install NumPy and run the checker with assertions enabled. For a quick first example, check the tight 493-move witness alone. The last command checks every claim in the two tables.

```sh
python -m pip install numpy
python docs/research-notes/finite-exchanges/verify.py --board 44453 --part moves
python docs/research-notes/finite-exchanges/verify.py
```

The point files are gzip-compressed CSV without headers, with one physical point `x,y` per row. Each JSON move lists the lexicographically smaller representative of each deleted and added pair. Each row in a cover file has the integer weight followed by four coordinate pairs. Verifying the data requires no optimization solver. [Verification code](verify.py)

The checker constructs the ring from its residue fibres. A primitive integer line meets $xy=k\bmod p$ at most twice over the field, so any collinear triple of old points would contain a pair from the same fibre. Each such pair is tested against both possible fibres using an integer determinant. For each inserted point, dividing coordinate differences by their gcd identifies each unoriented line exactly. Checking the lines at one representative per added pair also covers its half-turn mate. Upper certificates are checked directly by incidence, collinearity and the weighted inequality above.
