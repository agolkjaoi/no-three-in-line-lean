import NTL157.RangeBoard
import NTL157.Tiling

/-! # Height cutoff in the high budget
The ordinary high risk uses all earlier pairs. The geometric certificate
only pays for a role-dependent initial segment of primitive heights.
A lower bound on the far coefficient is sufficient for that restriction. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    (x : Grid n) (U : Fin a.q × Fin a.q → ℝ)

def heightKeys (d : Dir) :=
  (a.keys x d).filter fun c => (ht d : ℝ) ≤ U (a.group x c)

def heightRisk :=
  ∑ d ∈ dirs a.H n, ∑ c ∈ a.heightKeys x U d, a.pairWeight x c

theorem heightRisk_eq :
    a.heightRisk x U =
      ∑ c ∈ (dirs a.H n).biUnion (a.heightKeys x U), a.pairWeight x c := by
  unfold heightRisk
  symm
  apply sum_biUnion
  intro d hd e he hde
  exact (a.keys_disjoint x hd he hde).mono (filter_subset _ _) (filter_subset _ _)

theorem heightRisk_mono {V : Fin a.q × Fin a.q → ℝ} (h : ∀ t, U t ≤ V t) :
    a.heightRisk x U ≤ a.heightRisk x V := by
  refine sum_le_sum fun d _ => sum_le_sum_of_subset_of_nonneg ?_
    (fun _ _ _ => a.pairWeight_nn _ _)
  intro c hc
  obtain ⟨hm,hb⟩ := mem_filter.mp hc
  exact mem_filter.mpr ⟨hm,hb.trans (h _)⟩

def Cuts.limit {q : ℕ} (g : Cuts q) (n : ℕ) (t : Fin q × Fin q) : ℝ :=
  (n:ℝ) / ((g.B t:ℝ)+1)

theorem limited {c : Code} {g : Cuts a.q} (hc : c ∈ a.codes x)
    (hb : g.B (a.group x c) < c.1) :
    c ∈ (dirs a.H n).biUnion (a.heightKeys x (g.limit n)) := by
  obtain ⟨d,hd,hy,hz,hn,hf,he⟩ := a.mem_codes.mp hc
  have hk := (a.mem_keys (mem_dirs.mp hd).1).mpr
    ⟨mem_oriented.mpr ⟨hy,hz,hn,hf⟩,he⟩
  refine mem_biUnion.mpr ⟨d,hd,mem_filter.mpr ⟨hk,?_⟩⟩
  unfold Cuts.limit
  rw [le_div_iff₀ (by positivity)]
  have hh := Nat.mul_le_mul_left (ht d) (show g.B (a.group x c) + 1 ≤ c.1 from hb)
  have hj := (Nat.le_div_iff_mul_le (show 0 < c.1 by omega)).mp (he.lower.trans he.upper)
  exact_mod_cast hh.trans hj

theorem heightRisk_powers {g : Cuts a.q} (hn : 0 < n)
    (w : Fin a.q × Fin a.q → ℝ) (hw : ∀ t, (n:ℝ)^(w t) ≤ (g.B t:ℝ)+1) :
    a.heightRisk x (g.limit n) ≤ a.heightRisk x (fun t => (n:ℝ)^(1-w t)) := by
  refine a.heightRisk_mono x _ fun t => ?_
  rw [Real.rpow_sub (by positivity : 0 < (n:ℝ)),Real.rpow_one]
  exact div_le_div_of_nonneg_left (by positivity) (by positivity) (hw t)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.heightRisk_eq
#print axioms NTL157.GridLine.Design.heightRisk_mono
#print axioms NTL157.GridLine.Design.limited
#print axioms NTL157.GridLine.Design.heightRisk_powers
