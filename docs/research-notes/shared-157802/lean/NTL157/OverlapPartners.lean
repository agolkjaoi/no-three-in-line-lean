import NTL157.Frequency

/-! D5. Equal-frequency partners with distinct labels.
A frequency and the signed difference of the two candidate coordinates
determine the candidate. Each reciprocal weight therefore occurs at most
twice, one for each sign. The diagonal is excluded throughout. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Frequency
open Finset
open scoped Classical

variable {A M : ℕ}

def D (i k : Fin A × Fin A) : ℤ :=
  (i.1.val : ℤ) - i.2.val - ((k.1.val : ℤ) - k.2.val)

def partners (M : ℕ) (Q x y : ℤ) (i : Fin A × Fin A) :=
  univ.filter fun k : Fin A × Fin A =>
    frequency (M := M) Q x y i = frequency Q x y k ∧ i ≠ k

theorem D_bound (i k : Fin A × Fin A) : (D i k).natAbs ≤ 2*A := by
  unfold D
  omega

private theorem cast_fst {a b : Fin A} (hA : A ≤ M)
    (e : (a.val : ZMod M) = b.val) : a = b := by
  have h := congrArg ZMod.val e
  rw [ZMod.val_natCast_of_lt (a.isLt.trans_le hA),
    ZMod.val_natCast_of_lt (b.isLt.trans_le hA)] at h
  exact Fin.ext h

variable [Fact M.Prime] {Q x y : ℤ} (hA : A ≤ M) (hQ : (Q : ZMod M) ≠ 0)
    (hxy : (x : ZMod M) ≠ (y : ZMod M))

include hA hQ hxy

private theorem differences_determine {k l : Fin A × Fin A}
    (hf : frequency (M := M) Q x y k = frequency Q x y l)
    (he : (k.1.val : ℤ) - k.2.val = (l.1.val : ℤ) - l.2.val) : k = l := by
  have hs := congrArg (fun t : ℤ => (t : ZMod M)) he
  unfold frequency at hf
  push_cast at hf hs
  have ht := mul_left_cancel₀ hQ hf
  have hz : ((x : ZMod M) - (y : ZMod M)) * (k.1.val : ZMod M) =
      ((x : ZMod M) - (y : ZMod M)) * (l.1.val : ZMod M) := by
    calc
      _ = (k.1.val * (x : ZMod M) - k.2.val * (y : ZMod M)) -
        ((k.1.val : ZMod M) - k.2.val) * (y : ZMod M) := by ring
      _ = _ := by rw [ht,hs]; ring
  have eq := cast_fst hA (mul_left_cancel₀ (sub_ne_zero.mpr hxy) hz)
  rw [eq] at he
  exact Prod.ext eq (Fin.ext (by omega))

theorem D_pos (i : Fin A × Fin A) {k : Fin A × Fin A}
    (hk : k ∈ partners M Q x y i) : 0 < (D i k).natAbs := by
  obtain ⟨hf,hne⟩ := (mem_filter.mp hk).2
  by_contra! h
  unfold D at h
  exact hne (differences_determine hA hQ hxy hf (by omega))

theorem D_inj (i : Fin A × Fin A) :
    Set.InjOn (D i) ↑(partners M Q x y i) := by
  intro k hk l hl he
  have hf := (mem_filter.mp hk).2.1.symm.trans (mem_filter.mp hl).2.1
  unfold D at he
  exact differences_determine hA hQ hxy hf (by omega)

theorem partners_card (i : Fin A × Fin A) : (partners M Q x y i).card ≤ A := by
  have h : (x : ZMod M) ≠ 0 ∨ (y : ZMod M) ≠ 0 := by
    by_contra! hn
    exact hxy (hn.1.trans hn.2.symm)
  have hu := h.imp (fun hx => isUnit_iff_ne_zero.mpr (mul_ne_zero hQ hx))
    (fun hy => isUnit_iff_ne_zero.mpr (mul_ne_zero hQ hy))
  apply le_trans _ (fiber_bound hA (Q := Q) (x := x) (y := y) hu i)
  exact card_le_card (fun k hk => mem_filter.mpr ⟨mem_univ _, (mem_filter.mp hk).2.1⟩)

theorem partners_sum (i : Fin A × Fin A) :
    (∑ k ∈ partners M Q x y i, 1 / ((D i k).natAbs : ℝ)) ≤
      2 * ∑ t ∈ range (2*A), 1 / ((t : ℝ) + 1) := by
  let S := partners M Q x y i
  let tag := fun k => (decide (D i k < 0), (D i k).natAbs - 1)
  let f : Bool × ℕ → ℝ := fun p => 1 / ((p.2 : ℝ) + 1)
  have hinj : Set.InjOn tag ↑S := by
    intro k hk l hl he
    have hp := D_pos hA hQ hxy i hk
    have hq := D_pos hA hQ hxy i hl
    apply D_inj hA hQ hxy i hk hl
    simp only [tag, Prod.mk.injEq, decide_eq_decide] at he
    omega
  have sub : S.image tag ⊆ (univ : Finset Bool) ×ˢ range (2*A) := by
    intro t ht
    obtain ⟨k,hk,rfl⟩ := mem_image.mp ht
    refine mem_product.mpr ⟨mem_univ _,mem_range.mpr ?_⟩
    have hp := D_pos hA hQ hxy i hk
    have hq := D_bound i k
    change (D i k).natAbs - 1 < 2*A
    omega
  calc
    _ = ∑ p ∈ S.image tag, f p := by
      rw [sum_image hinj]
      refine sum_congr rfl fun k hk => ?_
      have hp := D_pos hA hQ hxy i hk
      dsimp only [f,tag]
      rw [Nat.cast_sub (by omega : 1 ≤ (D i k).natAbs), Nat.cast_one, sub_add_cancel]
    _ ≤ ∑ p ∈ (univ : Finset Bool) ×ˢ range (2*A), f p :=
      sum_le_sum_of_subset_of_nonneg sub (fun p _ _ => by unfold f; positivity)
    _ = _ := by rw [sum_product]; simp [f,two_mul]

end NTL157.Frequency

#print axioms NTL157.Frequency.D_bound
#print axioms NTL157.Frequency.D_pos
#print axioms NTL157.Frequency.D_inj
#print axioms NTL157.Frequency.partners_card
#print axioms NTL157.Frequency.partners_sum
