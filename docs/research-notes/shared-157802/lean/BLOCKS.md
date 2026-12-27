# The finite sweep theorem

Local Lean checkpoint for Part E, 27 December 2026. AI-assisted, unrefereed. This note completes the proof started in [SWEEP.md](SWEEP.md). The finite statement applies to a general line system. Its application to the corrected grid design is conditional on static bounds.

## 1. Statement

Let a finite set of sites $`S`$ carry positive masses $`m_i`$ and an injective rank $`\prec`$. There is a unique line $`xy`$ through each distinct pair. The lines may include points outside $`S`$, whose masses are zero. The Lean type of ambient points can be infinite. The given line family and $`S`$ are finite. Put
```math
A_L=\sum_{i\in L}m_i,\qquad
R_v=\sum_{\substack{j\prec i\prec v\\j\in iv}}m_i m_j,\qquad
D_z(v)=\#\{L\ni v:A_L>z\}.
```
In sums over sites we use $`S`$ unless specified otherwise. Take
```math
\begin{gathered}
0<\epsilon\le1,\quad \eta=\epsilon/8,\quad K=4/\epsilon,\quad D=96K,\quad
0 < t\le\epsilon/16,\quad 0 < s\le1/4,
\\ 0 < m_i < b,\quad m_i\le m,\quad A_L\le2-\epsilon,\quad
0\le R_v\le M_v,\quad R_v\le R,\quad m,R\ge0,
\\ D_{1/4}(v)\le d,\quad D_t(v)\le e,\quad D_s(v)\le g.
\end{gathered}
```
The bounds on degrees and risks apply at each site. Take positive integer depths $`h,k,j`$ for line, retirement and pair records, respectively, satisfying $`3hb\le t`$ and $`3jb\le t`$. In particular $`2b\le t`$ if $`S`$ is nonempty. The Lean interface also requests $`2b\le t`$ explicitly. Set
```math
\begin{aligned}
a_v&=(1-b)\big(\log(b/m_v)-d\log K\big)-12Kk(1+e)>0,
\\ P_*&=2s\big(R+2(d+3j)\big)+m(g+3j)^2,
\\ L_v&=e^{Dth^2}\sum_{L\ni v}\left(\frac{A_L}{(1+\eta)A_L+t}\right)^h,
\\ B_v&=e^{Dtk^2}(M_v/a_v)^k,\qquad
C_*=e^{Dj^2}(P_*/t)^j .
\end{aligned}
```
For any $`\sigma`$ satisfying $`L_v+B_v+|S|C_*\le\sigma`$ at every site, there exists $`O\subseteq S`$ such that
```math
|O\cap L|\le2\quad\text{for every line }L,\qquad
|O|\ge(1-\sigma)\sum_{v\in S}m_v .
```

This is [`finite_sweep`](NTL157/FiniteSweep.lean). The hypotheses are bundled as [`LineSetup`](NTL157/AllLines.lean), [`RetireSetup`](NTL157/RetirePlan.lean), [`PairLimits` and `totalRate`](NTL157/ThreeParts.lean). The line family and unique joins are part of [`Net`](NTL157/SweepNet.lean). No input quantifies over histories, trees or output sets. Choosing equal depths and $`M_v=R_v`$ gives the finite estimate in Part E of the archived paper, with a per-site sum before taking a maximum. The letter $`j`$ below also serves as a site index where the meaning is clear.

## 2. A common proof for the two remaining types of records

Use the queue, counters and score of [SWEEP.md](SWEEP.md). At a fixed history write $`p_i`$ for the credit at the trial of $`i`$, and $`X_i`$ for its success indicator. Both are zero if the site has not been tried. A frozen site which never reaches trial continues to contribute zero to both. [Marked](NTL157/Marked.lean) proves that $`\sum_{i\in L}p_i=P_L`$ and $`\sum_{i\in L}X_i=|O\cap L|`$. The [order invariant](NTL157/RetireOrder.lean) places each tried or successful site strictly before every live site.

At a root $`v`$ a prefix has two disjoint sets $`U,V\subseteq S\setminus\{v\}`$. A block appends one fresh trial $`i`$ to $`U`$ and a set $`B`$ of fresh earlier witnesses to $`V`$. The local sum with weights $`f,g`$ is
```math
\sum_{\rm choices} f_i\prod_{z\in B}g_z.
```
[Blocks](NTL157/Blocks.lean) stores only the two accumulated sets and the newest choice label. Different choices are counted separately even if they give the same sets. The sum of child products equals this local sum times the parent's product. Induction on the remaining depth counts all paths with their multiplicities.

