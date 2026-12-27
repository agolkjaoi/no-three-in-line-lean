import NTL157.AngleBase

/-! The axes and diagonals are exactly the exceptional height-one
directions. Outside them the dominant coordinate picks one of the
charts, and the sign of the first coordinate picks the orientation. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open GridLine Finset

variable {n : ℕ}

theorem ray_height (c : Chart) {k : Index} (hk : k ∈ slopes n) :
    ht (ray c k) = k.1 := by
  have hh := (mem_slopes.mp hk).2.2.2.1.le
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;> simp [ray,ht,max_eq_left hh,max_eq_right hh]

theorem ray_cover {d : Dir} (hd : d ∈ dirs 0 n) (hs : ht d ≠ 1) :
    ∃ c : Chart, ∃ k ∈ slopes n, ray c k = d := by
  obtain ⟨hg,_,hn⟩ := mem_dirs.mp hd
  have hc := hg.1
  rw [Int.isCoprime_iff_gcd_eq_one, Int.gcd_def, ← Nat.coprime_iff_gcd_eq_one] at hc
  have h₂ : 0 ≤ d.2 := by rcases hg.2 with h|h <;> omega
  unfold ht at hs hn
  have h₁ : 1 ≤ d.1.natAbs := by
    by_contra! hh
    have he : d.1.natAbs = 0 := by omega
    have : d.2.natAbs = 1 := by simpa [Nat.coprime_iff_gcd_eq_one,he] using hc
    omega
  have h₃ : 1 ≤ d.2.natAbs := by
    by_contra! hh
    have he : d.2.natAbs = 0 := by omega
    have : d.1.natAbs = 1 := by simpa [Nat.coprime_iff_gcd_eq_one,he] using hc
    omega
  rcases lt_trichotomy d.1.natAbs d.2.natAbs with h|h|h
  · refine ⟨(false,decide (d.1 < 0)),(d.2.natAbs,d.1.natAbs),
      mem_slopes.mpr ⟨h₃,by simpa [max_eq_right h.le] using hn,h₁,h,hc.symm⟩,?_⟩
    apply Prod.ext <;> simp [ray]
    · split
      · rename_i hx
        rw [abs_of_neg hx,neg_neg]
      · rename_i hx
        rw [abs_of_nonneg (not_lt.mp hx)]
    · omega
  · have : d.2.natAbs = 1 := by simpa [Nat.coprime_iff_gcd_eq_one,h] using hc
    omega
  · refine ⟨(true,decide (d.1 < 0)),(d.1.natAbs,d.2.natAbs),
      mem_slopes.mpr ⟨h₁,by simpa [max_eq_left h.le] using hn,h₃,h,hc⟩,?_⟩
    apply Prod.ext <;> simp [ray]
    · split
      · rename_i hx
        rw [abs_of_neg hx,neg_neg]
      · rename_i hx
        rw [abs_of_nonneg (not_lt.mp hx)]
    · omega

end NTL157.Angle

#print axioms NTL157.Angle.ray_height
#print axioms NTL157.Angle.ray_cover
