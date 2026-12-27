import NTL157.ShortSupport
import NTL157.OverlapTicks

/-!
# D4. The tick mean for three equal labels

Write R = r+s and B = min(G,|k|V). After strict deletion, G ≤ R+B.
On the support, discrepancy bounds R times the kernel by 2R+B.
Charge 2R to every tick and B only to the supported ones. The two
arguments of the minimum handle the two terms in the support count.
No comparison of the two half-widths with G/3 is needed.
-/

set_option autoImplicit false
namespace NTL157.Partner
open Finset
open scoped Classical

variable {G V r s : ℕ} {k : ℤ}

private theorem scaled_kernel (hg : 0 < G) (hr : 0 < r) (hs : 0 < s)
    {B : ℕ} (hb : G ≤ r+s+B) (w : ℤ) :
    Kernel.D G r s w * ((r+s : ℕ) : ℝ) ≤ 2*((r+s : ℕ) : ℝ) + B := by
  have hR : (0 : ℝ) < ((r+s : ℕ) : ℝ) := by positivity
  have hW : ((r+s : ℕ) : ℝ) ≤ 2*((max r s : ℕ) : ℝ) := by
    exact_mod_cast (show r+s ≤ 2*max r s by omega)
  have hd := (abs_le.mp (Kernel.discrepancy hg hr hs w)).2.trans
    (div_le_div_of_nonneg_left (Nat.cast_nonneg _) hR hW)
  have hl := (le_div_iff₀ hR).mp hd
  have hbg : (G : ℝ) ≤ ((r+s : ℕ) : ℝ)+B := by exact_mod_cast hb
  linarith only [hl, hbg]

private theorem support_payment {G R V k B n : ℝ}
    (hg : 0 < G) (hr : 0 ≤ R) (hv : 0 ≤ V) (hk : 0 < k)
    (hb : 0 ≤ B) (hgB : B ≤ G) (hkB : B ≤ k*V)
    (hn : n ≤ 9*(V*R/G + R/k)) :
    n*B ≤ 18*V*R := by
  calc
    n*B ≤ 9*(V*R/G+R/k)*B := mul_le_mul_of_nonneg_right hn hb
    _ = 9*(V*R/G*B + R/k*B) := by ring
    _ ≤ 9*(V*R/G*G + R/k*(k*V)) := by
      exact mul_le_mul_of_nonneg_left
        (add_le_add (mul_le_mul_of_nonneg_left hgB (by positivity))
          (mul_le_mul_of_nonneg_left hkB (by positivity))) (by norm_num)
    _ = 18*V*R := by field_simp; ring

/-- Uniform even in an arbitrary affine offset and for either nonzero sign
of the step. The mesh condition is used only in the support count. -/
theorem affine_mean (hg : 0 < G) (hv : 0 < V) (hr : 0 < r) (hs : 0 < s)
    (hk : k ≠ 0) (hmesh : k.natAbs ≤ r+s) (hnd : G ≤ r+s+k.natAbs*V) (c : ℤ) :
    (∑ z ∈ Cyclic.ticks V, Kernel.D G r s (k*z+c)) / (2*(V:ℝ)) ≤ 11 := by
  let R := r+s
  let B := min G (k.natAbs*V)
  let F (z : ℤ) := Kernel.D G r s (k*z+c)
  let S := (Cyclic.ticks V).filter fun z => 0 < F z
  have hG : G ≤ r+s+B := by unfold B; omega
  have hR : (0 : ℝ) < R := by unfold R; positivity
  have hK : (0 : ℝ) < k.natAbs := by exact_mod_cast (Int.natAbs_pos.mpr hk)
  have hcard : (S.card : ℝ) ≤ 2*(V : ℝ) := by
    have hle := card_le_card (show S ⊆ Cyclic.ticks V from filter_subset _ _)
    rw [Cyclic.card_ticks] at hle
    exact_mod_cast hle
  have hcost : (S.card : ℝ) * B ≤ 18*(V : ℝ)*R := by
    refine support_payment (G := G) (by positivity) hR.le (by positivity) hK
      (Nat.cast_nonneg _) (Nat.cast_le.mpr (min_le_left _ _)) ?_ ?_
    · exact_mod_cast (show B ≤ k.natAbs*V from min_le_right _ _)
    · apply le_trans _ (Overlap.ticks_bound (V := V) hk hg hmesh c)
      apply Nat.cast_le.mpr
      apply card_le_card
      intro z hz
      obtain ⟨hmem,hpos⟩ := mem_filter.mp hz
      obtain ⟨t,ht⟩ := Short.support hpos
      exact mem_filter.mpr ⟨hmem, t, abs_le.mp (by rw [Nat.cast_add]; exact ht)⟩
  have he : ∑ z ∈ S, F z = ∑ z ∈ Cyclic.ticks V, F z := by
    refine sum_subset (filter_subset _ _) ?_
    intro z hz hn
    exact le_antisymm (le_of_not_gt (fun h => hn (mem_filter.mpr ⟨hz,h⟩)))
      (by unfold F Kernel.D; positivity)
  change (∑ z ∈ Cyclic.ticks V, F z) / (2*(V:ℝ)) ≤ 11
  rw [← he, div_le_iff₀ (by positivity : 0 < 2*(V : ℝ))]
  apply le_of_mul_le_mul_right _ hR
  calc
    _ = ∑ z ∈ S, F z * (R : ℝ) := sum_mul _ _ _
    _ ≤ ∑ _z ∈ S, (2*(R : ℝ)+B) :=
      sum_le_sum fun z _ => scaled_kernel hg hr hs hG (k*z+c)
    _ = S.card * (2*(R : ℝ)) + S.card * (B : ℝ) := by
      rw [sum_const, nsmul_eq_mul, mul_add]
    _ ≤ 2*(V : ℝ)*(2*R) + 18*V*R := add_le_add
      (mul_le_mul_of_nonneg_right hcard (by positivity)) hcost
    _ = _ := by ring

/-- Specialize to a positive step and zero affine offset for D4. -/
theorem common_mean (hg : 0 < G) (hv : 0 < V) (hr : 0 < r) (hs : 0 < s)
    (hk : 0 < k) (hmesh : k.natAbs ≤ r+s) (hnd : G ≤ r+s+k.natAbs*V) :
    (∑ z ∈ Cyclic.ticks V, Kernel.D G r s (k*z)) / (2*(V:ℝ)) ≤ 40 := by
  have h := affine_mean hg hv hr hs hk.ne' hmesh hnd 0
  simp only [add_zero] at h
  exact h.trans (by norm_num)

end NTL157.Partner

#print axioms NTL157.Partner.affine_mean
#print axioms NTL157.Partner.common_mean