At a leaf use root factor $`w_v/m_v`$, with $`w_v`$ the credit defined in the sweep. Before a factor site is tried its factor is its live credit, or zero if frozen. After its trial retain $`p_i`$ on $`U`$ and $`X_i`$ on $`V`$. Multiply by the state discount from Section 3 of the sweep note, with no omissions. [MarkedLeaf](NTL157/MarkedLeaf.lean) proves the initial product identity, nonnegativity, the local average inequality and terminal product comparison. [BlockPlan](NTL157/BlockPlan.lean) combines these with the prefix rule. It suffices to give

1. an upper bound for the local sum at every proper prefix for $`f=g=m`$,
2. a positive lower bound on the relevant terminal event for $`f=p,\ g=X`$,
3. an upper bound on the discount cost for every valid full list.

The terminal estimate uses the realized products. If the root is tried, its factor becomes zero and the record no longer needs to pay a positive credit.

## 3. Retirement

For each center $`v`$ let
```math
I_v=\sum_{\substack{j\prec i\prec v\\j\in iv}}p_i X_j .
```
This increases monotonically. A trial $`i`$ while $`v`$ remains live, with $`i\ne v`$ and a prior hit on $`iv`$, increases $`I_v`$ by at least the trial credit. The previous success has smaller rank and supplies a summand that was zero before this trial. See [HeavyGrowth](NTL157/HeavyGrowth.lean).

### A bound at every prefix

On an incident line with $`A_L>1/4`$ the factor updating the credit also updates $`F_L`$. Let $`H_v`$ be the product of these heavy-line products. [HeavyProduct](NTL157/HeavyProduct.lean) and [HeavyCredit](NTL157/HeavyCredit.lean) maintain
```math
w_v\le m_v H_v\exp(I_v/(1-b))\quad(v\text{ live}),\qquad
w_v\le m_v K^d\exp(I_v/(1-b))\quad(\text{all histories}).
```
For the live update the sole possible heavy multiplier is absorbed in $`H_v`$. A light line increases credit only on a miss after a prior hit. Its multiplier is at most $`\exp(p_i/(1-b))`$ by $`1/(1-p_i)=1+p_i/(1-p_i)`$ and $`1+x\le e^x`$. This is covered by the increase in $`I_v`$. The product bound $`0\le H_v\le K^d`$ also holds immediately after an update that freezes $`v`$, including saturation. A root trial gives zero credit. Once the root is out of the queue, its credit stays fixed and $`I_v`$ can only increase. The second bound therefore survives without a stopping-time argument. If $`w_v\ge b`$ then
```math
I_v\ge(1-b)(\log(b/m_v)-d\log K).
```

### Fresh witnesses

Use all ordered pairs in $`I_v`$, with $`i`$ the unmarked trial and $`j`$ the marked witness. Exclude the root and used sites $`T=\{v\}\cup U\cup V`$. For each $`x\in T`$ forbid $`\{x\}`$ and every line through $`x`$ with load greater than $`t`$. Exclude a pair if either member belongs to any forbidden set. At a proper prefix $`|T|\le2k`$, giving at most $`2k(1+e)`$ forbidden sets.

For one such set $`L`$, the total of the terms with $`i\in L`$ is at most $`2K`$. At the trial of $`i`$ there is at most one earlier success on $`iv`$. Later hits cannot have smaller rank. This proves the row estimate even if the line subsequently saturates. Terms with $`j\in L`$ cost at most $`4K`$, since there are at most two successful $`j`$ in $`L`$ and each fixes $`jv`$ with $`\sum_{i\in jv}p_i\le2K`$. Singletons satisfy both bounds as well. The union costs at most $`12Kk(1+e)`$ by [Exclusion](NTL157/Exclusion.lean) and [RetireSpent](NTL157/RetireSpent.lean).

Consequently the realized local sum is at least $`a_v`$ on retirement. The initial local sum is at most $`R_v\le M_v`$. Every link from a new site to an old site has load at most $`t`$. The link between the two new sites also contains $`v`$, so it has the same bound. This [invariant](NTL157/RetireRules.lean) gives at most $`2k+1`$ factors with all pairwise links light. The discount costs at most $`Dtk^2`$. [RetirePlan](NTL157/RetirePlan.lean) and [RetirePart](NTL157/RetirePart.lean) supply one record per root at rate $`B_v`$.

## 4. Pair alarms

Fix distinct centers $`v,w`$. We pay for the root $`v`$ and keep $`w`$ out of the used sites. An eligible trial $`i`$ precedes both centers and lies off $`vw`$. For a prefix with used set $`T=U\cup V`$ we also require $`i\notin T`$. At a center $`z\in\{v,w\}`$ call $`iz`$ designated if $`A_{iz}>1/4`$ or $`iz`$ contains a member of $`T`$. Define
```math
B_{zi}(g)=
\begin{cases}
1& iz\text{ designated},
\\ \displaystyle\sum_{y\prec i,\ y\in iz}g_y&\text{otherwise}.
\end{cases}
```
The sum over next blocks is exactly
```math
W_T(f,g)=\sum_{i\ {\rm eligible},\ i\notin T}f_i B_{vi}(g) B_{wi}(g).
```
Indeed, each undesignated side appends one witness, with all choices retained. A designated side makes one empty choice. A witness precedes $`i`$ and cannot be in $`T`$. The lines $`iv`$ and $`iw`$ meet only at $`i`$, so the two witnesses cannot coincide. This gives [PairDefs](NTL157/PairDefs.lean) and [PairRules](NTL157/PairRules.lean). A proper prefix has $`|T|\le3j`$.

