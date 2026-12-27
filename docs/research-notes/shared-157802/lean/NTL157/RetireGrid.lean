import NTL157.RetireGridRisk
import NTL157.RetirePart
import NTL157.TwoAlarms

/-! All retirement inequalities on the grid can be tested before
choosing the field. The positive compensated weight and the ordered
pair budget are fixed by the design. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Sweep Sweep.Params Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type}
    {ε b t s loss : ℝ} {d e k : ℕ} (a : Design n L M E) {f : Grid n → ℝ}

def pivotMass (v : Grid n) := (a.site v).b * (a.layout.P (a.layout.role v)/2)

def pivotRisk (v : Grid n) := a.A v + a.B v + 3*a.T v

structure Degree (s : ℝ) (d : ℕ) : Prop where
  low : 2/a.U ≤ s
  high : a.cap ≤ s
  count : 8*(6*a.C)^2 ≤ d*s^2

structure Retirement (ε b t : ℝ) (d e k : ℕ) : Prop where
  depth : 0 < k
  heavy : a.Degree (1/4) d
  light : a.Degree t e
  level : ∀ v ∈ a.sites, 0 < a.pivotMass v →
    0 < retLevel ε b (a.pivotMass v) d e k

theorem sweep_value (hf : a.Exact f) (v : Grid n)
    (hv : v ∈ (a.sweepParams f ε b t).sites) :
    v ∈ a.sites ∧ 0 < a.pivotMass v ∧ f v = a.pivotMass v := by
  have hp := (a.sweep_mem hf v).mp hv
  have he : f v = a.pivotMass v := hf.value v hp
  exact ⟨(mem_filter.mp hv).1,hp.trans_eq he,he⟩

variable [NeZero L]
theorem sweep_degree (mg : a.Margins loss) (hf : a.Exact f)
    (ε b t : ℝ) (hd : a.Degree s d) (x : Grid n) :
    ((a.sweepParams f ε b t).around s x).card ≤ d := by
  have hp := lt_of_lt_of_le (div_pos (by norm_num) (a.lines mg).up) hd.low
  have hh := (a.sweep_incidence mg hf ε b t x hd.low hd.high).1.trans hd.count
  exact Nat.cast_le.mp (le_of_mul_le_mul_right hh (sq_pos_of_pos hp))

theorem retire_setup (mg : a.Margins loss) (hf : a.Exact f)
    (fit : (a.sweepParams f ε b t).Fit) (w : a.Retirement ε b t d e k) :
    (a.sweepParams f ε b t).RetireSetup d e k a.pivotRisk := by
  refine ⟨fit, a.sweep_inj f ε b t, w.depth,
    fun x _ => a.sweep_degree mg hf ε b t w.heavy x,
    fun x _ => a.sweep_degree mg hf ε b t w.light x, ?_, ?_⟩
  · intro x hx
    exact a.sweep_retRisk_le hf x ε b t ((a.sweep_mem hf x).mp hx)
  · intro x hx
    obtain ⟨hs,hp,eq⟩ := a.sweep_value hf x hx
    change 0 < retLevel ε b (f x) d e k
    rw [eq]
    exact w.level x hs hp

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.sweep_value
#print axioms NTL157.GridLine.Design.sweep_degree
#print axioms NTL157.GridLine.Design.retire_setup
