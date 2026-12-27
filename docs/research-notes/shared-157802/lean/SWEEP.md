# A finite sweep with line penalties

Local Lean checkpoint for Part E of the corrected 1.57802 design, 27 December 2026. AI-assisted and unrefereed.

This note proves the process, legality and the line payment. [BLOCKS.md](BLOCKS.md) completes the retirement and pair payments, with a [finite theorem](NTL157/FiniteSweep.lean) for arbitrary line systems. [The large-board implication](SCALES.md) derives the numerical sweep inputs from the filter and geometry hypotheses. The [filter note](LINES.md) describes the preceding estimates.

## 1. The finite implication

Take a selected field $`m=f`$ satisfying `Design.Exact`. Use its positive sites, ordered by the supplied injective rank. Let $`\ell=xy`$ denote the unique grid line through two distinct sites and $`A_\ell=\sum_{x\in\ell}m_x`$. Lines are sets of grid points. Identical singletons count once. Put
```math
0<\epsilon\le1,\qquad \eta=\epsilon/8,\quad K=4/\epsilon,\quad D=96K.
```
Assume $`0 < m_x < b`$ on the positive sites, $`0 < t\le\epsilon/16`$, $`2b\le t`$, and $`0\le A_\ell\le2-\epsilon`$. These are the finite `Fit` conditions. In [SweepGrid](NTL157/SweepGrid.lean) the load bound comes from the baseline low-line bound $`2-\epsilon-1/U`$ and the high-line cap $`h_*=4qC/U\le2-\epsilon`$. The peak bound $`1/(2U) < b`$ suffices. Here $`U`$ is the filter scale of [LINES.md](LINES.md).

Choose $`k\ge4`$, $`3kb\le t`$ and $`u\ge\max(2/U,h_*)`$. The uniform line rate in Lean is
```math
B_{\rm line}=
e^{Dtk^2}\left(
\frac{16(6C)^4}{t^4}(1+\eta)^{-(k-4)}+n^2(u/t)^k
\right).
```
Suppose the remaining records form a [Part](NTL157/AlarmParts.lean) with rate $`r_v`$ for the union of the two events in Section 5, and $`B_{\rm line}+r_v\le\tau`$ at every positive root. The sweep produces a legal set of size at least $`(1-\tau)\sum_v m_v`$. The fixed loss $`\tau=1/500000000000`$ used for `Target157802` is independent of the line slack $`\epsilon`$. The filter supplies $`\sum_v m_v>(\mu-3\tau)n`$ under its own hypotheses. The [final arithmetic](NTL157/Handoff.lean) uses $`\mu=4039731200025609/2560000000000000`$.

## 2. The process and the conserved quantity

[SweepNet](NTL157/SweepNet.lean) constructs the grid line family. [SweepState](NTL157/SweepState.lean) starts every positive site live with credit $`w_x=m_x`$, an empty output $`O`$, line products $`F_\ell=1`$ and counters $`S_\ell=P_\ell=Q_{xy}=0`$. Try the least-ranked live site $`i`$ at $`p=w_i`$. The two successors have $`X=0,1`$ and comparison weights $`1-p,p`$. Add $`i`$ to $`O`$ on success and set its credit to zero on either branch.

On each line through $`i`$, multiply $`F_\ell`$ and the credits of its other live sites by
```math
r_\ell(X)=\frac{1-c_\ell X}{1-c_\ell p},\qquad
c_\ell=\begin{cases}
1 & O\cap\ell\ne\varnothing,
\\ 1/2 & O\cap\ell=\varnothing,\ A_\ell>1/4,
\\ 0 & \text{otherwise}.
\end{cases}
```
Use the old state throughout this step. Increment $`S_\ell`$ by $`p/F_\ell`$ and $`P_\ell`$ by $`p`$. Increment $`Q_{xy}`$ by $`p`$ for ordered pairs of distinct other live sites with $`i\notin xy`$ and $`c_{ix},c_{iy}>0`$. Keep a remaining live site $`x`$ only when
```math
0 < w_x < b,\qquad
S_\ell\le(1+\eta)A_\ell+2t\quad(\ell\ni x),\qquad
Q_{xy},Q_{yx}\le2t\quad(\text{all }y).
```
The discarded credits stay unchanged. Skipped trials have no step. The formal proof uses a reverse list of actual trials and outcomes to recover witness values. Its decreasing rank is the number of live sites.

Each multiplier has comparison average one. Each remaining live site receives exactly one multiplier. The removed credit $`p`$ pays for the average increment of $`|O|`$. Consequently
```math
G=|O|+\sum_x w_x
```
has unchanged comparison average, including all positive credits of discarded sites. A second hit kills every remaining live site on the line. Thus $`|O\cap\ell|\le2`$ at every step and the [signed-area test](NTL157/GridLegal.lean) holds. At termination each positive credit is explained by retirement, a line alarm or a pair alarm. The counters are monotone and a discarded credit stays fixed, so all three tests can be read at the terminal state. See [SweepGross](NTL157/SweepGross.lean), [SweepValid](NTL157/SweepValid.lean) and [SweepFrozen](NTL157/SweepFrozen.lean).