### Realized lower bound

At every history, for each fixed $`T`$,
```math
Q_{vw}\le W_T(p,X)+\sum_{x\in T}p_x .
```
At a trial contributing to $`Q_{vw}`$, both centers are live and the trial is eligible. If $`i\in T`$ the last term receives $`p_i`$. Otherwise each side supplies at least one unit. For an undesignated side the positive coefficient forces a previous success on that line, with rank below $`i`$. The $`i`$-summand was zero before the trial and all other summands are nondecreasing. This proves the inequality by induction, including steps after either center has frozen. When $`Q_{vw}>2t`$, the sum over $`T`$ is at most $`3jb\le t`$, leaving $`W_T(p,X)\ge t`$. The [symmetry and witness lemmas](NTL157/PairSeen.lean) and [prefix account](NTL157/PairTrigger.lean) handle both orientations of the alarm.

### Initial upper bound

For the initial masses put $`b_{zi}=B_{zi}(m_\bullet)`$, where $`m_\bullet`$ is the function $`i\mapsto m_i`$. We have $`0\le b_{zi}\le1`$ because an undesignated line has load at most $`1/4`$. For each center,
```math
\sum_i m_i b_{zi}\le R+2(d+3j).
```
The undesignated terms form a subsum of $`R_z`$. Designated trials lie on at most $`d+|T|`$ lines through the center and each such line carries at most two units of mass. All masses outside the queue are zero. This is [PairMass](NTL157/PairMass.lean).

Pointwise we may bound the product $`m_i b_{vi}b_{wi}`$ by
```math
s m_i(b_{vi}+b_{wi})+m\,\mathbf1_{\{b_{vi}>s,\ b_{wi}>s\}} .
```
If $`b_{zi}>s`$ the line has load above $`s`$ or goes through a used site. Thus at most $`g+3j`$ lines at each center participate in the last term. The map $`i\mapsto(iv,iw)`$ is injective on the eligible domain by uniqueness of joins and $`i\notin vw`$. There are at most $`(g+3j)^2`$ such trials. Summing proves $`W_T(m_\bullet,m_\bullet)\le P_*`$ by [PairCount](NTL157/PairCount.lean) and [PairUpper](NTL157/PairUpper.lean).

At most $`3j+1`$ factors now cost at most $`Dj^2`$ in the discount exponent. With threshold $`t`$, [PairPlan](NTL157/PairPlan.lean) gives rate $`C_*`$ per partner. [PairPart](NTL157/PairPart.lean) sums over the partners at the given root and bounds the result by $`|S|C_*`$.

## 5. Conclusion and application to the grid

[ThreeParts](NTL157/ThreeParts.lean) combines the explicitly constructed records. The line comparison is in [SWEEP.md](SWEEP.md). Every positive terminal credit is covered by at least one record at its own root. Subtracting all payments from gross credit gives a score whose two-child average cannot decrease. The number of live sites decreases strictly along either successor. [NetOutput](NTL157/NetOutput.lean) proves that the resulting terminal set is contained in $`S`$, satisfies the two-hit restriction on every line and has the claimed size. This proves the finite statement.

For a filtered grid field, [RetireGridRisk](NTL157/RetireGridRisk.lean) identifies $`R_v`$ **exactly** with `orderedRisk` by signed area and zero extension. This is the full sum of initial witness weights before exclusions. The penalty rate $`B_v`$ also uses the threshold, depth and discount. On each surviving site the actual initial mass and a valid bound for $`R_v`$ are
```math
m_v=b_v^{\rm base}P_{\operatorname{role}(v)}/2,\qquad
M_v=A_v^{\rm low}+B_v^{\rm high}+3T_v .
```
The superscripts distinguish design inputs from the line loads and rates in this note. Both quantities are available before drawing the filter. For a degree bound $`D_z\le d_z`$ it suffices that
```math
2/U\le z,\qquad 4qC/U\le z,\qquad 8(6C)^2\le d_z z^2.
```
Here $`U^{128}=n`$ is the filter scale. [RetireGrid](NTL157/RetireGrid.lean) obtains this from the grid incidence bound. [StaticSweep](NTL157/StaticSweep.lean) uses $`m=1/(2U)`$, the fourth-moment line estimate of Section 4 in [SWEEP.md](SWEEP.md), and $`|S|\le n^2`$. Its `Tests` hypothesis refers only to the original design, the loss and the numerical parameters. It suffices to check its site inequalities on original sites with positive predicted mass. The result holds for **every** exact filtered field.

