# A counterexample to the original 1.57802 schedule

[Overview](README.md) · [Corrected schedule and replay](PROOF.md#4-repair-and-replay) · [Japanese source](source/original/witness/note_ja.md)

This calculation concerns only the original table with SHA-256 `a5a9c7ca100a66740f26262d335807d20aa3a49a01a44a653cf07c1dd2b01b9b`. It shows where that schedule fails the risk test. It leaves open whether another schedule can attain the proposed bound.

## Location and result

Use cell coordinates $`(X,Y)=160(x,y)`$. Let $`B`$ be the closed square with centre $`(137.999999,2.865)`$ and half-width $`10^{-8}`$ in each coordinate. It has positive area and lies inside cell $`(137,2)`$, where the density is $`5.216331771337`$ and the pivot role is 20. The width and modulus exponents sum to $`10^{-7}`$. Write $`H_0`$ for the risk with the coefficient cushion set to zero. For every $`z\in B`$,

```math
H(z)\ge H_0(z)\ge
\frac{6580811662122560091668437372689061}{6579736267392934068551109360000000}
>1.0001634404.
```

Even uniformly reducing the density to total mass $`1.578`$ leaves a lower bound of $`1.000138088`$. To obtain this bound, subtract the exponent charge $`10^{-7}`$, multiply the remaining term by the square of the density scale factor and add the charge back. This calculation keeps the original clock.

## Constructing the lower bound

[planes.py](source/original/witness/planes.py) constructs half-planes from the original table using integers. Since the pivot lies in the late stage, a point $`z'`$ precedes $`z`$ exactly when $`S(z') < S(z)`$, up to ties of zero angular measure. The code replaces $`S(z)`$ by its minimum on $`B`$ to retain only points that precede every pivot in the square. It splits cells along their diagonal as needed and determines roles using $`T`$ and the early stage's integer distance thresholds. Because these thresholds are integers, each triangle has a single early role in its interior wherever the early stage applies. If both the role and the predecessor condition hold throughout a cell, the code uses a single rectangle.

For a piece cut out by half-planes, consider one inequality $`aX'+bY'\le h`$. Write $`(X_*,Y_*)`$ for the centre of $`B`$ and set $`z'=z+r u(t)`$, using the [direction charts](PROOF.md#3-angular-cost). A sufficient condition for this inequality to hold for every $`z\in B`$ is

```math
r(a u_1(t)+b u_2(t))\le h-aX_*-bY_*-10^{-8}(|a|+|b|).
```

For fixed $`r`$ both sides are affine in the slope $`t`$, so it suffices to impose the inequality at both endpoints of a slope bin. For each piece, [lower.cpp](source/original/witness/lower.cpp) rounds the interval of signed $`r`$ values common to every pivot and slope inward to units of $`10^{-10}`$. Equality can occur only at endpoints of zero length or in finitely many exceptional directions. The preliminary restriction of the slope range can only discard nonnegative contributions, so it preserves the lower bound.

For each role, the code sums the products of length and density, divides by 160 and rounds down to units of $`10^{-10}`$. It converts the nonnegative coefficients $`1-\lambda_{20;ij}`$ to integers by multiplying by $`6\cdot10^{12}`$. It sums the weighted products over ordered pairs and rounds down to units of $`10^{-13}`$ in each slope bin. With $`N=2097152`$ bins per chart, multiply the sum across all four charts by $`3/(N\pi^2)`$ and add the exponent charge. [check_lower.py](source/original/witness/check_lower.py) bounds $`\pi`$ from above by a rational number using Machin's formula and alternating series. The integer range checks are specific to this table. The C++ run enabled signed integer overflow detection.

## Reproduction

The [recorded lower sums](source/original/witness/lower.log) can be checked directly from this document's directory using Python 3.

~~~sh
python3 -B source/original/witness/check_lower.py
~~~

For a fresh computation, unpack the [replay archive](ntl_157802_full_replay_20261225.zip) into a working directory. Run the following from the root of that unpacked archive. The script reads `original/extended/candidate.npz`, which contains the original table. The corrected table is a separate file at `extended/candidate.npz`. The computation needs NumPy and a GNU C++20 compiler with OpenMP and signed 128-bit integers.

~~~sh
cd original/witness
python3 -B planes.py
g++ -std=c++20 -O3 -march=native -fopenmp -fsanitize=signed-integer-overflow -fno-sanitize-recover=all lower.cpp -o lower
OMP_NUM_THREADS=3 ./lower 262144 2097152 < proof.in > replay.log
python3 -B check_lower.py replay.log
~~~

The coarser run at $`262144`$ bins per chart gives an inconclusive lower bound below one. The finer run at $`2097152`$ gives the fraction above. The generated `proof.in` and executable are local build products.
