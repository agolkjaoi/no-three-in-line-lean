import NTL157.Phase
import Mathlib.Algebra.Field.ZMod

/-!
# Part D5, orthogonality of different frequencies

We sum over the phase variable θ and the independent column j at fixed
pivot residual. The two affine evaluations are independent whenever
their frequency difference is a unit. No independence across three or
more candidates is needed. The application uses the exact integer windows
and the simultaneous-shift theorem from NTL157.Phase.
-/

namespace NTL157.Frequency

open Finset NTL157.Phase
open scoped Classical

variable {M : ℕ} [NeZero M]

/-- Exact factorization of the two evaluations for arbitrary test functions. -/
theorem independent {f g : ZMod M} (h : IsUnit (g-f)) (a b : ZMod M → ℝ) :
    (∑ θ, ∑ j, a (j + f * θ) * b (j + g * θ)) =
      (∑ i, a i) * (∑ k, b k) := by
  let L : ZMod M × ZMod M → ZMod M × ZMod M :=
    fun p => (p.2 + f * p.1, p.2 + g * p.1)
  have hinj : Function.Injective L := by
    rintro ⟨θ,j⟩ ⟨φ,k⟩ e
    change (j + f * θ, j + g * θ) = (k + f * φ, k + g * φ) at e
    obtain ⟨e₁,e₂⟩ := Prod.mk.inj e
    have eq : θ = φ := h.mul_left_cancel (by
      calc
        (g-f)*θ = (j+g*θ) - (j+f*θ) := by ring
        _ = (k+g*φ) - (k+f*φ) := by rw [e₁,e₂]
        _ = (g-f)*φ := by ring)
    subst φ
    exact Prod.ext rfl (add_right_cancel e₁)
  have hbij := (Fintype.bijective_iff_injective_and_card L).mpr ⟨hinj,rfl⟩
  let e := Equiv.ofBijective L hbij
  let c : ZMod M × ZMod M → ℝ := fun p => a p.1 * b p.2
  have hs := Fintype.sum_equiv e (fun p => c (L p)) c (fun _ => rfl)
  rw [← univ_product_univ, sum_product, sum_product] at hs
  rw [sum_mul]
  simp_rw [mul_sum]
  exact hs

private def weight (S : Finset (ZMod M)) (i : ZMod M) : ℝ :=
  if i ∈ S then 1 else 0

private theorem weight_sum (S : Finset (ZMod M)) :
    ∑ i, weight S i = (S.card : ℝ) := by
  simp [weight]

private theorem weight_shift (S : Finset (ZMod M)) (d : ZMod M) :
    ∑ i, weight S (i+d) = (S.card : ℝ) := by
  rw [← weight_sum]
  exact Fintype.sum_equiv (Equiv.addRight d) _ _ fun _ => rfl

/-- For any two windows and frequencies, the product of the indicators
is bounded by the first indicator. -/
private theorem pair_le (S T : Finset (ZMod M)) (f g : ZMod M) :
    (∑ θ, ∑ j, weight S (j+f*θ) * weight T (j+g*θ)) ≤
      (M : ℝ) * S.card := by
  calc
    _ ≤ ∑ θ, ∑ j, weight S (j+f*θ) := by
      refine sum_le_sum fun θ _ => sum_le_sum fun j _ => ?_
      unfold weight
      split <;> split <;> norm_num
    _ = _ := by simp_rw [weight_shift]; simp [ZMod.card]

variable {I : Type*} [Fintype I]

/-- A sum of shifted indicators, viewed as a real-valued count. -/
noncomputable def total (W : I → Finset (ZMod M)) (f : I → ZMod M) (θ j : ZMod M) : ℝ :=
  ∑ i, weight (W i) (j + f i * θ)

variable (W : I → Finset (ZMod M)) (f : I → ZMod M) {H K : ℕ}

private theorem total_sum (hw : ∀ i, (W i).card = H) :
    (∑ θ, ∑ j, total W f θ j) = (M : ℝ) * (Fintype.card I * (H : ℝ)) := by
  have h (θ : ZMod M) : (∑ j, total W f θ j) = (Fintype.card I : ℝ) * H := by
    unfold total
    rw [sum_comm]
    simp_rw [weight_shift, hw]
    simp
  simp_rw [h]
  simp [ZMod.card]

