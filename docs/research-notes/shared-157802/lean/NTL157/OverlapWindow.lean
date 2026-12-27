import NTL157.Frequency
import NTL157.Cyclic

/-! Equal-frequency windows. A common column cancels on subtraction.
For fixed candidates this leaves a single affine test in the pivot tick. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Finset Frequency Phase
open scoped Classical
variable {M A : ℕ} [NeZero M]

def W (B Q X Y R : ℤ) (z : ℤ) (i : Fin A × Fin A) : Finset (ZMod M) :=
  windows B Q (X + z) (Y + z) R i

theorem W_card {B : ℤ} (hB : 0 < B) {r : ℕ} (hr : 2*r ≤ M)
    (Q X Y z : ℤ) (i : Fin A × Fin A) :
    (W (M := M) B Q X Y (B*r) z i).card = 2*r :=
  window_card hB (Q*(i.1.val*(X+z) - i.2.val*(Y+z))) r hr

def intercept (Q X Y : ℤ) (i k : Fin A × Fin A) : ℤ :=
  Q * ((i.1.val * X - i.2.val * Y) - (k.1.val * X - k.2.val * Y))

theorem necessary {B Q X Y R z d : ℤ} {i k : Fin A × Fin A}
    (hd : d = Q * ((i.1.val:ℤ)-i.2.val-((k.1.val:ℤ)-k.2.val)))
    (h : (W (M := M) B Q X Y R z i ∩ W B Q X Y R z k).Nonempty) :
    ∃ t : ℤ, -(2*R) ≤ d*z+intercept Q X Y i k - B*M*t ∧
      d*z+intercept Q X Y i k - B*M*t ≤ 2*R := by
  obtain ⟨j,hj⟩ := h
  obtain ⟨hi,hk⟩ := mem_inter.mp hj
  obtain ⟨t,h₁,h₂⟩ := (mem_filter.mp hi).2
  obtain ⟨u,h₃,h₄⟩ := (mem_filter.mp hk).2
  refine ⟨t-u,?_⟩
  rw [hd]
  unfold intercept
  constructor <;> linarith only [h₁,h₂,h₃,h₄]

/-- Count over a fixed set of ticks carrying every nonempty intersection. -/
theorem row_charge {B : ℤ} (hB : 0 < B) {r : ℕ} (hr : 2*r ≤ M)
    (Q X Y : ℤ) (i k : Fin A × Fin A) (S T : Finset ℤ)
    (h : ∀ z ∈ S, (W (M := M) B Q X Y (B*r) z i ∩ W B Q X Y (B*r) z k).Nonempty → z ∈ T) :
    (∑ z ∈ S, ((W (M := M) B Q X Y (B*r) z i ∩ W B Q X Y (B*r) z k).card:ℝ)) ≤
      (T.card:ℝ) * (2*r) := by
  let J (z : ℤ) := W (M := M) B Q X Y (B*r) z i ∩ W B Q X Y (B*r) z k
  calc
    _ = ∑ z ∈ S.filter (fun z => (J z).Nonempty), ((J z).card:ℝ) := by
      symm
      refine sum_subset (filter_subset _ _) fun z hz hn => ?_
      have he : J z = ∅ := not_nonempty_iff_eq_empty.mp (fun hh => hn (mem_filter.mpr ⟨hz,hh⟩))
      change ((J z).card:ℝ) = 0
      rw [he,card_empty,Nat.cast_zero]
    _ ≤ ∑ _z ∈ T, (2*(r:ℝ)) := by
      apply le_trans (b := ∑ z ∈ T, ((J z).card:ℝ))
      · refine sum_le_sum_of_subset_of_nonneg ?_ (fun _ _ _ => Nat.cast_nonneg _)
        intro z hz
        exact h z (mem_filter.mp hz).1 (mem_filter.mp hz).2
      · refine sum_le_sum fun z _ => ?_
        have hh : (J z).card ≤ 2*r :=
          (card_le_card inter_subset_left).trans (W_card hB hr Q X Y z i).le
        exact_mod_cast hh
    _ = _ := by simp [nsmul_eq_mul]

end NTL157.Overlap

#print axioms NTL157.Overlap.W_card
#print axioms NTL157.Overlap.necessary
#print axioms NTL157.Overlap.row_charge
