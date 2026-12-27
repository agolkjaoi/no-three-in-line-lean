import NTL157.FoldBase

/-! Combining role coefficients commutes with the two real interpolations.
All endpoints and multipliers entering the compressed residual are natural numbers. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def totals (B : Vectors) (i : Table.Role) := ∑ a, ∑ e, B i a e

def residual (B : Vectors) (I : Finset Table.Role) (p : Table.Role → ℕ) (eta : ℕ) :
    Ends := fun a e => ∑ i ∈ I, (p i - eta)*B i a e

theorem absent (B : Vectors) (i : Table.Role) (h : ¬0 < totals B i) :
    B i = fun _ _ => 0 := by
  funext a e
  have he : B i a e ≤ ∑ f, B i a f :=
    single_le_sum (f := fun f => B i a f) (fun _ _ => Nat.zero_le _) (mem_univ e)
  have ha : (∑ f, B i a f) ≤ totals B i :=
    single_le_sum (f := fun j => ∑ f, B i j f) (fun _ _ => Nat.zero_le _) (mem_univ a)
  exact Nat.eq_zero_of_le_zero ((he.trans ha).trans (not_lt.mp h))

variable (w : Wts) (G : Rows) (g : ℕ) (u : ℝ)

theorem absent_bound (B : Vectors) (i : Table.Role) (h : ¬0 < totals B i)
    (x : ℝ) (hn : 0 ≤ x) (hb : x ≤ coarse w G g u (B i) / ticks) : x = 0 := by
  rw [absent B i h] at hb
  exact le_antisymm (by simpa [coarse,blend,lerp,mix] using hb) hn

theorem coarse_combine (B : Vectors) (I : Finset Table.Role) (d : Table.Role → ℕ) :
    coarse w G g u (fun a e => ∑ i ∈ I, d i * B i a e) =
      ∑ i ∈ I, (d i:ℝ) * coarse w G g u (B i) := by
  have he (a : Fin 3) :
      lerp u (fun a e => ∑ i ∈ I, d i * B i a e) a =
        ∑ i ∈ I, (d i:ℝ) * lerp u (B i) a := by
    simp only [lerp,mix,Nat.cast_sum,Nat.cast_mul,mul_sum,← sum_add_distrib]
    exact sum_congr rfl fun i _ => by ring
  unfold coarse blend
  simp only [he,mul_sum]
  rw [sum_comm (s := I)]
  refine sum_congr rfl fun a _ => ?_
  rw [sum_comm (s := I)]
  refine sum_congr rfl fun j _ => ?_
  exact sum_congr rfl fun i _ => by ring

theorem coarse_residual (B : Vectors) (I : Finset Table.Role) (p : Table.Role → ℕ)
    (eta : ℕ) (hp : ∀ i ∈ I, eta ≤ p i) :
    coarse w G g u (residual B I p eta) =
      ∑ i ∈ I, ((p i:ℝ)-eta)*coarse w G g u (B i) := by
  unfold residual
  rw [coarse_combine w G g u B I (fun i => p i-eta)]
  exact sum_congr rfl fun i hi => by rw [Nat.cast_sub (hp i hi)]

end NTL157.Fold

#print axioms NTL157.Fold.absent
#print axioms NTL157.Fold.absent_bound
#print axioms NTL157.Fold.coarse_combine
#print axioms NTL157.Fold.coarse_residual