### Line balances

For $`A_\ell>1/4`$ direct substitution gives $`F_\ell(2-S_\ell)=2-|O\cap\ell|`$. For $`A_\ell\le1/4`$ the product is one before the first hit. With one hit $`F_\ell\ge1`$ and $`F_\ell(1-S_\ell)\le1`$. It is zero after the second hit. The one-sided invariant avoids recording the time of the first hit.

Before an incident trial the line is unsaturated and still below or at its alarm threshold. The balances give $`1/2\le F_\ell\le K`$. Thus the last increment of $`S_\ell`$ is at most $`2b\le t`$. Inductively
```math
S_\ell\le(1+\eta)A_\ell+3t\le2-\epsilon/2,
\qquad S_\ell\le1/2\quad\text{if } A_\ell\le1/4.
```
These bounds give the same product estimates on all unsaturated lines. Summing $`p\le K(p/F_\ell)`$ and allowing the last pair increment gives
```math
P_\ell\le KS_\ell\le2K,\quad
P_\ell\le5Kt\ \text{if }A_\ell\le t,\quad Q_{xy}\le3t.
```
The proofs are in [LineBalance](NTL157/LineBalance.lean), [LineBounds](NTL157/LineBounds.lean) and [SweepAccounts](NTL157/SweepAccounts.lean).

## 3. A discount computed from the state

Fix one complete witness list, including the root. Its factor sites form a set $`B`$ with no repetitions. A specified site may omit the update along a specified line. Let $`\delta_{xy}=1`$ if neither endpoint omits $`xy`$, and zero otherwise. Define
```math
C_B(s)=2\sum_{\substack{x,y\in B\\x\ne y}}
\bigl(Q_{xy}+\delta_{xy}P_{xy}\bigr),\qquad
\Phi_B(s)=e^{-C_B(s)}\prod_{x\in B}g_x(s).
```
Here $`P_{xy}`$ means the counter for the line $`xy`$ and the sum is **ordered**. The factors $`g_x`$ may use the trial history. The discount uses only the current counters.

At a trial, let $`h`$ count other live factors receiving positive-coefficient, non-omitted updates. For each ordered pair among them, either the trial is off their common line and increments $`Q_{xy}`$, or it lies on that line and increments $`P_{xy}`$ with $`\delta_{xy}=1`$. All other terms are nondecreasing. Thus
```math
C_B(s')-C_B(s)\ge2ph(h-1).
```
For $`0\le p\le1/2`$ we have $`(1-p)(1+2p)\ge1`$, so $`e^{-2p}\le1-p`$. For $`h\ge2`$ the discount ratio is at most $`(1-p)^h`$, which bounds the growth of the factor product by cancellation on each branch. For $`h\le1`$ the multiplier average suffices. If the trial's own factor replaces $`p`$ by $`X`$, only success contributes and every success multiplier is at most one. Decreasing or killing a nonnegative factor is safe. [Charge](NTL157/Charge.lean), [ListDiscount](NTL157/ListDiscount.lean), [LeafStep](NTL157/LeafStep.lean) and [ChargedLeaf](NTL157/ChargedLeaf.lean) formalize these comparisons.

The cost can count updates even after factors freeze. The following bounds hold on every path for $`k>0`$, by the counter bounds and $`|B|(|B|-1)`$ ordered pairs.

| Hypotheses on the factor sites | Bound on $`C_B`$ |
|---|---|
| At most $`k+1`$ on a line omitted by at least one endpoint of each pair | $`Dtk^2`$ |
| At most $`3k+1`$ with arbitrary omissions | $`Dk^2`$ |
| At most $`2k+1`$ with $`A_{xy}\le t`$ for all distinct $`x,y`$ in the list | $`Dtk^2`$ |

The first row is used below. [The other two families](BLOCKS.md) use the second and third rows.

## 4. Paying for every line through a root

### A finite record

In [Penalty](NTL157/Penalty.lean) a record at $`v`$ uses a tree of depth $`k`$, positive threshold $`a`$, initial branching bound $`M`$ and scale $`e^J`$. Its payment is
```math
m_v e^J a^{-k}\sum_{\rm leaves}\Phi_B .
```
The sum follows the tree with multiplicity. At the start give the root weight one. If at each proper prefix the child weights sum to at most $`M`$ times the prefix weight and each leaf dominates its starting $`\Phi_B`$, the payment is at most $`m_v e^J(M/a)^k`$. For terminal coverage use realized weights. If the root weight times $`m_v`$ covers $`w_v`$, child weights sum to at least $`a`$ times their parent's weight, and each leaf is bounded above by $`e^J\Phi_B`$, the payment covers $`w_v`$. Both claims follow by induction on remaining depth. Local averages pass through finite sums.

