import NTL157.AngleRule
import NTL157.AngleRun

/-! A radial pair contributes one slope interval. We can restrict the
required endpoints to the finite set of primitive slopes on the board. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

def pulse (P : ℝ → Prop) (t : ℝ) : ℝ := if P t then 1 else 0

def Interval (P : ℝ → Prop) : Prop :=
  ∀ a b c : ℝ, 0 < a → a ≤ b → b ≤ c → c < 1 → P a → P c → P b

def knots (n : ℕ) := (slopes n).image slope

variable {n : ℕ} {P R : ℝ → Prop}

theorem Interval.both (h : Interval P) (g : Interval R) :
    Interval (fun t => P t ∧ R t) :=
  fun a b c ha hb hc hd he hf => ⟨h a b c ha hb hc hd he.1 hf.1,
    g a b c ha hb hc hd he.2 hf.2⟩

theorem knots_inside {t : ℝ} (ht : t ∈ knots n) : 0 < t ∧ t < 1 := by
  obtain ⟨k,hk,rfl⟩ := mem_image.mp ht
  exact slope_inside hk

theorem hull (h : Interval P) (he : ∃ t ∈ knots n, P t) :
    ∃ a ∈ knots n, ∃ b ∈ knots n, a ≤ b ∧
      (∀ t ∈ knots n, pulse P t ≤ cover a b t) ∧ (∀ t, cover a b t ≤ pulse P t) := by
  let S := (knots n).filter P
  have hn : S.Nonempty := by
    obtain ⟨t,ht,hp⟩ := he
    exact ⟨t,mem_filter.mpr ⟨ht,hp⟩⟩
  have ha := mem_filter.mp (S.min'_mem hn)
  have hb := mem_filter.mp (S.max'_mem hn)
  refine ⟨_,ha.1,_,hb.1,S.min'_le _ (S.max'_mem hn),?_,?_⟩
  · intro t ht
    unfold pulse cover
    split
    · rename_i hp
      have hs : t ∈ S := mem_filter.mpr ⟨ht,hp⟩
      rw [if_pos ⟨S.min'_le _ hs,S.le_max' _ hs⟩]
    · split <;> norm_num
  · intro t
    unfold cover pulse
    split
    · rename_i ht
      rw [if_pos (h _ t _ (knots_inside ha.1).1 ht.1 ht.2
        (knots_inside hb.1).2 ha.2 hb.2)]
    · split <;> norm_num

theorem pulse_nn (P : ℝ → Prop) (t : ℝ) : 0 ≤ pulse P t := by
  unfold pulse; split <;> norm_num

theorem primitive_mono (n : ℕ) (β : ℝ) {f g : ℝ → ℝ}
    (h : ∀ t ∈ knots n, f t ≤ g t) : primitive n β f ≤ primitive n β g :=
  sum_le_sum fun _ hk => div_le_div_of_nonneg_right
    (h _ (mem_image_of_mem _ (mem_filter.mp hk).1)) (sq_nonneg _)

end NTL157.Angle

#print axioms NTL157.Angle.Interval.both
#print axioms NTL157.Angle.hull
#print axioms NTL157.Angle.primitive_mono
