# Proving the angular reduction on half the square

**Local Lean checkpoint, 27 December 2026.** The target is a no-three-in-line set of at least $`1.57802n`$ points on every sufficiently large $`n`$ by $`n`$ grid. The two theorems below are proved in the namespace `NTL157.Mirror`.

~~~lean
theorem target_of_half (h : Half fixed actual) : Target157802
theorem target_of_forest (h : Forest) : Target157802
~~~

The first theorem in [MirrorFixed](NTL157/MirrorFixed.lean) takes an angular budget only at supported pivots with $`x>y`$. The second in [MirrorTarget](NTL157/MirrorTarget.lean) derives this budget from a family of finite subdivision proofs. Its input includes the leaf inequalities. It requires no additional proof that a union of millions of tiles covers the square.

[FOLD.md](FOLD.md) gives the subsequent proof of these leaf bounds from chord enclosures and finite tests.

**Open in Lean.** The actual forest of valid angular bounds has yet to be supplied. The included [structural check](check_mirror.py) reads the saved trees and computes the required role tests. A leaf code identifies a calculation. It provides no evidence by itself that the calculation succeeds. This checkpoint makes no unconditional Lean claim at $`1.57802`$.

## 1. The obstacle to reflection

Write $`R(x,y)=(y,x)`$. A site precedes the pivot in lexicographic order of phase, clock value, $`x`$ and $`y`$. Transposition preserves the first two keys. If both tie on a line of negative slope, transposition can reverse the last comparison. The argument below transfers the actual angular budget despite this change. The discrete process retains all original ties.

[MirrorDataCheck](NTL157/MirrorDataCheck.lean) and [MirrorData](NTL157/MirrorData.lean) check transposition of the density and all three vertex arrays inside Lean. For each of $`T,U,S`$, in every cell the values at its southwest and northeast corners differ. The sum of the two normalized affine coefficients equals $`160`$ times this difference, with northeast minus southwest orientation. The gradient is therefore nonzero on both triangles. These facts are about the literal data identified in [KNOTS.md](KNOTS.md).

The affine interpolation formula exchanges the triangles under $`R`$. The distance thresholds depend on $`|X-Y|`$ and the other role tests on $`T`$. Nonzero gradient makes every source piece open, since the constant-field equality branch never occurs. Reflecting index $`(i,j,h,k)`$ gives $`(j,i,1-h,k)`$ where $`h`$ indicates the upper triangle and $`k`$ the clock band. This bijection preserves density, role, phase and clock at corresponding points. No supported pivot lies on $`x=y`$, since this would give simultaneous membership in two distinct source triangles. [MirrorField](NTL157/MirrorField.lean), [MirrorBand](NTL157/MirrorBand.lean) and [MirrorPieces](NTL157/MirrorPieces.lean) establish the hypotheses of [Reflects](NTL157/MirrorGeometry.lean).

## 2. Removing the dependence on coordinate ties

Fix a pivot $`z`$, a chart $`c`$, slope $`t`$ and open source piece $`P`$ in the same phase. Along $`r\mapsto z+r e_c(t)`$ its affine clock is $`f_0+mr`$. Let $`a`$ be the pivot value. If $`m\ne0`$, every set between $`P\cap\{f < a\}`$ and $`P\cap\{f\le a\}`$ has the same radial span.

Indeed, for any two witnesses $`r_1,r_2`$ in the weak set, the shifts $`d`$ keeping both translated points in $`P`$ form an open neighborhood of zero. Pick one with $`dm<0`$. Then both points enter the strict set and
```math
 (r_2+d)-(r_1+d)=r_2-r_1 .
```
Taking suprema proves the assertion even for intervals with missing endpoints. Empty sections have span zero. No limit interchange or convexity is needed. This is [MirrorTie](NTL157/MirrorTie.lean). For pieces of a different phase, predecessor membership is independent of both clocks and coordinate ties.

In each chart the derivative $`m`$ is affine in $`t`$, with at most one zero per piece because the gradient is nonzero. The union over all pieces is finite. On the other slopes the argument applies with both coordinate conventions. Swapping the coordinates exchanges the two dominant-coordinate charts of each sign. On negative charts replace $`r`$ by $`-r`$ and reverse the witnesses to keep their difference. [MirrorRay](NTL157/MirrorRay.lean) and [MirrorOrder](NTL157/MirrorOrder.lean) prove the span equality. Reindexing the finite sum gives
```math
 J_i(z,c,t)=J_i(Rz,c',t)
```
simultaneously for all roles $`i`$ away from that finite set.

