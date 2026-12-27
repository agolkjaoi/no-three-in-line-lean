import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# A deterministic score for a finite sweep

This is the local comparison and terminal selection argument of Part E.
At each comparison the value on a trial is 0 or 1. The parameter p provides
the two weights used for comparison. No probability space of paths is needed.
-/

noncomputable section

namespace NTL157.Score

def average (p x y : ℝ) : ℝ := (1 - p) * x + p * y

lemma denom_pos {p c : ℝ} (hp : 0 ≤ p) (hp1 : p < 1) (hc : c ≤ 1) :
    0 < 1 - c*p :=
  sub_pos.mpr ((mul_le_of_le_one_left hp hc).trans_lt hp1)

def factor (p c x : ℝ) : ℝ := (1 - c*x) / (1 - c*p)

lemma factor_average {p c : ℝ} (hp : 0 ≤ p) (hp1 : p < 1) (hc : c ≤ 1) :
    average p (factor p c 0) (factor p c 1) = 1 := by
  unfold average factor
  rw [← mul_div_assoc, ← mul_div_assoc, ← add_div,
    div_eq_one_iff_eq (denom_pos hp hp1 hc).ne']
  ring

lemma factor_nonneg {p c x : ℝ} (hp : 0 ≤ p) (hp1 : p < 1)
    (hc : c ≤ 1) (hx : 0 ≤ x) (hx1 : x ≤ 1) :
    0 ≤ factor p c x :=
  div_nonneg (sub_nonneg.mpr ((mul_le_of_le_one_left hx hc).trans hx1))
    (denom_pos hp hp1 hc).le

/-- No discount for one or zero live updates. -/
def discount (p : ℝ) (n : ℕ) : ℝ := if n < 2 then 1 else (1-p)^n

variable {ι : Type*}

/-- s lists just the live factors receiving positive coefficients. -/
def growth (p : ℝ) (s : Finset ι) (c : ι → ℝ) (x : ℝ) : ℝ :=
  discount p s.card * ∏ i ∈ s, factor p (c i) x

lemma growth_many {p x : ℝ} {s : Finset ι} {c : ι → ℝ}
    (hp : 0 ≤ p) (hp1 : p < 1)
    (hc : ∀ i ∈ s, 0 ≤ c i ∧ c i ≤ 1) (hs : 2 ≤ s.card)
    (hx : 0 ≤ x) (hx1 : x ≤ 1) : growth p s c x ≤ 1 := by
  unfold growth discount
  rw [if_neg (not_lt.mpr hs), ← Finset.prod_const, ← Finset.prod_mul_distrib]
  refine Finset.prod_le_one (fun i hi => mul_nonneg (sub_nonneg.mpr hp1.le)
    (factor_nonneg hp hp1 (hc i hi).2 hx hx1)) ?_
  intro i hi
  unfold factor
  rw [← mul_div_assoc, div_le_one (denom_pos hp hp1 (hc i hi).2)]
  calc
    _ ≤ 1 - p := mul_le_of_le_one_right (sub_nonneg.mpr hp1.le)
      (sub_le_self _ (mul_nonneg (hc i hi).1 hx))
    _ ≤ _ := sub_le_sub_left (mul_le_of_le_one_left hp (hc i hi).2) _

lemma growth_success {p : ℝ} {s : Finset ι} {c : ι → ℝ}
    (hp : 0 ≤ p) (hp1 : p < 1)
    (hc : ∀ i ∈ s, 0 ≤ c i ∧ c i ≤ 1) : growth p s c 1 ≤ 1 := by
  by_cases hs : 2 ≤ s.card
  · exact growth_many hp hp1 hc hs zero_le_one le_rfl
  rw [growth, discount, if_pos (not_le.mp hs), one_mul]
  refine Finset.prod_le_one
    (fun i hi => factor_nonneg hp hp1 (hc i hi).2 zero_le_one le_rfl) ?_
  intro i hi
  rw [factor, div_le_one (denom_pos hp hp1 (hc i hi).2)]
  exact sub_le_sub_left (mul_le_mul_of_nonneg_left hp1.le (hc i hi).1) _

theorem growth_average {p : ℝ} {s : Finset ι} {c : ι → ℝ}
    (hp : 0 ≤ p) (hp1 : p < 1) (hc : ∀ i ∈ s, 0 ≤ c i ∧ c i ≤ 1) :
    average p (growth p s c 0) (growth p s c 1) ≤ 1 := by
  by_cases hs : 2 ≤ s.card
  · unfold average
    have h0 := mul_le_of_le_one_right (sub_nonneg.mpr hp1.le)
      (growth_many hp hp1 hc hs (x := 0) le_rfl zero_le_one)
    have h1 := mul_le_of_le_one_right hp (growth_success hp hp1 hc)
    linarith
  by_cases he : s.card = 0
  · rw [Finset.card_eq_zero.mp he]
    simp [average, growth, discount]
  obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp (show s.card = 1 by omega)
  simpa [growth, discount] using (factor_average hp hp1 (hc i (by simp)).2).le

/-- A marked trial replaces its pre-trial factor p by the actual outcome.
Upper bounds allow either branch to erase factors at a freeze. -/
theorem product_step {p base y₀ y₁ : ℝ} {s : Finset ι} {c : ι → ℝ}
    (hp : 0 ≤ p) (hp1 : p < 1) (hb : 0 ≤ base)
    (hc : ∀ i ∈ s, 0 ≤ c i ∧ c i ≤ 1) (marked : Bool)
    (h₀ : y₀ ≤ if marked then 0 else base * growth p s c 0)
    (h₁ : y₁ ≤ base * growth p s c 1) :
    average p y₀ y₁ ≤ if marked then base*p else base := by
  have h1 := mul_le_mul_of_nonneg_left h₁ hp
  cases marked
  · simp only [Bool.false_eq_true, ↓reduceIte] at h₀ ⊢
    have h0 := mul_le_mul_of_nonneg_left h₀ (sub_nonneg.mpr hp1.le)
    have h := mul_le_of_le_one_right hb (growth_average hp hp1 hc)
    unfold average at *
    linarith
  · simp only [↓reduceIte] at h₀ ⊢
    have h0 := mul_nonpos_of_nonneg_of_nonpos (sub_nonneg.mpr hp1.le) h₀
    have h := mul_le_mul_of_nonneg_left
      (mul_le_of_le_one_right hb (growth_success hp hp1 hc)) hp
    unfold average
    linarith

/-- A complete list is indexed with multiplicity. Applying this to the list
collection at one root and alarm gives the local inequality for (E3). -/
theorem penalty_step {p w : ℝ} {f f₀ f₁ : ι → ℝ} {s : Finset ι}
    (hw : 0 ≤ w) (h : ∀ i ∈ s, average p (f₀ i) (f₁ i) ≤ f i) :
    average p (w * ∑ i ∈ s, f₀ i) (w * ∑ i ∈ s, f₁ i) ≤ w * ∑ i ∈ s, f i := by
  have hh := mul_le_mul_of_nonneg_left (Finset.sum_le_sum h) hw
  unfold average at *
  rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum] at hh
  linarith

