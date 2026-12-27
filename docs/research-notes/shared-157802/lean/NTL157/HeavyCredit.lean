import NTL157.HeavyProduct
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
# Part E. A pathwise retirement test

Any monotone functional that collects p on a light line with an
earlier success gives a lower bound at retirement. While the root
is live, track the exact heavy product. The bound on that product
applies even on the step that disables the root. This gives a
simultaneous uniform bound without choosing a first freeze time.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

structure RetirementGrowth (v : J) (I : List (J × Bool) → ℝ) : Prop where
  init : I [] = 0
  mono : ∀ l, a.Path l → ∀ i, a.due (a.run l) i → ∀ X, I l ≤ I ((i,X)::l)
  charge : ∀ l, a.Path l → ∀ i, a.due (a.run l) i → ∀ X, i ≠ v → v ∈ (a.run l).live →
    a.A (a.net.link i v) ≤ 1/4 → 0 < (a.run l).hits (a.net.link i v) →
    I l + (a.run l).credit i ≤ I ((i,X)::l)

variable {a} {v i : J} {I : List (J × Bool) → ℝ} {l : List (J × Bool)}

private theorem factor_one_bound {b p : ℝ} (hp : 0 ≤ p) (hb : p ≤ b)
    (hb1 : b < 1) (X : Bool) :
    Score.factor p 1 (if X then 1 else 0) ≤ Real.exp (p/(1-b)) := by
  cases X
  · have den : 0 < 1-p := by linarith
    calc
      _ = p/(1-p) + 1 := by simp [Score.factor]; field_simp; ring
      _ ≤ p/(1-b) + 1 := by
        exact add_le_add_left (div_le_div_of_nonneg_left hp (by linarith) (by linarith)) _
      _ ≤ _ := Real.add_one_le_exp _
  · simpa [Score.factor] using (Real.exp_pos (p/(1-b))).le

theorem RetirementGrowth.live_step (g : a.RetirementGrowth v I)
    (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i) (X : Bool)
    (hi : i ≠ v) (hv : v ∈ (a.run l).live)
    (bound : (a.run l).credit v ≤
      a.m v * a.heavyProduct (a.run l) v * Real.exp (I l / (1-a.b))) :
    (a.run ((i,X)::l)).credit v ≤
      a.m v * a.heavyProduct (a.run ((i,X)::l)) v * Real.exp (I ((i,X)::l) / (1-a.b)) := by
  let s := a.run l
  let L := a.net.link i v
  let M := a.m v * a.heavyProduct s v
  have vv := q.valid h
  have mnn : 0 ≤ M := mul_nonneg (h.bound _ (vv.sub hv)).1.le
    (q.heavyProduct_bounds h (v := v) le_rfl).1
  have hp := vv.prob h hd.1
  have hb : a.b < 1 := by linarith only [h.half]
  have mon := Real.exp_le_exp_of_le (div_le_div_of_nonneg_right
    (g.mono _ q _ hd X) (sub_nonneg.mpr hb.le))
  have step : (a.run ((i,X)::l)).credit v = s.credit v * a.update s i X L := by
    change a.newCredit s i X v = _
    simp only [newCredit,if_neg hi.symm,if_pos (show v ∈ s.live from hv),L]
  rw [step,run,a.heavyProduct_step s hi X]
  by_cases heavy : 1/4 < a.A L
  · have un : 0 ≤ a.update s i X L := Score.factor_nonneg hp.1.le hp.2.1
      (coeff_bounds _ _).2 (by split <;> norm_num) (by split <;> norm_num)
    rw [if_pos heavy,← mul_assoc]
    exact (mul_le_mul_of_nonneg_right
      (bound.trans (mul_le_mul_of_nonneg_left mon mnn)) un).trans_eq (mul_right_comm _ _ _)
  rw [if_neg heavy,mul_one]
  by_cases hit : 0 < s.hits L
  · have hc : a.c s L = 1 := if_pos hit
    have un : a.update s i X L ≤ Real.exp (s.credit i / (1-a.b)) := by
      rw [update,hc]
      exact factor_one_bound hp.1.le (vv.quiet _ hd.1).2.1.le hb X
    calc
      _ ≤ s.credit v * Real.exp (s.credit i / (1-a.b)) :=
        mul_le_mul_of_nonneg_left un (vv.credit v (vv.sub hv))
      _ ≤ M * Real.exp (I l / (1-a.b)) * Real.exp (s.credit i / (1-a.b)) :=
        mul_le_mul_of_nonneg_right bound (Real.exp_pos _).le
      _ = M * Real.exp ((I l + s.credit i) / (1-a.b)) := by
        rw [add_div,Real.exp_add,mul_assoc]
      _ ≤ _ := mul_le_mul_of_nonneg_left (Real.exp_le_exp_of_le
        (div_le_div_of_nonneg_right (g.charge _ q _ hd X hi hv (le_of_not_gt heavy) hit)
          (sub_nonneg.mpr hb.le))) mnn
  have hu : a.update s i X L = 1 := by
    have heq : a.heavy L = false := decide_eq_false heavy
    simp [update,c,coeff,hit,heq,Score.factor]
  rw [hu,mul_one]
  exact bound.trans (mul_le_mul_of_nonneg_left mon mnn)

