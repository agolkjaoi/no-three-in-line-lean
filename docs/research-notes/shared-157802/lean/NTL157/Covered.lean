import NTL157.OuterForm
import NTL157.Rounded
import NTL157.HighShift

/-!
D3. Any high alarm covered pointwise by the incident experiment can
be charged on the original external space, holding only the pivot
intercept fixed. The external factor includes every other form.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset
open scoped Classical

variable {M n : ℕ} [Fact M.Prime] {E : Type} [Fintype E] {U W Z : ℝ}

/-- The hypotheses of the high-line estimate at one passing intercept.
Only deterministic coverage and numerical conditions occur here. -/
def Covered (n M : ℕ) [Fact M.Prime] (U W Z : ℝ) (bad : E → Point M → Prop) : Prop :=
  ∃ (p : ℕ) (_ : Fact p.Prime) (F : Type) (_ : Fintype F)
    (e : E ≃ F × GoodForm p) (ι : Type) (D : ℕ → Finset ι)
    (s : ℕ → ι → Segment p M) (a : F → Draw p M) (P : ℝ),
    0 < P ∧
    (∀ h ∈ Ioc (boundary U) n, (D h).card ≤ 8*h) ∧
    (∀ h ∈ Ioc (boundary U) n, ∀ i ∈ D h, (s h i).N*h ≤ n) ∧
    (∀ f, Regime p M n (a f).k ∧ 8*n ≤ (a f).k ∧ 4*(a f).k ≤ M ∧
      ((a f).k:ℝ)/M = 1/P) ∧
    (p:ℝ)*((p:ℝ)*(1/P)) ≤ W*U^8 ∧ (P/p)^2 ≤ Z*U^112 ∧
    ∀ y V, bad y V → ∃ h ∈ Ioc (boundary U) n, ∃ i ∈ D h,
      4*marks n U P < (live (a (e y).1) (s h i) (e y).2.val V).card

theorem covered_sum {bad : E → Point M → Prop}
    (cover : Covered n M U W Z bad) (error : 8*n^2 ≤ M)
    (hU : 3 ≤ U) (size : U^128 = (n:ℝ)) (hw : 0 ≤ W) (hz : 0 ≤ Z) :
    (∑ r : E × Point M, if bad r.1 r.2 then (1:ℝ) else 0) ≤
      (Fintype.card (E × Point M):ℝ)*(constant W Z/U) := by
  obtain ⟨p,hp,F,fF,e,ι,D,s,a,P,hP,count,span,limits,gap,ratio,dom⟩ := cover
  letI : Fact p.Prime := hp
  letI : Fintype F := fF
  refine outer_bound e (fun y V => if bad y V then 1 else 0)
    (fun f => alarm (a f) D s (boundary U) n (marks n U P)) ?_ ?_
  · intro y v
    unfold alarm
    by_cases h : bad y v
    · rw [if_pos h, if_pos (dom y v h)]
    · rw [if_neg h]
      split <;> norm_num
  · intro f
    obtain ⟨reg,mesh,fits,window⟩ := limits f
    obtain ⟨cut,far⟩ := floor_cut hU
    exact (high_rate (a f) D s reg mesh error fits count span hP (by linarith) hw size
      window (Nat.le_ceil _) cut far gap ratio).trans (absorb hU size hz)

end NTL157.Four

#print axioms NTL157.Four.covered_sum
