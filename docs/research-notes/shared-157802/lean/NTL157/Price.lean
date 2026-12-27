import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Linarith

/-!
Part F of the 1.57802 reduction. All sums are over active roles, including
roles whose rounded reference entries have become zero. Masks and all
arithmetic checks may be supplied independently of how they were generated.
-/

set_option autoImplicit false
open Finset

namespace NTL157.Price

variable {ι κ : Type*}

/-- A complete local certificate. It suffices to check the entries on the
active set. We allow real masks, which include the required prefix indicators. -/
structure Masks (E : Finset ι) (T : Finset κ) (B : ι → ι → ℝ) (K : ℝ)
    (d : κ → ℝ) (u : κ → ι → ℝ) : Prop where
  nonneg : ∀ k ∈ T, 0 ≤ d k
  entry : ∀ i ∈ E, ∀ j ∈ E, B i j = K - ∑ k ∈ T, d k * u k i * u k j

/-- Bilinear form of the unscaled price matrix. -/
def form (E : Finset ι) (B : ι → ι → ℝ) (x y : ι → ℝ) : ℝ :=
  ∑ i ∈ E, ∑ j ∈ E, x i * B i j * y j

variable {E : Finset ι} {T : Finset κ} {B : ι → ι → ℝ}
    {K : ℝ} {d : κ → ℝ} {u : κ → ι → ℝ}

theorem Masks.symmetric (cert : Masks E T B K d u) (x y : ι → ℝ) :
    form E B x y = form E B y x := by
  unfold form
  rw [sum_comm]
  refine sum_congr rfl fun j hj => sum_congr rfl fun i hi => ?_
  have h : B i j = B j i := by
    rw [cert.entry i hi j hj, cert.entry j hj i hi]
    congr 1
    exact sum_congr rfl fun k _ => by ring
  rw [h]
  ring

/-- The discount is a nonnegative sum of squares. -/
theorem Masks.expand (cert : Masks E T B K d u) (x : ι → ℝ) :
    form E B x x = K * (∑ i ∈ E, x i)^2 -
      ∑ k ∈ T, d k * (∑ i ∈ E, u k i * x i)^2 := by
  have productSq (a : ℝ) (v : ι → ℝ) :
      (∑ i ∈ E, ∑ j ∈ E, a * v i * v j) = a * (∑ i ∈ E, v i)^2 := by
    rw [sq, ← mul_assoc]
    simp only [← mul_sum, ← sum_mul]
  unfold form
  calc
    _ = ∑ i ∈ E, ∑ j ∈ E, (K * x i * x j -
          ∑ k ∈ T, d k * (u k i * x i) * (u k j * x j)) := by
      refine sum_congr rfl fun i hi => sum_congr rfl fun j hj => ?_
      rw [cert.entry i hi j hj, mul_sub, sub_mul, mul_sum, sum_mul]
      congr 1
      · ring
      · exact sum_congr rfl fun k _ => by ring
    _ = _ := by
      simp only [sum_sub_distrib]
      congr 1
      · exact productSq K x
      · rw [show (∑ i ∈ E, ∑ j ∈ E, ∑ k ∈ T, d k * (u k i * x i) * (u k j * x j)) =
            ∑ i ∈ E, ∑ k ∈ T, ∑ j ∈ E, d k * (u k i * x i) * (u k j * x j)
            from sum_congr rfl fun _ _ => sum_comm, sum_comm]
        refine sum_congr rfl fun k _ => ?_
        exact productSq (d k) (fun i => u k i * x i)

theorem Masks.zero_sum (cert : Masks E T B K d u) (x : ι → ℝ)
    (hx : ∑ i ∈ E, x i = 0) : form E B x x ≤ 0 := by
  rw [cert.expand, hx, zero_pow (by decide : (2 : ℕ) ≠ 0), mul_zero, zero_sub]
  exact neg_nonpos.mpr (sum_nonneg fun k hk => mul_nonneg (cert.nonneg k hk) (sq_nonneg _))

private theorem form_sub (E : Finset ι) (B : ι → ι → ℝ) (x h : ι → ℝ) (a b : ℝ) :
    form E B (fun i => a * x i - b * h i) (fun i => a * x i - b * h i) =
      a^2 * form E B x x - a*b * form E B x h - a*b * form E B h x +
      b^2 * form E B h h := by
  unfold form
  simp only [mul_sum, ← sum_sub_distrib, ← sum_add_distrib]
  exact sum_congr rfl fun _ _ => sum_congr rfl fun _ _ => by ring