lemma average_choose {p x y z : ℝ} (hp : 0 ≤ p) (hp1 : p ≤ 1)
    (h : z ≤ average p x y) : z ≤ x ∨ z ≤ y := by
  unfold average at h
  rcases le_total x y with hxy | hyx
  · right
    linarith [mul_le_mul_of_nonneg_left hxy (sub_nonneg.mpr hp1)]
  · left
    linarith [mul_le_mul_of_nonneg_left hyx hp]

variable {S : Type*}

/-- Follow a score-nondecreasing branch until no comparisons remain.
A skip may be represented by two copies of the same successor. -/
theorem choose_terminal (V : S → Prop) (rank : S → ℕ) (score : S → ℝ)
    (s₀ : S) (h₀ : V s₀)
    (hstep : ∀ s, V s → 0 < rank s →
      ∃ a, V a ∧ rank a < rank s ∧ score s ≤ score a) :
    ∃ t, V t ∧ rank t = 0 ∧ score s₀ ≤ score t := by
  suffices ∀ n s, V s → rank s ≤ n →
      ∃ t, V t ∧ rank t = 0 ∧ score s ≤ score t from
    this (rank s₀) s₀ h₀ le_rfl
  intro n
  induction n with
  | zero =>
    intro s hs he
    exact ⟨s, hs, Nat.eq_zero_of_le_zero he, le_rfl⟩
  | succ n ih =>
    intro s hs he
    by_cases h : rank s = 0
    · exact ⟨s, hs, h, le_rfl⟩
    obtain ⟨a, ha, hra, hsa⟩ := hstep s hs (Nat.pos_of_ne_zero h)
    obtain ⟨t, ht, hrt, hat⟩ := ih a ha (by omega)
    exact ⟨t, ht, hrt, hsa.trans hat⟩