private theorem total_sq_eq :
    (∑ θ, ∑ j, (total W f θ j)^2) =
      ∑ i, ∑ k, ∑ θ, ∑ j, weight (W i) (j+f i*θ) * weight (W k) (j+f k*θ) := by
  let F (p : ZMod M × ZMod M) (x : I × I) :=
    weight (W x.1) (p.2 + f x.1 * p.1) * weight (W x.2) (p.2 + f x.2 * p.1)
  have he : (∑ p, ∑ x, F p x) = ∑ x, ∑ p, F p x := sum_comm
  simp_rw [← univ_product_univ, sum_product] at he
  unfold total
  simp_rw [pow_two, sum_mul, mul_sum]
  exact he

/-- A uniform bound K on the number of equal-frequency partners per candidate
suffices to bound the unnormalized centered second moment. -/
theorem variance_bound (hw : ∀ i, (W i).card = H)
    (hu : ∀ i k, f i ≠ f k → IsUnit (f k - f i))
    (hf : ∀ i, (univ.filter fun k => f i = f k).card ≤ K) :
    let μ := (Fintype.card I : ℝ) * H / M
    (∑ θ, ∑ j, (total W f θ j - μ)^2) ≤
      (Fintype.card I : ℝ) * K * (M * (H : ℝ)) := by
  intro μ
  have hrow (i : I) :
      (∑ k, ∑ θ, ∑ j, weight (W i) (j+f i*θ) * weight (W k) (j+f k*θ)) ≤
        (Fintype.card I : ℝ) * H^2 + K * (M * (H : ℝ)) := by
    calc
      _ ≤ ∑ k, ((H : ℝ)^2 + if f i = f k then M * (H : ℝ) else 0) := by
        refine sum_le_sum fun k _ => ?_
        split
        · have h := pair_le (W i) (W k) (f i) (f k)
          rw [hw] at h
          exact h.trans (le_add_of_nonneg_left (sq_nonneg _))
        · rename_i hne
          rw [independent (hu i k hne), weight_sum, weight_sum, hw, hw, add_zero, pow_two]
      _ ≤ _ := by
        rw [sum_add_distrib, ← sum_filter, sum_const, sum_const, nsmul_eq_mul,
          nsmul_eq_mul, card_univ]
        apply add_le_add le_rfl
        exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (hf i))
          (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))
  have hs := sum_le_sum (s := univ) (fun i _ => hrow i)
  rw [← total_sq_eq, sum_const, nsmul_eq_mul, card_univ] at hs
  have hc : (M : ℝ) * μ = (Fintype.card I : ℝ) * H :=
    mul_div_cancel₀ _ (by exact_mod_cast NeZero.ne M)
  have hx : (M : ℝ) * (M * μ^2) = (Fintype.card I : ℝ)^2 * H^2 := by
    rw [← mul_assoc, ← pow_two, ← mul_pow, hc, mul_pow]
  have hy : (M : ℝ) * (Fintype.card I * (H : ℝ)) * μ =
      (Fintype.card I : ℝ)^2 * H^2 := by
    rw [mul_comm (M : ℝ), mul_assoc, hc, ← pow_two, mul_pow]
  simp_rw [sub_sq, sum_add_distrib, sum_sub_distrib, ← sum_mul, ← mul_sum, sum_const,
    nsmul_eq_mul, card_univ, ZMod.card]
  rw [total_sum W f hw]
  linarith

/-! ## Linear tick offsets and the actual D5 windows -/

variable {A : ℕ}

/-- The frequency Q(a x − b y), reduced modulo M. -/
def frequency (Q x y : ℤ) (i : Fin A × Fin A) : ZMod M :=
  ((Q * (i.1.val * x - i.2.val * y) : ℤ) : ZMod M)

/-- Candidate windows at θ = 0. -/
noncomputable def windows (B Q X Y R : ℤ) (i : Fin A × Fin A) : Finset (ZMod M) :=
  univ.filter fun j => hit B Q X Y R j i.1 i.2