/-- Reverse quadratic comparison. Positivity of the reference quadratic
value already implies that its coordinate sum is nonzero. -/
theorem Masks.compare (cert : Masks E T B K d u) (h J : ι → ℝ)
    (hq : 0 < form E B h h) :
    form E B h h * form E B J J ≤ form E B J h ^ 2 := by
  let a := ∑ i ∈ E, h i
  let b := ∑ i ∈ E, J i
  have ha : a ≠ 0 := fun he => hq.not_ge (cert.zero_sum h he)
  have hz := cert.zero_sum (fun i => a * J i - b * h i) (by
    rw [sum_sub_distrib, ← mul_sum, ← mul_sum]
    exact sub_eq_zero.mpr (mul_comm a b))
  rw [form_sub, cert.symmetric h J] at hz
  apply le_of_mul_le_mul_left _ (sq_pos_of_ne_zero ha)
  linarith only [mul_nonpos_of_nonneg_of_nonpos hq.le hz,
    sq_nonneg (a * form E B J h - b * form E B h h)]

/-- Reference price before rounding, indexed by role. -/
def price (E : Finset ι) (B : ι → ι → ℝ) (h : ι → ℝ) (i : ι) : ℝ :=
  ∑ j ∈ E, B i j * h j

theorem form_eq_sum (E : Finset ι) (B : ι → ι → ℝ) (J h : ι → ℝ) :
    form E B J h = ∑ i ∈ E, J i * price E B h i := by
  simp only [form, price, mul_sum, mul_assoc]

/-- The two price inequalities suffice. A positive L and the first check
already ensure positivity of the reference quadratic value. -/
theorem Masks.rounded (cert : Masks E T B K d u) (h J p : ι → ℝ)
    {F R L : ℝ} (hF : 0 < F) (hR : 0 < R) (hL : 0 < L)
    (hh : ∀ i ∈ E, 0 ≤ h i) (hJ : ∀ i ∈ E, 0 ≤ J i)
    (hB : ∀ i ∈ E, ∀ j ∈ E, 0 ≤ B i j)
    (hl : L^2 ≤ F * form E B h h)
    (hp : ∀ i ∈ E, R * price E B h i ≤ L * p i) :
    form E B J J / F ≤ ((∑ i ∈ E, J i * p i) / R)^2 := by
  have hq : 0 < form E B h h :=
    pos_of_mul_pos_right ((sq_pos_of_pos hL).trans_le hl) hF.le
  have hcross : 0 ≤ form E B J h := by
    exact sum_nonneg fun i hi => sum_nonneg fun j hj =>
      mul_nonneg (mul_nonneg (hJ i hi) (hB i hi j hj)) (hh j hj)
  have hw : R * form E B J h ≤ L * ∑ i ∈ E, J i * p i := by
    rw [form_eq_sum, mul_sum, mul_sum]
    refine sum_le_sum fun i hi => ?_
    rw [mul_left_comm R, mul_left_comm L]
    exact mul_le_mul_of_nonneg_left (hp i hi) (hJ i hi)
  rw [div_pow, div_le_div_iff₀ hF (sq_pos_of_pos hR)]
  apply le_of_mul_le_mul_left _ hq
  calc
    _ = R^2 * (form E B h h * form E B J J) := by ring
    _ ≤ R^2 * form E B J h ^ 2 :=
      mul_le_mul_of_nonneg_left (cert.compare h J hq) (sq_nonneg R)
    _ = (R * form E B J h)^2 := (mul_pow _ _ _).symm
    _ ≤ (L * ∑ i ∈ E, J i * p i)^2 :=
      pow_le_pow_left₀ (mul_nonneg hR.le hcross) hw 2
    _ = L^2 * (∑ i ∈ E, J i * p i)^2 := mul_pow _ _ _
    _ ≤ F * form E B h h * (∑ i ∈ E, J i * p i)^2 :=
      mul_le_mul_of_nonneg_right hl (sq_nonneg _)
    _ = _ := by ring

