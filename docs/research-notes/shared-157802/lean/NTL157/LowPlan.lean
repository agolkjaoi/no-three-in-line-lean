import NTL157.LowLayout
import NTL157.Low

/-!
The common low-line test on the original plan. The low direction set is
the one used by the risk bound. On the second subset the pivot is omitted.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine LowRole TwoErrors
open scoped Classical
variable {n L M q : ℕ} [NeZero L] [Fact M.Prime] {E I : Type}
  (p : Plan n L E (ZMod M) I) (x : Grid n)
  (rest : I → Finset (Grid n)) {C W U : ℝ}

def subset (i : I) (b : Bool) := if b then rest i else p.lowPrev x i

def error (o : Draw L E (ZMod M)) (i : I) (b : Bool) :=
  LowRole.change p.site p.lift (p.subset x rest i b) o

def lowFailure (U : ℝ) (o : Draw L E (ZMod M)) :=
  TwoErrors.bad U (p.low x) (p.error x rest o)

/-- The two charts can use the same signed index map restricted to each
subset. They can also be supplied independently. -/
structure LowLines (U : ℝ) (height : I → ℕ) : Prop where
  shells : Shells (p.low x) height (Four.boundary U)
  chart : ∀ i ∈ p.low x, ∀ b, Nonempty
    (Chart p.site x (p.subset x rest i b) (n/height i))

variable {height : I → ℕ}

theorem low_slope (layout : Layout p.site p.lift n q C (W*U^112))
    (lines : p.LowLines x rest U height)
    (hs : n < M) (herr : 8*n^2 ≤ M)
    (hc : 0 < C) (hw : 0 ≤ W) (hu : 3 ≤ U) (size : U^128 = (n:ℝ))
    (u : ZMod L) (e : E) :
    (∑ V : Four.Point M, if p.lowFailure x rest U
      (((p.site x).atPivot p.lift).symm (u,e,V)) then (1:ℝ) else 0) ≤
      (Fintype.card (Four.Point M):ℝ) * (LowRole.constant q C W/U) := by
  refine budget (g := fun V => p.error x rest (((p.site x).atPivot p.lift).symm (u,e,V)))
    hs herr hc hw hu size lines.shells ?_
  intro i hi b
  obtain ⟨ch⟩ := lines.chart i hi b
  exact splits layout ch (Nat.div_le_self _ _) u e

theorem low_outer [Fintype E] (layout : Layout p.site p.lift n q C (W*U^112))
    (lines : p.LowLines x rest U height)
    (hs : n < M) (herr : 8*n^2 ≤ M)
    (hc : 0 < C) (hw : 0 ≤ W) (hu : 3 ≤ U) (size : U^128 = (n:ℝ))
    (u : ZMod L) :
    (∑ r : E × Four.Point M, if p.lowFailure x rest U
      (((p.site x).atPivot p.lift).symm (u,r)) then (1:ℝ) else 0) ≤
      (Fintype.card (E × Four.Point M):ℝ) * (LowRole.constant q C W/U) := by
  rw [Fintype.sum_prod_type]
  apply le_trans (sum_le_sum fun e _ => p.low_slope x rest layout lines hs herr hc hw hu size u e)
  simp only [sum_const, card_univ, nsmul_eq_mul, Fintype.card_prod, Nat.cast_mul, mul_assoc, Four.Point]
  exact le_rfl

/-- A positive marked site has survived its alarm on the original draw. -/
theorem no_alarm (o : Draw L E (ZMod M)) (hm : 0 < p.marked o x) :
    ¬p.alarm x o := by
  intro ha
  rw [marked, if_pos ha] at hm
  exact (lt_irrefl _ hm).elim

/-- The same test bounds the load of the whole line after any further
deletions. This statement is conditional only on the mass change at
the pivot and the coverage of its alarm. -/
theorem full_load (hu : 0 < U) (o : Draw L E (ZMod M)) {i : I} (hi : i ∈ p.low x)
    (keep : ¬p.lowFailure x rest U o) (hx : x ∉ rest i)
    (pivot : (p.site x).mass p.lift o - (p.site x).b ≤ 1/(2*U))
    (f : Grid n → ℝ) (hf : ∀ j, f j ≤ (p.site j).mass p.lift o) :
    (∑ j ∈ insert x (rest i), f j) ≤
      (∑ j ∈ insert x (rest i), (p.site j).b) + 1/U := by
  have h := full (f := p.error x rest o) hu keep hi
  simp only [error, subset, ↓reduceIte, LowRole.change] at h
  apply (sum_le_sum (s := insert x (rest i)) (fun j _ => hf j)).trans
  rw [sum_insert hx, sum_insert hx]
  have he : 1/U = 1/(2*U)+1/(2*U) := by field_simp; ring
  linarith only [pivot,h,he]

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.low_slope
#print axioms NTL157.Plane.Plan.low_outer
#print axioms NTL157.Plane.Plan.no_alarm
#print axioms NTL157.Plane.Plan.full_load