/-- Finite score reduction for Part E. The validity predicate can include the
actual set of successes and its legality. The incidence and witness estimates
are inputs, in particular the terminal coverage and the initial cost. -/
theorem sweep_bound {I : Type*} (V : S → Prop) (rank : S → ℕ)
    (gross wins : S → ℝ) (records : Finset I) (pay : S → I → ℝ)
    (s₀ : S) (M σ : ℝ)
    (h₀ : V s₀) (hg : M ≤ gross s₀) (hc : ∑ i ∈ records, pay s₀ i ≤ σ*M)
    (hterm : ∀ s, V s → rank s = 0 → gross s ≤ wins s + ∑ i ∈ records, pay s i)
    (hstep : ∀ s, V s → 0 < rank s →
      ∃ a b p, V a ∧ V b ∧ rank a < rank s ∧ rank b < rank s ∧ 0 ≤ p ∧ p ≤ 1 ∧
        gross s ≤ average p (gross a) (gross b) ∧
        ∀ i ∈ records, average p (pay a i) (pay b i) ≤ pay s i) :
    ∃ t, V t ∧ rank t = 0 ∧ (1 - σ)*M ≤ wins t := by
  let score (s : S) := gross s - ∑ i ∈ records, pay s i
  have step : ∀ s, V s → 0 < rank s →
      ∃ a, V a ∧ rank a < rank s ∧ score s ≤ score a := by
    intro s hs he
    obtain ⟨a, b, p, ha, hb, hra, hrb, hp, hp1, hG, hP⟩ := hstep s hs he
    have hsum := Finset.sum_le_sum hP
    have h : score s ≤ average p (score a) (score b) := by
      unfold score average
      unfold average at hsum hG
      rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum] at hsum
      linarith only [hsum, hG]
    rcases average_choose hp hp1 h with hx | hx
    · exact ⟨a, ha, hra, hx⟩
    · exact ⟨b, hb, hrb, hx⟩
  obtain ⟨t, ht, hrt, hst⟩ := choose_terminal V rank score s₀ h₀ step
  refine ⟨t, ht, hrt, ?_⟩
  unfold score at hst
  linarith only [hterm t ht hrt, hg, hc, hst]

/-! ## Prefix bounds for the list penalties

The prefix type may store ordered blocks, so different witnesses with equal
values are still counted separately. Only conditions along the chosen tree
down to depth k are required. An empty set of continuations is allowed. -/

/-- Sum a leaf function over the complete lists extending a prefix. -/
def total (children : S → Finset S) (f : S → ℝ) : ℕ → S → ℝ
  | 0, x => f x
  | n + 1, x => ∑ y ∈ children x, total children f n y

/-- Test node conditions only at proper prefixes and leaf conditions only at
complete lists. -/
def throughout (children : S → Finset S) (node leaf : S → Prop) : ℕ → S → Prop
  | 0, x => leaf x
  | n + 1, x => node x ∧ ∀ y ∈ children x, throughout children node leaf n y

variable {children : S → Finset S} {k : ℕ} {root : S}

/-- List products may already include the scale used to charge their root.
In particular this statement transfers local inequalities straight to a
scaled penalty when f, f₀, f₁ include that common scale. -/
theorem total_step {p : ℝ} {f f₀ f₁ : S → ℝ}
    (h : throughout children (fun _ => True)
      (fun x => average p (f₀ x) (f₁ x) ≤ f x) k root) :
    average p (total children f₀ k root) (total children f₁ k root) ≤
      total children f k root := by
  induction k generalizing root with
  | zero => exact h
  | succ k ih =>
    have hs := Finset.sum_le_sum (s := children root) fun y hy => ih (h.2 y hy)
    unfold average at hs
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum] at hs
    exact hs