/-- A price floor allows the common part to be charged against a single
bound on the total chord. Residual bounds apply separately by role. -/
theorem upper_price {E : Finset ι} {J p V : ι → ℝ} {p₀ U : ℝ}
    (hfloor : 0 ≤ p₀) (hlow : ∀ i ∈ E, p₀ ≤ p i)
    (htotal : (∑ i ∈ E, J i) ≤ U) (hchord : ∀ i ∈ E, J i ≤ V i) :
    (∑ i ∈ E, J i * p i) ≤ p₀ * U + ∑ i ∈ E, (p i - p₀) * V i := by
  calc
    _ = p₀ * (∑ i ∈ E, J i) + ∑ i ∈ E, (p i - p₀) * J i := by
      rw [mul_sum, ← sum_add_distrib]
      exact sum_congr rfl fun _ _ => by ring
    _ ≤ _ := add_le_add (mul_le_mul_of_nonneg_left htotal hfloor)
      (sum_le_sum fun i hi => mul_le_mul_of_nonneg_left (hchord i hi) (sub_nonneg.mpr (hlow i hi)))

/-- Natural-number interface. The mask check is an addition equality
so that truncated subtraction cannot validate an oversized discount.
No inequality on actual real geometry is used except J ≥ 0. -/
theorem from_checks (E : Finset ι) (T : Finset κ)
    (B : ι → ι → ℕ) (K : ℕ) (d : κ → ℕ) (u : κ → ι → ℕ)
    (h p : ι → ℕ) (F R L : ℕ)
    (hF : 0 < F) (hR : 0 < R) (hL : 0 < L)
    (entry : ∀ i ∈ E, ∀ j ∈ E, B i j + (∑ k ∈ T, d k * u k i * u k j) = K)
    (hl : L^2 ≤ F * ∑ i ∈ E, ∑ j ∈ E, h i * B i j * h j)
    (hp : ∀ i ∈ E, R * (∑ j ∈ E, B i j * h j) ≤ L * p i)
    (J : ι → ℝ) (hJ : ∀ i ∈ E, 0 ≤ J i) :
    form E (fun i j => (B i j : ℝ)) J J / F ≤ ((∑ i ∈ E, J i * (p i : ℝ)) / R)^2 := by
  have cert : Masks E T (fun i j => (B i j : ℝ)) (K : ℝ)
      (fun k => (d k : ℝ)) (fun k i => (u k i : ℝ)) := by
    constructor
    · exact fun k _ => Nat.cast_nonneg _
    · intro i hi j hj
      rw [eq_sub_iff_add_eq]
      exact_mod_cast entry i hi j hj
  refine cert.rounded (fun i => (h i : ℝ)) J (fun i => (p i : ℝ)) (L := L)
    (by exact_mod_cast hF) (by exact_mod_cast hR) (by exact_mod_cast hL)
    (fun _ _ => Nat.cast_nonneg _) hJ (fun _ _ _ _ => Nat.cast_nonneg _) ?_ ?_
  · simp only [form]
    exact_mod_cast hl
  · intro i hi
    simp only [price]
    exact_mod_cast hp i hi