A budget in [ANGLES.md](ANGLES.md) uses quadratics on **open** bins. Split each bin at every exceptional slope in its interior. Reuse its bounding quadratic on the new bins. Differences of the primitive telescope, so the original rounded cost applies to the parent with no new allowance. [MirrorCost](NTL157/MirrorCost.lean) proves the finite-exception rule and invariance under chart permutation. [MirrorBudget](NTL157/MirrorBudget.lean) now transfers the budget from $`Rz`$ to $`z`$. This proof would not justify dropping an arbitrary null set of slopes.

## 3. Verified subdivision and role coverage

Let $`i,j`$ be zero-based pixel indices and $`h=0`$ or $`1`$ the triangle orientation. [MirrorScope](NTL157/MirrorScope.lean) requires the positive pixels with $`i>j`$ in both orientations and $`i=j`$ in orientation zero. The root vertices in cell coordinates are
```math
 (i,j),\quad(i+1-h,j+h),\quad(i+1,j+1).
```
[MirrorRoot](NTL157/MirrorRoot.lean) divides by 160 and gives explicit barycentric weights. At local coordinates $`(u,v)`$ they are $`(1-u,u-v,v)`$ below the diagonal and $`(1-v,v-u,u)`$ above. If $`x>y`$ then the pixel indices satisfy $`i\ge j`$, with the lower triangle required at equality. The open source faces ensure that every supported pivot in this half has a root and an actual band.

For a triangle with vertices $`(a,b,c)`$ put $`d=(a+b)/2`$, $`e=(b+c)/2`$, $`f=(c+a)/2`$. Its children in the recorded order are
```math
 (a,d,f),\quad (d,b,e),\quad(f,e,c),\quad(d,e,f).
```
If a parent weight $`w_i`$ is at least $`1/2`$, choose corner child $`i`$, double the other weights and replace $`w_i`$ by $`2w_i-1`$. Otherwise the central child's weights are $`(1-2w_2,1-2w_0,1-2w_1)`$. In either case the weights are nonnegative, sum to one and give the same point. [MirrorSplit](NTL157/MirrorSplit.lean) proves coverage including subdivision edges.

For each band with thresholds $`l,h`$, require some vertex with $`T\ge l`$ and some vertex with $`T < h`$, omitting the test at an infinite endpoint. These two witnesses can be different vertices. Since $`T`$ at a point is the barycentric mean of the three vertex values, an actual band at the point always passes the test. [MirrorMask](NTL157/MirrorMask.lean) proves this implication with the weak lower and strict upper comparisons. The mask can retain an extra band at a boundary.

[MirrorTree](NTL157/MirrorTree.lean) defines `Covered` by two constructors.

1. A leaf supplies, for each band passing the test, a real $`3`$ by $`3`$ matrix $`Q`$ making the corresponding [tile](NTL157/AngleCover.lean) satisfy `encloses` and `passes`.
2. A split supplies `Covered` for all four children.

For each supported pivot in the root, descend by coverage to a leaf containing it. The mask retains the band of the pivot. The enclosure gives four valid bin trees with total cost at most $`\sum_{ij}b_i b_j Q_{ij}`$ in the leaf weights $`b_i`$. The six tests $`Q_{ij}+Q_{ji}\le 2(2Q_0\alpha_v)`$ for $`i\le j`$ bound this expression by $`2Q_0\alpha_v`$. Here $`Q_0`$ is the angular normalization of [ANGLES.md](ANGLES.md). This proves the budget at that pivot. Reflection and [Knot.target_of_prices](NTL157/KnotActual.lean) give the conditional grid result. The argument permits different subdivision depths at every root.

## 4. What was checked on the archived trees

The local [tree archive](pivot_trees.zip) contains the 120 subdivision files from the corrected full replay package. The compressed container is new. Each member's contents were compared byte for byte with the original. The wrapper does not execute anything from either archive.

[check_mirror.py](check_mirror.py) reads the hash-pinned input and enumerates all representative roots. It confirms that each representative and its reflection account for all 47,898 positive source triangles without duplication. It checks the correspondence of the integer distance test with the original midpoint comparison. The $`T`$ ticks lie strictly between the finite sentinels $`-10^{13}`$ and $`10^{13}`$, so those outer tests are vacuous throughout their affine triangles.

