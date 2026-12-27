import NTL157.ShiftZone
import NTL157.ShiftSieve
import NTL157.ShiftEdges

/-! Positive integer coefficients after fixing the sign of the second
coordinate. Only the four sides and the diagonal count as boundaries. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

structure Domain (s : Finset Index) (H N E : ℕ) : Prop where
  box : ∃ l h a b : ℤ, (H:ℤ) ≤ l ∧ (H:ℤ) ≤ a ∧
    ∀ p, p ∈ s ↔ inside l h a b p ∧ primitive p
  fits : ∀ p ∈ s, p.1.natAbs+E ≤ N ∧ p.2.natAbs+E ≤ N

variable {s : Finset Index} {N E H D Q : ℕ}

theorem Domain.lower (u : Domain s H N E) {p : Index} (hp : p ∈ s) :
    H ≤ p.1.natAbs ∧ H ≤ p.2.natAbs := by
  obtain ⟨l,h,a,b,hl,ha,hs⟩ := u.box
  have h₁ := ((hs p).mp hp).1
  unfold inside at h₁
  omega

theorem zone_count (u : Domain s H N E) (hh : 0 < H)
    (hd : 0 < D) (hq : ∀ d : ℕ, 0 < d → d ≤ D → d ∣ Q) :
    ((zone s N E Q).card:ℝ) ≤ s.card + 6*(E:ℝ)*(2*N+1) + 4*(N:ℝ)^2/D := by
  obtain ⟨l,h,a,b,hl,ha,hs⟩ := u.box
  let Z := zone s N E Q
  let U := Z.filter fun p => ¬inside l h a b p
  let V := Z.filter fun p => inside l h a b p ∧ ¬primitive p
  have hU : U.card ≤ 6*E*(2*N+1) := by
    apply edges (l := l) (h := h) (a := a) (b := b)
    · intro p hp
      obtain ⟨hx,hy,_⟩ := zone_spec.mp (mem_filter.mp hp).1
      exact ⟨hx,hy⟩
    · intro p hp
      obtain ⟨hz,he⟩ := mem_filter.mp hp
      obtain ⟨_,_,z,hz',hc⟩ := zone_spec.mp hz
      exact ⟨he,z,((hs z).mp hz').1,hc.1,hc.2.1⟩
  have hV : (V.card:ℝ) ≤ 4*(N:ℝ)^2/D := by
    apply sieve V hd
    intro p hp
    obtain ⟨hz,hi,hp'⟩ := mem_filter.mp hp
    obtain ⟨hx,hy,z,hz',hc⟩ := zone_spec.mp hz
    unfold inside at hi
    exact ⟨by omega,hx,by omega,hy,
      large_divisor hc ((hs z).mp hz').2 hp' (by omega) hq⟩
  have hz : Z ⊆ (s ∪ U) ∪ V := by
    intro p hp
    by_cases hi : inside l h a b p
    · by_cases hh' : primitive p
      · exact mem_union_left _ (mem_union_left _ ((hs p).mpr ⟨hi,hh'⟩))
      · exact mem_union_right _ (mem_filter.mpr ⟨hp,hi,hh'⟩)
    · exact mem_union_left _ (mem_union_right _ (mem_filter.mpr ⟨hp,hi⟩))
  have hc : Z.card ≤ s.card + 6*E*(2*N+1) + V.card := by
    apply (card_le_card hz).trans
    have h₁ := card_union_le s U
    have h₂ := card_union_le (s ∪ U) V
    omega
  exact le_trans (by exact_mod_cast hc : (Z.card:ℝ) ≤ s.card + 6*(E:ℝ)*(2*N+1) + V.card)
    (add_le_add le_rfl hV)

end NTL157.Shift

#print axioms NTL157.Shift.Domain.lower
#print axioms NTL157.Shift.zone_count