/-- Extension by zero outside the active roles. This covers both the
chord quadratic and the reference quadratic with the same support rule. -/
theorem form_restrict {S : Finset ι} (hES : E ⊆ S) (B : ι → ι → ℝ) (x y : ι → ℝ)
    (hx : ∀ i ∈ S, i ∉ E → x i = 0) (hy : ∀ i ∈ S, i ∉ E → y i = 0) :
    form S B x y = form E B x y := by
  unfold form
  symm
  calc
    _ = ∑ i ∈ E, ∑ j ∈ S, x i * B i j * y j := by
      refine sum_congr rfl fun i _ => sum_subset hES fun j hj hj' => ?_
      rw [hy j hj hj', mul_zero]
    _ = _ := by
      refine sum_subset hES fun i hi hi' => ?_
      simp [hx i hi hi']

/-- Full upper envelope with integer checks on the active matrix. Here S is
the full set of roles. Both the chord and reference vanish outside E.
No component price test is needed for a role outside the active set. -/
theorem envelope_from_checks {S E : Finset ι} (hES : E ⊆ S) (T : Finset κ)
    (B : ι → ι → ℕ) (K : ℕ) (d : κ → ℕ) (u : κ → ι → ℕ)
    (h p : ι → ℕ) (F R L : ℕ)
    (hF : 0 < F) (hR : 0 < R) (hL : 0 < L)
    (entry : ∀ i ∈ E, ∀ j ∈ E, B i j + (∑ k ∈ T, d k * u k i * u k j) = K)
    (hh : ∀ i ∈ S, i ∉ E → h i = 0)
    (hl : L^2 ≤ F * ∑ i ∈ S, ∑ j ∈ S, h i * B i j * h j)
    (hp : ∀ i ∈ E, R * (∑ j ∈ S, B i j * h j) ≤ L * p i)
    (J V : ι → ℝ) (hJ : ∀ i ∈ E, 0 ≤ J i)
    (hzero : ∀ i ∈ S, i ∉ E → J i = 0)
    (p₀ U : ℝ) (hfloor : 0 ≤ p₀) (hlow : ∀ i ∈ E, p₀ ≤ p i)
    (htotal : (∑ i ∈ S, J i) ≤ U) (hchord : ∀ i ∈ E, J i ≤ V i) :
    form S (fun i j => (B i j : ℝ) / F) J J ≤
      ((p₀ * U + ∑ i ∈ E, ((p i : ℝ) - p₀) * V i) / R)^2 := by
  have hq : (∑ i ∈ E, ∑ j ∈ E, h i * B i j * h j) =
      ∑ i ∈ S, ∑ j ∈ S, h i * B i j * h j := by
    calc
      _ = ∑ i ∈ E, ∑ j ∈ S, h i * B i j * h j := by
        refine sum_congr rfl fun i _ => sum_subset hES fun j hj hj' => ?_
        rw [hh j hj hj', mul_zero]
      _ = _ := by
        refine sum_subset hES fun i hi hi' => ?_
        simp [hh i hi hi']
  have hrow (i : ι) : (∑ j ∈ E, B i j * h j) = ∑ j ∈ S, B i j * h j :=
    sum_subset hES fun j hj hj' => by rw [hh j hj hj', mul_zero]
  have hr : 0 ≤ (R : ℝ) := Nat.cast_nonneg _
  have hd : 0 ≤ ∑ i ∈ E, J i * (p i : ℝ) :=
    sum_nonneg fun i hi => mul_nonneg (hJ i hi) (Nat.cast_nonneg _)
  rw [form_restrict hES _ J J hzero hzero]
  calc
    _ = form E (fun i j => (B i j : ℝ)) J J / F := by
      simp only [form, div_eq_mul_inv, sum_mul]
      exact sum_congr rfl fun _ _ => sum_congr rfl fun _ _ => by ring
    _ ≤ ((∑ i ∈ E, J i * (p i : ℝ)) / R)^2 := by
      apply from_checks E T B K d u h p F R L hF hR hL entry _ _ J hJ
      · rw [hq]
        exact hl
      · intro i hi
        rw [hrow]
        exact hp i hi
    _ ≤ _ := by
      apply pow_le_pow_left₀ (div_nonneg hd hr) _ 2
      apply div_le_div_of_nonneg_right _ hr
      exact upper_price (p := fun i => (p i : ℝ)) hfloor hlow
        ((sum_subset hES hzero).trans_le htotal) hchord

/-- Squaring a common barycentric upper envelope costs at most the same
barycentric combination of squares. This is the shared-bin step in Part F. -/
theorem weighted_square {α : Type*} {A : Finset α} {w y : α → ℝ} {x : ℝ}
    (hw : ∀ a ∈ A, 0 ≤ w a) (h1 : ∑ a ∈ A, w a = 1)
    (hx : 0 ≤ x) (hy : x ≤ ∑ a ∈ A, w a * y a) :
    x^2 ≤ ∑ a ∈ A, w a * (y a)^2 := by
  have hz : 0 ≤ ∑ a ∈ A, w a * (y a - x)^2 :=
    sum_nonneg fun a ha => mul_nonneg (hw a ha) (sq_nonneg _)
  have hi : (∑ a ∈ A, w a * (y a - x)^2) =
      (∑ a ∈ A, w a * (y a)^2) - 2*x*(∑ a ∈ A, w a * y a) +
        x^2 * (∑ a ∈ A, w a) := by
    simp only [mul_sum, ← sum_sub_distrib, ← sum_add_distrib]
    exact sum_congr rfl fun _ _ => by ring
  rw [hi, h1] at hz
  linarith only [hz, mul_le_mul_of_nonneg_left hy hx]

#print axioms NTL157.Price.envelope_from_checks
#print axioms NTL157.Price.weighted_square
#print axioms NTL157.Price.from_checks
#print axioms NTL157.Price.form_restrict
#print axioms NTL157.Price.Masks.rounded
#print axioms NTL157.Price.upper_price

#print axioms NTL157.Price.Masks.compare

end NTL157.Price