Shard $`k`$ contains the roots with zero-based indices congruent to $`k`$ modulo 120 in lexicographic $`(i,j,h)`$ order. After its metadata line, each byte either opens a node with four children or designates a leaf method. Read the tree in preorder. Reject unknown bytes, incomplete roots, extra bytes and splitting at depth 14. For the role test, multiply the root vertex ticks by $`2^{14}`$. A midpoint value is exactly half the sum of its two endpoint values. This avoids reconstructing the entire geometric array at each descendant. All halves are checked for integrality. Threshold ticks use the same multiplier.

| Structural result | Count |
|---|---:|
| Representative roots | 23,949 |
| Split nodes | 5,016,797 |
| Terminal triangles | 15,074,340 |
| Terminals with two retained roles | 31,783 |
| Retained triangle and role pairs | 15,106,123 |
| Of these, role 20 | 13,380,559 |
| Distinct leaf method codes | 21 |

There are $`23949+3\cdot5016797=15074340`$ leaves. The number of additional role tests equals the number of multi-role leaves, so every such leaf has exactly two roles. Role 20 accounts for about 88.6% of the role tests. Runtime per test can vary. The numerical verifier already exploits transposition and the mask. The new proof justifies those reductions in Lean without claiming another factor of two in the existing runtime.

| Depth | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Leaves | 195 | 1,235 | 12,380 | 87,066 | 2,871,122 | 9,859,335 | 1,813,174 | 399,739 | 29,206 | 888 |

The observed maximum depth is nine. The mathematical subdivision rule has no depth cap.

### Which calculations the saved witnesses actually use

The role count above describes the *leaf* mask. Counting triangles instead, the [saved methods](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/source/fullcheck/schedule.py) fall into three groups.

| Method | Only early | Only late | Both phases possible |
|---|---:|---:|---:|
| Direct, A through H | 629,560 | 0 | 0 |
| Shared, a through j | 0 | 13,076,335 | 8,510 |
| Restricted from parent, q through x | 0 | 1,354,028 | 5,907 |

The intermediate split-price methods J through P and the direct code I do not occur. No proof of these unused methods is needed to replay this particular forest. Shared methods still use the direct calculation for any early role. In the last row, a price plane is formed on the immediate parent and restricted to the child. The parent's mask contains the child's mask by inclusion of vertex ranges. On 2,713 such leaves the parent has one additional role. Thus, counting one parent evaluation per restricted leaf, the total is 15,108,836 role requests before reuse across calls. The script checks the available ancestor depth for each recorded method. Neither this count nor the counts by method measure runtime.

## 5. Reproduction and remaining work

Use the Lean and Mathlib revisions and the offline setup in [README.md](README.md). From the extracted project root run

~~~text
python -E -B -S check.py --jobs 5
python -E -B -S check_knot.py
python -E -B -S check_mirror.py
~~~

The first command rebuilds the Lean implications and finite literal checks. The second verifies the encoded data against [candidate.npz](paper/candidate.npz). The third checks the complete subdivision structure and the vertex tests using the included records and Python standard library. To repeat the optional source comparison, give the original [full replay ZIP](https://github.com/agolkjaoi/no-three-in-line-lean/blob/e7a09bdf441c00bca569857de4435b163b7bca90/docs/research-notes/shared-157802/ntl_157802_full_replay_20261225.zip) as its argument.

~~~text
python -E -B -S check_mirror.py path/to/ntl_157802_full_replay_20261225.zip
~~~

| Input | SHA-256 |
|---|---|
| Original full archive | `607ec2b751de1bc9eada88f0f858c9a0441d8c08fdd797fdef9d01d8971ceabe` |
| Repacked tree records | `ef4c706efbfb99a8f7a1db9d6ef0c7c9a9f56a36cb973ed00bfb9539e089069c` |

The structural check cannot distinguish a passing leaf calculation from a failing one. The inductive theorem checks how leaf proofs combine. It does not assert correctness of a decoder, or build the proof of `Forest` from the recorded bytes. The [subsequent reduction](NTL157/FoldTarget.lean) proves the passage through rounded costs. A fully checked application still needs the actual uniform chord enclosures, the data for the leaves and the passing comparisons. This run did not replay the numerical angular calculations.
