import NTL157.ExceptionAvg
import NTL157.Kernel

/-! Removing exceptional codes in D4. For equal periods the discrepancy
bound pays for the entire pair and the mesh error. For distinct periods
a bound on the unconditional mean suffices for every label. -/
set_option autoImplicit false
noncomputable section

namespace NTL157.Exceptional

theorem peak_one (p b : ℕ) : 1 ≤ peak p b :=
  le_add_of_nonneg_right (by positivity)

/-- The first window alone is long enough. The second needs only positive
radius. No location or distributional assumption on w is involved. -/
theorem kernel_peak {n G R T b p : ℕ} (hn : 2 ≤ n) (hG : 0 < G)
    (hp : 0 < p) (hr : 0 < R) (ht : 0 < T) (hb : 0 < b) (hw : G ≤ p*R)
    (w : ℤ) :
    Kernel.D (G*p) (b*R) T w + 4/(n:ℝ)^8 ≤ 2 * peak p b := by
  have hm : 0 < (↑(max (b*R) T) : ℝ) :=
    Nat.cast_pos.mpr ((Nat.mul_pos hb hr).trans_le (le_max_left _ _))
  have h := (le_abs_self _).trans
    (Kernel.discrepancy (Nat.mul_pos hG hp) (Nat.mul_pos hb hr) ht w)
  have hd : ((G*p:ℕ):ℝ) / (2*↑(max (b*R) T):ℝ) ≤ (p:ℝ)^2/b := by
    rw [div_le_div_iff₀ (by positivity) (by positivity)]
    exact_mod_cast (show G*p*b ≤ p^2*(2*max (b*R) T) from calc
      _ ≤ p*R*p*b := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ hw)
      _ = p^2*(b*R) := by ring
      _ ≤ _ := Nat.mul_le_mul_left _ (by omega))
  have he : 4/(n:ℝ)^8 ≤ 1 := by
    have h₂ : (2:ℝ) ≤ n := by exact_mod_cast hn
    have h₈ := pow_le_pow_left₀ (by norm_num) h₂ 8
    apply (div_le_one (show 0 < (n:ℝ)^8 by linarith only [h₈])).mpr
    linarith
  have hk := peak_one p b
  unfold peak at hk ⊢
  linarith only [h,hd,he,hk]

/-- The two exceptional tests supply the missing coprimalities of
the rescaled slopes, even for signed i. -/
theorem cross_coprime {n p q : ℕ} {c : Index} (hp : p.Prime) (hq : q.Prime)
    (hne : p ≠ q) (hi : Short.Primitive n c.1 c.2.1)
    (left : ¬ Bad p c) (right : ¬ Bad q c) :
    IsCoprime (c.2.1*q) ((c.1:ℤ)*p) := by
  have h₁ : c.2.1.natAbs.Coprime c.1 := by
    simpa only [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,Int.natAbs_natCast,
      Nat.Coprime] using hi.reduced.symm
  have h₂ : c.2.1.natAbs.Coprime p :=
    (hp.coprime_iff_not_dvd.mpr fun h => left (Or.inr (Or.inl (Or.inl h)))).symm
  have h₃ : q.Coprime c.1 :=
    hq.coprime_iff_not_dvd.mpr fun h => right (Or.inl h)
  have h₄ : q.Coprime p :=
    hq.coprime_iff_not_dvd.mpr fun h => hne ((Nat.prime_dvd_prime_iff_eq hq hp).mp h).symm
  rw [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,← Nat.coprime_iff_gcd_eq_one]
  simp only [Int.natAbs_mul,Int.natAbs_natCast,Nat.coprime_mul_iff_left,
    Nat.coprime_mul_iff_right]
  exact ⟨⟨h₁,h₃⟩,h₂,h₄⟩

end NTL157.Exceptional

namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}

/-- All labels pass the exceptional tests for a retained code satisfying
the unconditional product bound. -/
theorem kept_cross (h : a.Parameters r) (hc : c ∈ a.keep x)
    (ha : Partner.avg (a.site x) (fun u t => a.codeMean x u t c) ≤
      (a.site (first x c)).b * (a.site (last x c)).b) (j : Fin a.q) :
    ¬ Bad (a.layout.p j) c := by
  intro he
  refine (a.kept hc).2 j ⟨he,(ha.trans (a.unit_bound h _ _)).trans ?_⟩
  have h₀ : 0 ≤ Exceptional.unit n := by unfold Exceptional.unit; positivity
  have h₁ := peak_one (a.layout.p j) c.1
  linarith only [h₀,mul_le_mul_of_nonneg_left h₁ h₀]

/-- For equal periods, the first window and the pointwise mesh estimate
suffice to exclude the exceptional alternatives at this prime. -/
theorem kept_same (h : a.Parameters r) (hc : c ∈ a.keep x) (j : Fin a.q)
    {G R S : ℕ} (hn : 2 ≤ n) (hp : 0 < a.layout.p j) (hG : 0 < G)
    (hr : 0 < R) (hs : 0 < S) (hw : G ≤ a.layout.p j * R)
    (w : ZMod L → E → ℤ)
    (ha : ∀ u ∈ (a.site x).window, ∀ t, a.codeMean x u t c ≤
      (a.site (first x c)).b * (a.site (last x c)).b *
        (Kernel.D (G*a.layout.p j) (c.1*R) (c.2.1.natAbs*S) (w u t) + 4/(n:ℝ)^8)) :
    ¬ Bad (a.layout.p j) c := by
  intro he
  have hv := a.valid_code (a.kept hc).1
  have ht := Nat.mul_pos (num_bounds hv.2.1).1.1 hs
  refine (a.kept hc).2 j ⟨he,Partner.avg_le _ (by unfold Exceptional.unit peak; positivity) ?_⟩
  intro u hu t
  refine (ha u hu t).trans ?_
  have hz := mul_nonneg (a.site (first x c)).nonneg (a.site (last x c)).nonneg
  refine (mul_le_mul_of_nonneg_left (kernel_peak hn hG hp hr ht hv.1.1 hw (w u t)) hz).trans ?_
  rw [← mul_assoc,mul_comm _ 2,mul_assoc]
  exact mul_le_mul_of_nonneg_left
    (mul_le_mul_of_nonneg_right (a.unit_bound h _ _) (by unfold peak; positivity)) (by norm_num)

end NTL157.GridLine.Design

#print axioms NTL157.Exceptional.peak_one
#print axioms NTL157.Exceptional.kernel_peak
#print axioms NTL157.Exceptional.cross_coprime
#print axioms NTL157.GridLine.Design.kept_cross
#print axioms NTL157.GridLine.Design.kept_same