private theorem hit_shift (B Q X Y R x y : ℤ) (i : Fin A × Fin A)
    (θ j : ZMod M) :
    hit B Q (X + B*x*θ.val) (Y + B*y*θ.val) R j i.1 i.2 ↔
    j + frequency Q x y i * θ ∈ windows B Q X Y R i := by
  let z := j + frequency Q x y i * θ
  let d : ℤ := Q * (i.1.val*x - i.2.val*y)
  have he : ((z.val : ℤ) : ZMod M) = ((j.val + d*θ.val : ℤ) : ZMod M) := by
    simp [z, frequency, d]
  obtain ⟨c,hc⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp he
  let a : ℤ := Q * (i.1.val * (X + B*x*θ.val) - i.2.val * (Y + B*y*θ.val)) + B*j.val
  let b : ℤ := Q * (i.1.val * X - i.2.val * Y) + B*z.val
  have h : a = b + B*M*c := by
    unfold a b
    unfold d at hc
    linarith [congrArg (B * ·) hc]
  simp only [windows, mem_filter, mem_univ, true_and, hit]
  change (∃ k : ℤ, -R ≤ a-B*M*k ∧ a-B*M*k < R) ↔
    ∃ k : ℤ, -R ≤ b-B*M*k ∧ b-B*M*k < R
  constructor
  · rintro ⟨k, hk⟩
    refine ⟨k-c, ?_⟩
    rwa [show b-B*M*(k-c) = a-B*M*k by rw [h]; ring]
  · rintro ⟨k, hk⟩
    refine ⟨k+c, ?_⟩
    rwa [show a-B*M*(k+c) = b-B*M*k by rw [h]; ring]

theorem count_eq_total (B Q X Y R x y : ℤ) (θ j : ZMod M) :
    (count A B Q (X + B*x*θ.val) (Y + B*y*θ.val) R j : ℝ) =
      total (windows (A := A) B Q X Y R) (frequency Q x y) θ j := by
  unfold count total
  rw [natCast_card_filter]
  refine sum_congr rfl fun i _ => ?_
  unfold weight
  simp only [hit_shift]

/-- The number of phases θ failing at any shift satisfies a finite variance
bound for the actual A² candidates and arbitrary fixed pivot offsets X,Y. -/
theorem d5_variance {B Q : ℤ} (hB : 0 < B) (hQ : 0 ≤ Q) (X Y x y : ℤ)
    {r : ℕ} (hr : 2*r ≤ M)
    (hu : ∀ i k : Fin A × Fin A, frequency (M := M) Q x y i ≠ frequency Q x y k →
      IsUnit (frequency (M := M) Q x y k - frequency Q x y i))
    (hf : ∀ i : Fin A × Fin A, (univ.filter fun k : Fin A × Fin A =>
          frequency (M := M) Q x y i = frequency Q x y k).card ≤ K) :
    let μ := (A : ℝ) * A * (2 * r) / M
    let fail := univ.filter fun θ : ZMod M =>
      ¬∀ j : ZMod M, allows A B Q (X + B*x*θ.val) (Y + B*y*θ.val) (B*r) j
    (fail.card : ℝ) * (M * μ^2) ≤ (A : ℝ) * A * K * (M * (2 * (r : ℝ))) := by
  let W : Fin A × Fin A → Finset (ZMod M) := windows B Q X Y (B*r)
  have hw (i : Fin A × Fin A) : (W i).card = 2*r :=
    window_card hB (Q * (i.1.val * X - i.2.val * Y)) r hr
  have hv := variance_bound W (frequency Q x y) hw hu hf
  have hs := shift_failure_bound hB hQ A r hr univ
    (fun θ : ZMod M => X + B*x*θ.val) (fun θ => Y + B*y*θ.val)
  simp_rw [count_eq_total] at hs
  simp only [Fintype.card_prod, Fintype.card_fin, Nat.cast_mul, Nat.cast_ofNat] at hv
  exact hs.trans hv

omit [NeZero M] in
private theorem cast_inj (hA : A ≤ M) {a b : Fin A} (e : (a.val : ZMod M) = b.val) :
    a = b := by
  have h := congrArg ZMod.val e
  rw [ZMod.val_natCast_of_lt (a.isLt.trans_le hA),
    ZMod.val_natCast_of_lt (b.isLt.trans_le hA)] at h
  exact Fin.ext h

omit [NeZero M] in
private theorem frequency_eq (Q x y : ℤ) (i : Fin A × Fin A) :
    frequency (M := M) Q x y i = (Q : ZMod M) * (x : ZMod M) * (i.1.val : ZMod M) - (Q : ZMod M) * (y : ZMod M) * (i.2.val : ZMod M) := by
  unfold frequency
  push_cast
  ring