[StaticTarget](NTL157/StaticTarget.lean) proves both `GridLine.static_extract` on a given board and `GridLine.target_of_static_inputs` for the large-board conclusion. The latter is conditional on `StaticInputs`. This consists of designs for all sufficiently large boards, `Margins`, `Estimates` and `Tests`. Proving existence of that family remains open in Lean. [SCALES.md](SCALES.md) now derives these numerical choices in Lean from the design parameters, baseline, line slack and a single weighted estimate for the unmarked conditional means. Those inputs still require justification for the corrected data. No separate assumption about the existence of a sweep, witness list or penalty tree remains.

## 6. An alternative choice of depths on paper

The following choice explains why the three numerical rates can be made small together. This particular choice is a paper variant. The [Lean proof](SCALES.md) uses one common depth and a different threshold. Assume the filter conditions and the baseline line slack used by `SweepScales`. Keep $`\epsilon,C,q`$ fixed. Suppose for all positive predicted masses that
```math
0<\alpha_0\le\alpha_v\le\alpha_1,\quad
\log(1/m_v)\ge\alpha_v\log n-O(1),\quad
0\le M_v\le(1-\rho)\alpha_v\log n
```
uniformly, for some fixed $`0<\rho\le1/2`$. Such a relative gap follows, for example, from $`M_v\le(\alpha_v-2\epsilon)\log n`$ with bounded positive exponents. The statement here assumes the gap for the **input budgets** and all positive predicted masses.

Fix $`\lambda=\min(\eta,\rho)/4`$. First take a large fixed $`h=k>2048`$, set $`j=4097`$, and put
```math
t=\frac{\lambda}{Dk},\qquad
b=\min\left(\frac{\rho}{4},\frac{t}{3\max(h,j)}\right).
```
Both are positive constants independent of $`n`$. This removes the shrinking retirement threshold from the fixed-loss problem. In particular $`3hb,3jb\le t`$ and $`t\le\epsilon/16`$. Take $`d,e`$ to be the ceilings of $`8(6C)^2/z^2`$ at $`z=1/4,t`$ respectively. They may depend on $`k`$ but stay fixed as $`n`$ increases. For large $`n`$, the peak is below $`b`$, and uniformly
```math
a_v\ge(1-\rho/2)\alpha_v\log n,\qquad
M_v/a_v\le1-\rho/2.
```
Indeed all deductions other than the factor $`1-b`$ are now bounded independently of $`n`$. The retirement rate is at most $`e^{-\rho k/4}`$. The large-line term, using $`\log(1+\eta)\ge\eta/2`$, is $`O(k^4e^{-\eta k/4})`$ with a constant independent of $`k`$. Both can be made smaller than any prescribed positive loss fraction by taking $`k`$ large first.

Write $`U=y^{16}`$, so $`n=y^{2048}`$. Choose the **same** threshold $`u=s=y^{-2}`$ for small lines and the pair estimate. This exceeds $`\max(2/U,4qC/U)`$ and is below $`1/4`$ eventually. Take $`g=\lceil 8(6C)^2 y^4\rceil`$, $`m=1/(2U)`$ and $`R=y`$, which dominates $`\alpha_1\log n`$ eventually. For the now fixed depths,
```math
P_*=O(y^{-1})+O(y^{-8}),\qquad
n^2(s/t)^h=O(y^{4096-2h}),\qquad
n^2 C_*=O(y^{4096-j}).
```
The last two quantities tend to zero. Their implicit constants can be very large. The order of choices is essential. This argument aims only at a sufficiently large board for a fixed loss and provides no practical cutoff.

## 7. Independent tests

Run `python -E -B -S check_blocks.py` as described in [README.md](README.md). The script uses two finite line systems with unspecified pairs completed by two-site lines. Neither example is asserted to be a planar grid.

* A 41-site example has a pair alarm at $`13/100>1/8`$. It checks all 14 proper prefixes at depth two and four additional exclusion sets. Empty, single and double marks occur. The comparison is performed with both initial and realized weights.
* In the second example 10,000 three-site lines meet at the root. Each has one earlier hit and one miss, both of weight $`1/100`$. The root starts at $`b(99/100)^{10000}`$, so it reaches $`b`$ exactly on the last miss. All links have load at most $`t`$. Closed products and the inequalities $`p\le-\log(1-p)\le p/(1-p)`$ bound $`a_v`$ between $`71/24`$ and $`2351/594`$. This tests a positive terminal threshold without enumerating every pair of the 20,001 sites.

These examples check the witness accounting. They do not establish the static budget on the corrected design.