theorem Path.credit_bound (q : a.Path l) (h : a.Fit) (hv : v ∈ a.sites)
    (g : a.RetirementGrowth v I) {d : ℕ} (hd : (a.heavyLines v).card ≤ d) :
    (a.run l).credit v ≤ a.m v * (4/a.ε)^d * Real.exp (I l / (1-a.b)) := by
  have mpos := (h.bound _ hv).1
  have kp : 0 < 4/a.ε := div_pos (by norm_num) h.eps
  let liveAt (l : List (J × Bool)) := (a.run l).credit v ≤
      a.m v * a.heavyProduct (a.run l) v * Real.exp (I l / (1-a.b))
  let globalAt (l : List (J × Bool)) := (a.run l).credit v ≤
      a.m v * (4/a.ε)^d * Real.exp (I l / (1-a.b))
  have extend (l) (hl : a.Path l) (H : liveAt l) : globalAt l :=
    H.trans (mul_le_mul_of_nonneg_right
      (mul_le_mul_of_nonneg_left (hl.heavyProduct_bounds h hd).2 mpos.le) (Real.exp_pos _).le)
  suffices (v ∈ (a.run l).live → liveAt l) ∧ globalAt l from this.2
  induction q with
  | nil =>
    have hs : liveAt [] := by
      simp only [liveAt,run,a.heavyProduct_start,g.init,zero_div,Real.exp_zero,mul_one]
      exact le_rfl
    exact ⟨fun _ => hs,extend [] .nil hs⟩
  | @step l i q due X ih =>
    by_cases hi : i = v
    · subst i
      have nn := ((q.step due X).heavyProduct_bounds h hd).1
      have hz : (a.run ((v,X)::l)).credit v = 0 := by
        simp [run,advance,attempt,newCredit]
      have hs : liveAt ((v,X)::l) := by
        unfold liveAt
        rw [hz]
        exact mul_nonneg (mul_nonneg mpos.le nn) (Real.exp_pos _).le
      exact ⟨fun _ => hs,extend _ (q.step due X) hs⟩
    by_cases isLive : v ∈ (a.run l).live
    · have hs := g.live_step q h due X hi isLive (ih.1 isLive)
      exact ⟨fun _ => hs,extend _ (q.step due X) hs⟩
    refine ⟨fun hm => (isLive (mem_erase.mp (a.surviving.mp hm).1).2).elim,?_⟩
    have hz : (a.run ((i,X)::l)).credit v = (a.run l).credit v := by
      simp [run,advance,attempt,newCredit,Ne.symm hi,isLive]
    unfold globalAt
    rw [hz]
    have hb : 0 ≤ 1-a.b := by linarith only [h.half]
    exact ih.2.trans (mul_le_mul_of_nonneg_left
      (Real.exp_le_exp_of_le (div_le_div_of_nonneg_right (g.mono _ q _ due X) hb))
      (mul_nonneg mpos.le (pow_nonneg kp.le d)))

theorem Path.retirement_le (q : a.Path l) (h : a.Fit) (hv : v ∈ a.sites)
    (g : a.RetirementGrowth v I) {d : ℕ}
    (hd : (a.net.lines.filter fun L => v ∈ L ∧ 1/4 < a.A L).card ≤ d)
    (hr : a.b ≤ (a.run l).credit v) :
    (1-a.b)*(Real.log (a.b/a.m v) - d*Real.log (4/a.ε)) ≤ I l := by
  have hm := (h.bound _ hv).1
  have hb := hm.trans (h.bound _ hv).2
  have kp : 0 < 4/a.ε := div_pos (by norm_num) h.eps
  have bound := hr.trans (q.credit_bound h hv g hd)
  have den : 0 < 1-a.b := by linarith only [h.half]
  rw [mul_comm,← le_div_iff₀ den,sub_le_iff_le_add,Real.log_le_iff_le_exp (div_pos hb hm),
    Real.exp_add,Real.exp_nat_mul,Real.exp_log kp,div_le_iff₀ hm]
  exact bound.trans_eq (by ring)

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.RetirementGrowth.live_step
#print axioms NTL157.Sweep.Params.Path.credit_bound
#print axioms NTL157.Sweep.Params.Path.retirement_le