/-- Here w is the deterministic prefix mass product. -/
theorem total_upper {M : ℝ} {w f : S → ℝ} (hM : 0 ≤ M)
    (h : throughout children (fun x => ∑ y ∈ children x, w y ≤ M * w x)
      (fun x => f x ≤ w x) k root) :
    total children f k root ≤ M^k * w root := by
  induction k generalizing root with
  | zero =>
    rw [pow_zero, one_mul]
    exact h
  | succ k ih =>
    calc
      total children f (k+1) root ≤ ∑ y ∈ children root, M^k * w y :=
        Finset.sum_le_sum fun y hy => ih (h.2 y hy)
      _ = M^k * ∑ y ∈ children root, w y := (Finset.mul_sum ..).symm
      _ ≤ M^k * (M * w root) := mul_le_mul_of_nonneg_left h.1 (pow_nonneg hM k)
      _ = M^(k+1) * w root := by rw [pow_succ, mul_assoc]

/-- On the alarm event w is the realized product including the frozen root.
The complete discounted product f may lose a factor bounded by scale. -/
theorem total_lower {a scale : ℝ} {w f : S → ℝ} (ha : 0 ≤ a)
    (h : throughout children (fun x => a * w x ≤ ∑ y ∈ children x, w y)
      (fun x => w x ≤ scale * f x) k root) :
    a^k * w root ≤ scale * total children f k root := by
  induction k generalizing root with
  | zero =>
    rw [pow_zero, one_mul]
    exact h
  | succ k ih =>
    calc
      a^(k+1) * w root = a^k * (a * w root) := by rw [pow_succ, mul_assoc]
      _ ≤ a^k * ∑ y ∈ children root, w y := mul_le_mul_of_nonneg_left h.1 (pow_nonneg ha k)
      _ = ∑ y ∈ children root, a^k * w y := Finset.mul_sum ..
      _ ≤ ∑ y ∈ children root, scale * total children f k y :=
        Finset.sum_le_sum fun y hy => ih (h.2 y hy)
      _ = scale * total children f (k+1) root := (Finset.mul_sum ..).symm

/-- E3 with scale = exp J. -/
def penalty (children : S → Finset S) (f : S → ℝ) (k : ℕ) (root : S)
    (m scale a : ℝ) : ℝ :=
  m * scale / a^k * total children f k root

theorem penalty_initial {a M scale m : ℝ} {w f : S → ℝ}
    (ha : 0 < a) (hM : 0 ≤ M) (hm : 0 ≤ m) (hscale : 0 ≤ scale) (hw : w root = 1)
    (h : throughout children (fun x => ∑ y ∈ children x, w y ≤ M * w x)
      (fun x => f x ≤ w x) k root) :
    penalty children f k root m scale a ≤ m * scale * (M/a)^k := by
  have h' := total_upper hM h
  rw [hw, mul_one] at h'
  unfold penalty
  calc
    _ ≤ m * scale / a^k * M^k := mul_le_mul_of_nonneg_left h'
      (div_nonneg (mul_nonneg hm hscale) (pow_nonneg ha.le k))
    _ = _ := by rw [div_pow, div_mul_eq_mul_div, mul_div_assoc]

theorem penalty_cover {a scale m : ℝ} {w f : S → ℝ} (ha : 0 < a) (hm : 0 ≤ m)
    (h : throughout children (fun x => a * w x ≤ ∑ y ∈ children x, w y)
      (fun x => w x ≤ scale * f x) k root) :
    m * w root ≤ penalty children f k root m scale a := by
  unfold penalty
  rw [div_mul_eq_mul_div, le_div_iff₀ (pow_pos ha k)]
  linarith only [mul_le_mul_of_nonneg_left (total_lower ha.le h) hm]

end NTL157.Score

#print axioms NTL157.Score.product_step
#print axioms NTL157.Score.penalty_step
#print axioms NTL157.Score.sweep_bound
#print axioms NTL157.Score.total_step
#print axioms NTL157.Score.penalty_initial
#print axioms NTL157.Score.penalty_cover