### Witnesses for an incident line

For fixed $`v\in\ell`$ use root factor $`w_v/m_v`$. This factor becomes zero on a trial at $`v`$, since that root can no longer need compensation. Each step appends a fresh site of $`\ell`$ other than $`v`$, omitting the update on $`\ell`$. Give an appended site $`x`$ factor
```math
g_x=\begin{cases}
w_x/F_\ell&x\text{ live},
\\ p_x/F_\ell(x)&x\text{ previously tried},
\\ 0&\text{otherwise}.
\end{cases}
```
Here $`F_\ell(x)`$ is the product just before trying $`x`$. For a live survivor of an update on $`\ell`$ the ratio stays constant. On any other trial the numerator follows the ordinary update and the denominator stays fixed. A skip kills this factor and a trial records its pre-trial value. Every denominator actually needed is positive. At termination $`\sum_{x\in\ell}g_x=S_\ell`$ and $`0\le g_x\le2b`$. These are [Omitted](NTL157/Omitted.lean) and [LineLeaf](NTL157/LineLeaf.lean).

Initially the sum of available next factors is at most $`M=A_\ell`$. At a proper prefix the root and the previously appended sites exclude at most $`k`$ choices. At a terminal line alarm the available sum is therefore greater than
```math
(1+\eta)A_\ell+2t-2kb\ \ge\ (1+\eta)A_\ell+t=a .
```
Each factor pair omits its common line at one or both ends. Take $`J=Dtk^2`$. The prefix proof of [LineTree](NTL157/LineTree.lean) and the complete record in [LineAlarm](NTL157/LineAlarm.lean) now give coverage even when the root also has a different alarm. [AllLines](NTL157/AllLines.lean) builds all records indexed by incident pairs $`(v,\ell)`$, and computes the rate at $`v`$ exactly as
```math
e^{Dtk^2}\sum_{\ell\ni v}
\left(\frac{A_\ell}{(1+\eta)A_\ell+t}\right)^k .
```

### Summation using four powers

For $`A_\ell>u`$ use four factors bounded by $`A_\ell/t`$ and $`k-4`$ bounded by $`(1+\eta)^{-1}`$. The sum of the fourth powers of these loads is at most $`16(6C)^4`$ by [GridMoments](NTL157/GridMoments.lean) and the transfer to distinct sets in [SweepGrid](NTL157/SweepGrid.lean). For $`A_\ell\le u`$ use $`(u/t)^k`$. There are at most $`n^2`$ incident lines, since each nonsingleton can be represented by a second point and the pivot represents the possible singleton. [LineRate](NTL157/LineRate.lean) gives the claimed $`B_{\rm line}`$. This proof uses the fourth moment once and needs no estimate of a binomial coefficient.

## 5. Assembly

The union of the other two events at $`v`$ is precisely
```math
w_v\ge b\quad\text{or}\quad
\exists y,\ Q_{vy}>2t\ \text{or}\ Q_{yv}>2t .
```
The intermediate interface `TwoAlarms.rest` asks for records covering this union with bounded total rate. [RetirePart](NTL157/RetirePart.lean) and [PairPart](NTL157/PairPart.lean) now provide the two families separately and [ThreeParts](NTL157/ThreeParts.lean) adds them. Each family has its own depth and thresholds.

[AlarmParts](NTL157/AlarmParts.lean) adds their rates to the line rates. A single covering record suffices at each positive terminal root. Different roots have disjoint sets of records. Subtract all payments from $`G`$. Initially the score is at least $`(1-\tau)\sum_v m_v`$. Its comparison average cannot decrease, so some successor preserves the lower bound. After finitely many steps there are no live sites and the score is at most $`|O|`$. [SweepBoard](NTL157/SweepBoard.lean) supplies these data to [Assembly](NTL157/Assembly.lean). [TwoAlarms](NTL157/TwoAlarms.lean) closes the conditional implication.

[StaticSweep](NTL157/StaticSweep.lean) reduces the joint budget to numerical inequalities on the original design. The [finite argument](BLOCKS.md) and [large-board proof](SCALES.md) show how these inequalities follow from the input estimates.

## 6. Reproduction

Follow [README.md](README.md) for the Lean audit. Separately run `python -E -B -S check_sweep.py` for exact rational checks of the transitions. The script explores both children of every reachable trial on two weighted $`3\times3`$ boards and a nine-site collinear set. It checks the balances, legality, frozen credits, conservation of $`G`$, the omitted-line sums, and simultaneous-update costs with and without omissions. The tests include retirements and second hits. They do not establish an alarm rate or replace the general Lean proofs.
