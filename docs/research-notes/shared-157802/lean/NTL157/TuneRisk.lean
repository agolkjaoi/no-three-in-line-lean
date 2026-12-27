import NTL157.TuneRiskLow
import NTL157.GridTransfer

/-! Recover the geometric risk on the original unfiltered board.
The final formula uses the primitive direction, the rank predecessors
and the symmetric table discount. No ray orientation occurs in it. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open Finset NoThreeLine GridLine Plane
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    (r : Fin a.q → Table.Role)

theorem high_line (x : Grid n) {d : Dir} (hd : good d) :
    (∑ c ∈ a.heightKeys x (fun t => (n:ℝ)^(1 -
      Design.Labels.exponent r (a.layout.role x) t)) d, a.pairWeight x c) =
    lineRisk x d (a.prev x d) (fun y => (a.site y).b) (fun y => r (a.layout.role y)) := by
  rw [lineRisk_oriented (fun _ hy => (a.mem_prev.mp hy).1),Design.heightKeys,
    sum_filter,Design.keys,sum_image (a.code_inj hd)]
  refine sum_congr rfl fun p hp => ?_
  have hh := (a.encode_oriented hd hp).read
  simp only [Design.group,Design.tag,Design.pairWeight,Design.Labels.exponent,hh.1,hh.2]

theorem risk_eq [NeZero L] (hn : 1 ≤ n) (hu : 0 < a.U) (hr : a.U^128 = (n:ℝ))
    (x : Grid n) :
    a.debit x + a.heightRisk x
      (fun t => (n:ℝ)^(1 - Design.Labels.exponent r (a.layout.role x) t)) =
    ∑ d ∈ dirs 0 n, lineRisk x d (a.prev x d) (fun y => (a.site y).b)
      (fun y => r (a.layout.role y)) := by
  have hh : dirs 0 n = dirs 0 a.H ∪ dirs a.H n := dirs_split hn hu hr
  rw [hh,sum_union (split_disjoint a.H n)]
  refine congrArg₂ (· + ·) ?_ ?_
  · change (∑ d ∈ dirs 0 a.H, Pairs.risk (a.prev x d) (fun y => (a.site y).b)) = _
    exact sum_congr rfl fun _ hd => low_line hn hu hr (mem_dirs.mp hd).2.2 x _ _ _
  · exact sum_congr rfl fun _ hd => high_line a r x (mem_dirs.mp hd).1

end NTL157.Tune

#print axioms NTL157.Tune.high_line
#print axioms NTL157.Tune.risk_eq
