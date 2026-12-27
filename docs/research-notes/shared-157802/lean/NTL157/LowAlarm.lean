import NTL157.Rounded
import NTL157.TwoErrors
import NTL157.LowRole
import NTL157.LowSum

/-!
D3. The compensated deviations of all low directions. The roles and
shifts may be chosen anew for each fixed intercept and external draw.
They must be fixed before V is sampled.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.LowRole
open Finset Four TwoErrors
open scoped Classical

variable {I : Type} {n M q H N : ℕ} [Fact M.Prime] {C P W U : ℝ}

/-- For a single subset the same list of blocks works at every slope. -/
def Splits (M n q N : ℕ) [Fact M.Prime] (C P : ℝ) (f : Point M → ℝ) : Prop :=
  ∃ r : Fin q → Block M N,
    (∀ a, ∀ j ∈ (r a).I, (r a).b j ≤ C/n) ∧
    (∀ a, (M:ℝ)/(r a).k ≤ P) ∧ ∀ V, f V = ∑ a, (r a).error V

structure Shells (S : Finset I) (height : I → ℕ) (H : ℕ) : Prop where
  range : ∀ i ∈ S, height i ∈ Icc 1 H
  count : ∀ h ∈ Icc 1 H, (S.filter fun i => height i = h).card ≤ 8*h

def unitCost (n : ℕ) (C P : ℝ) := 8*C^2*P*((Nat.log 2 n:ℝ)+2)/(n:ℝ)^2

theorem direction {f : Point M → Bool → ℝ}
    (hn : 0 < n) (hs : n < M) (herr : 8*n^2 ≤ M) (hc : 0 < C)
    (hN : N ≤ n) (split : ∀ b, Splits M n q N C P (fun V => f V b)) :
    (∑ V, energy (f V))/(M:ℝ)^2 ≤ 2*(q:ℝ)^2*unitCost n C P*N := by
  simp only [mul_assoc]
  have hM := NeZero.pos M
  refine joint (fun b V => f V b) ?_
  intro b
  obtain ⟨r,hb,hp,he⟩ := split b
  have hb' := roles (fun a V => (r a).error V) (by positivity : 0 < (M:ℝ)^2)
    (fun a => (r a).bound hn hN hs herr hc (hb a) (hp a))
  rw [Fintype.card_fin] at hb'
  simpa only [he, unitCost] using hb'

variable {S : Finset I} {height : I → ℕ} {g : Point M → I → Bool → ℝ}

theorem fixed (hn : 0 < n) (hs : n < M) (herr : 8*n^2 ≤ M)
    (hc : 0 < C) (hp : 0 ≤ P) (sh : Shells S height H)
    (split : ∀ i ∈ S, ∀ b, Splits M n q (n/height i) C P (fun V => g V i b)) :
    (∑ V, if bad U S (g V) then (1:ℝ) else 0)/(M:ℝ)^2 ≤
      4*U^2*(8*(2*(q:ℝ)^2*unitCost n C P)*n*H) := by
  have hM := NeZero.pos M
  apply (tail S g U (by positivity : 0 < (M:ℝ)^2)).trans
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  rw [← sum_fiberwise_of_maps_to sh.range]
  refine LowSum.sum_bound (fun h => S.filter (fun i => height i = h))
    (fun _ i => n/height i) (fun _ i => (∑ V, energy (g V i))/(M:ℝ)^2)
    (by unfold unitCost; positivity) sh.count ?_ ?_
  · intro h _ i hi
    rw [← (mem_filter.mp hi).2]
    exact Nat.div_mul_le_self n _
  · intro h _ i hi
    exact direction (f := fun V => g V i) hn hs herr hc (Nat.div_le_self _ _)
      (split i (mem_filter.mp hi).1)

def constant (q : ℕ) (C W : ℝ) := 132*(512*(q:ℝ)^2*C^2*W)

theorem budget (hs : n < M) (herr : 8*n^2 ≤ M)
    (hc : 0 < C) (hw : 0 ≤ W) (hu : 3 ≤ U) (size : U^128 = (n:ℝ))
    (sh : Shells S height (boundary U))
    (split : ∀ i ∈ S, ∀ b, Splits M n q (n/height i) C (W*U^112) (fun V => g V i b)) :
    (∑ V, if bad U S (g V) then (1:ℝ) else 0) ≤
      (Fintype.card (Point M):ℝ) * (constant q C W / U) := by
  have hM := NeZero.pos M
  have hu' : 0 < U := by linarith
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by rw [← size]; positivity)
  rw [show (Fintype.card (Point M):ℝ) = (M:ℝ)^2 by
    simp [Point, Fintype.card_prod, ZMod.card, sq], mul_comm]
  apply (div_le_iff₀ (by positivity : 0 < (M:ℝ)^2)).mp
  apply (fixed (U := U) (g := g) hn hs herr hc (by positivity) sh split).trans
  apply (LowSum.rate (C := C) (q := (q:ℝ)) (W := W) hu' (by positivity) size
    (Nat.floor_le (by positivity : 0 ≤ U^12)) le_rfl).trans
  exact LowSum.absorb hu size (by positivity)

end NTL157.LowRole

#print axioms NTL157.LowRole.direction
#print axioms NTL157.LowRole.fixed
#print axioms NTL157.LowRole.budget