omit [NeZero M] in
/-- If one coefficient is a unit, projection onto the other coordinate is
injective on each frequency class. -/
theorem fiber_bound (hA : A ≤ M) {Q x y : ℤ}
    (hu : IsUnit ((Q : ZMod M) * (x : ZMod M)) ∨ IsUnit ((Q : ZMod M) * (y : ZMod M)))
    (i : Fin A × Fin A) :
    (univ.filter fun k : Fin A × Fin A =>
      frequency (M := M) Q x y i = frequency Q x y k).card ≤ A := by
  have hcard : (univ : Finset (Fin A)).card = A := by simp
  apply le_trans _ hcard.le
  rcases hu with h|h
  · refine card_le_card_of_injOn Prod.snd (fun _ _ => mem_univ _) ?_
    intro k hk l hl e
    have hf := (mem_filter.mp hk).2.symm.trans (mem_filter.mp hl).2
    rw [frequency_eq, frequency_eq, e] at hf
    exact Prod.ext (cast_inj hA (h.mul_left_cancel (sub_left_inj.mp hf))) e
  · refine card_le_card_of_injOn Prod.fst (fun _ _ => mem_univ _) ?_
    intro k hk l hl e
    have hf := (mem_filter.mp hk).2.symm.trans (mem_filter.mp hl).2
    rw [frequency_eq, frequency_eq, e] at hf
    exact Prod.ext e (cast_inj hA (h.mul_left_cancel (sub_right_inj.mp hf)))

/-- The finite D5 bound at λ = d/2. When r and A are positive, division by
M × A × 2r gives a failure proportion at most M / (A × 2r).
All offsets, including those of the pivot window, may be arbitrary. -/
theorem d5_half [Fact M.Prime] {B Q : ℤ} (hB : 0 < B) (hQ : 0 ≤ Q) (X Y x y : ℤ)
    (hA : A ≤ M) {r : ℕ} (hr : 2*r ≤ M)
    (hu : (Q : ZMod M) ≠ 0) (hxy : (x : ZMod M) ≠ 0 ∨ (y : ZMod M) ≠ 0) :
    let fail := univ.filter fun θ : ZMod M =>
      ¬∀ j : ZMod M, allows A B Q (X + B*x*θ.val) (Y + B*y*θ.val) (B*r) j
    fail.card * A * (2*r) ≤ M^2 := by
  intro fail
  have hunit : IsUnit ((Q : ZMod M) * (x : ZMod M)) ∨ IsUnit ((Q : ZMod M) * (y : ZMod M)) :=
    hxy.imp (fun hx => isUnit_iff_ne_zero.mpr (mul_ne_zero hu hx))
      (fun hy => isUnit_iff_ne_zero.mpr (mul_ne_zero hu hy))
  have h := d5_variance hB hQ X Y x y hr
    (fun _ _ hne => isUnit_iff_ne_zero.mpr (sub_ne_zero.mpr (Ne.symm hne)))
    (fiber_bound hA hunit)
  by_cases ha : A = 0
  · simp [ha]
  by_cases hzero : r = 0
  · simp [hzero]
  have hM : (M : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  have ha' : (0 : ℝ) < A := by exact_mod_cast Nat.pos_of_ne_zero ha
  have hr' : (0 : ℝ) < r := by exact_mod_cast Nat.pos_of_ne_zero hzero
  let μ : ℝ := A * A * (2 * (r : ℝ)) / M
  have he : M * μ = (A : ℝ) * A * (2 * (r : ℝ)) := mul_div_cancel₀ _ hM
  have hm : 0 < (A : ℝ)^3 * (2 * r) := mul_pos (pow_pos ha' _) (by linarith)
  have hb : (fail.card : ℝ) * A * (2 * r) ≤ (M : ℝ)^2 := by
    apply le_of_mul_le_mul_right _ hm
    calc
      _ = (fail.card : ℝ) * ((M : ℝ) * μ)^2 := by rw [he]; ring
      _ = ((fail.card : ℝ) * (M * μ^2)) * M := by ring
      _ ≤ ((A : ℝ) * A * A * (M * (2 * (r : ℝ)))) * M :=
        mul_le_mul_of_nonneg_right h (Nat.cast_nonneg _)
      _ = _ := by ring
  exact_mod_cast hb

#print axioms independent
#print axioms fiber_bound
#print axioms d5_variance
#print axioms d5_half

end NTL157.Frequency
