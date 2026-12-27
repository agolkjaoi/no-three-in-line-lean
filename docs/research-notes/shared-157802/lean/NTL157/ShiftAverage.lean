import NTL157.Kernel

/-! Part D5. Each column j admits its own injection into an enlarged
index set. Every enlarged term has average one over all columns. The
enlarged set and its radii remain fixed throughout the averaging. -/

set_option autoImplicit false
namespace NTL157.Shift
open Finset
open scoped Classical

theorem majorize {B M : ℕ} [NeZero M] {I J : Type}
    (s : Finset I) (t : Finset J) (f : I → ℝ) (r l : J → ℕ) (w : J → ℤ)
    (C : ℝ) (hb : 0 < B) (hc : 0 ≤ C)
    (hr : ∀ p ∈ t, 0 < r p ∧ 0 < l p ∧ B ∣ 2*r p)
    (h : ∀ j : ZMod M, ∃ g : I → J, Set.MapsTo g s t ∧ Set.InjOn g s ∧
      ∀ i ∈ s, f i ≤ C * Kernel.D (M*B) (r (g i)) (l (g i)) (w (g i) + (j.val:ℤ)*B)) :
    ∑ i ∈ s, f i ≤ C * t.card := by
  let D := fun (j : ZMod M) (p : J) =>
    Kernel.D (M*B) (r p) (l p) (w p + (j.val:ℤ)*B)
  have hm : (0:ℝ) < M := Nat.cast_pos.mpr (NeZero.pos _)
  have avg (p : J) (hp : p ∈ t) : ∑ j, D j p = (M:ℝ) := by
    obtain ⟨h₁,h₂,h₃⟩ := hr p hp
    have eq := Kernel.average_zmod (p := M) hb (r p) (l p) (w p)
    rw [Kernel.D_exact hb h₁ h₂ _ (Or.inl h₃), div_eq_iff hm.ne', one_mul] at eq
    exact eq
  have col (j : ZMod M) : ∑ i ∈ s, f i ≤ C * ∑ p ∈ t, D j p := by
    obtain ⟨g,hto,hinj,hg⟩ := h j
    have sub : s.image g ⊆ t := by
      intro p hp
      obtain ⟨i,hi,rfl⟩ := mem_image.mp hp
      exact hto hi
    calc
      _ ≤ ∑ i ∈ s, C * D j (g i) := sum_le_sum hg
      _ = C * ∑ p ∈ s.image g, D j p := by rw [sum_image hinj, mul_sum]
      _ ≤ _ := by
        refine mul_le_mul_of_nonneg_left (sum_le_sum_of_subset_of_nonneg sub ?_) hc
        intro p _ _
        unfold D Kernel.D
        positivity
  have bound := sum_le_sum (s := univ) (fun j _ => col j)
  rw [sum_const, card_univ, ZMod.card, nsmul_eq_mul, ← mul_sum, sum_comm (s := univ)
    (t := t), sum_congr rfl avg, sum_const, nsmul_eq_mul] at bound
  apply le_of_mul_le_mul_left _ hm
  exact bound.trans_eq (by ring)

end NTL157.Shift

#print axioms NTL157.Shift.majorize
