# Open work on the 1.57802 bound

[Overview](README.md) · [Status](STATUS.md) · [Reproduction](docs/REPRODUCING.md) · [Contributing](CONTRIBUTING.md)

The [corrected draft](docs/research-notes/shared-157802/README.md) still needs independent review. The [standalone Lean proof](docs/research-notes/shared-157802/lean/README.md) takes a separate route to the rounded bound of $\lceil 1.57802n\rceil$ points for every sufficiently large grid. Its remaining hypothesis concerns the geometry of the corrected table.

## Construct the missing Lean witnesses

In [NodeTarget.lean](docs/research-notes/shared-157802/lean/NTL157/NodeTarget.lean), `NTL157.Node.target_of_cells` takes one argument, a proof of `NTL157.Node.Certificates`.

1. For every root satisfying `InHalf`, construct a `Witness` for its base triangle. Each split needs witnesses for all four children.
2. At every leaf, handle **every band** retained by the [mask](docs/research-notes/shared-157802/lean/NTL157/MirrorMask.lean). Construct a `Score` for its role and prove that each normalized component is at most one. The [cell rules](docs/research-notes/shared-157802/lean/CELLS.md) explain how to justify the geometric bounds, including any regions omitted from the sum.

The [archived trees](docs/research-notes/shared-157802/lean/MIRROR.md#4-what-was-checked-on-the-archived-trees) give one subdivision with 15,074,340 leaves and 15,106,123 triangle and role pairs. The method tags identify calculations. The inequalities still need proofs in Lean.

### First task for a Lean contributor

Try one strip from the shard 0 sample in [check_window.py](docs/research-notes/shared-157802/lean/check_window.py). Start at the upper triangle of pixel $(54,42)$, root 1680. Follow [child indices](docs/research-notes/shared-157802/lean/NTL157/MirrorSplit.lean) `1, 2, 1, 2, 2, 1` in order, counting from zero. Call the resulting triangle $D$.

For role $v=18$, try proving `Axis D v (true, false) 0 (1 / 16384) 1080364` using [trim_axis](docs/research-notes/shared-157802/lean/NTL157/NodeTrim.lean). The cap is in millionths.

<details>
<summary>Reproduce the proposed cap with Python 3.10 or later</summary>

From the repository root, run this in Bash.

```sh
cd docs/research-notes/shared-157802/lean
python3 -E -B -S - <<'PY'
from collections import Counter
import check_window as w

g, T, S, roots, low = w.data()
with w.read(w.HERE / "pivot_trees.zip", w.TREES) as z:
    shard, buf = next(w.members(z))
    i, triangle, H, f, _ = w.selected(shard, buf, roots, T, S)
stats = Counter()
w.compare(g, low, triangle, H, f, 0, 0, 1, stats)
print(i, roots[i], f, stats["final_ticks"])
PY
```

Expect `1680 (54, 42, 1) 16384 1080364`. The values give the root index, pixel and orientation, denominator of the slope endpoint and proposed cap. The [Lean chart](docs/research-notes/shared-157802/lean/NTL157/NodeWindow.lean) uses the first coordinate as the major axis and positive slopes.

</details>

Check the clock bound at the three vertices and the [strip bounds](docs/research-notes/shared-157802/lean/CELLS.md#4-a-tighter-strip-bound-at-an-axis) across all 160 slabs. Show how the result enters [Shared.strip](docs/research-notes/shared-157802/lean/NTL157/NodeShared.lean). This supplies one slope interval for one role. The full leaf score remains a separate task.

## Review the written argument independently

- **Probability.** The earlier exponent condition fails for this table. Use the [dependency table](docs/research-notes/shared-157802/AUDIT.md#1-which-arguments-apply) to trace the replacements in the [filtering proof](docs/research-notes/shared-157802/FILTER_LEMMA.md). Check that the estimates after pruning yield the hypotheses of the [sweep lemma](docs/research-notes/shared-157802/source/theory/layered.tex#L253-L337) on the same random draw.
- **Geometry and implementation.** Compare the [enclosure argument](docs/research-notes/shared-157802/ENCLOSURES.md) and [near-axis estimates](docs/research-notes/shared-157802/AXIS_PROOF.md) with the [verifier](docs/research-notes/shared-157802/source/fullcheck/). Check that rounding and restriction to child triangles preserve the bound throughout each slope interval. The [full replay](docs/research-notes/shared-157802/source/review/replay.log) used the original verifier. The [second evaluator](docs/research-notes/shared-157802/independent/README.md) samples directions in floating point.

Report the exact lemma or calculation checked, assumptions used and any unresolved step. For earlier constructions, see the [481-phase and 715-phase tasks](CONTRIBUTING.md#a-bounded-first-contribution).
