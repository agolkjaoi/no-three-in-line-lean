import Mathlib.Data.Real.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring

/-!
The finite constants in Parts B and F of the 1.57802 transfer.
The verifier's decimal is a rational input. No estimate of π is needed.
-/
set_option autoImplicit false
open Finset

noncomputable section
namespace NTL157.Slack

def K : ℕ := 10^9
def Q0 : ℝ := (314159265358979 / 10^14)^2 / 6
def Q1 : ℝ := 164493406 / 10^8
def gamma : ℝ := 1 / (2 * 10^9)
def cushion : ℝ := 1 / 10^8

/-- The finite sum from 1 through n, written with a zero-based index. -/
def reciprocalSquares (n : ℕ) : ℝ := ∑ j ∈ range n, 1 / ((j : ℝ) + 1)^2

def P (x : ℝ) : ℝ := 21*x^4 + 35*x^2 + 4
def R (x : ℝ) : ℝ := 1/x + 1/(2*x^2) + (105*x^2 + 154)/(30*x*P x)

private theorem P_pos (x : ℝ) : 0 < P x := by
  unfold P
  positivity

/-- Exact certificate for the difference of consecutive rational terms. -/
theorem difference (x : ℝ) (hx : 0 < x) :
    1 / x^2 - R x + R (x+1) = 120 / (x^2*(x+1)^2 * P x * P (x+1)) := by
  have h1 := P_pos x
  have h2 := P_pos (x+1)
  unfold R
  field_simp
  unfold P
  ring

private theorem step (x : ℝ) (hx : 0 < x) :
    R x ≤ 1 / x^2 + R (x+1) := by
  have h : 0 < 1 / x^2 - R x + R (x+1) := by
    rw [difference x hx]
    have h1 := P_pos x
    have h2 := P_pos (x+1)
    positivity
  linarith only [h]

/-- Only the sum through 3 is evaluated. The rest is a single induction. -/
theorem telescoping (n : ℕ) (hn : 3 ≤ n) :
    1172509 / 712800 ≤ reciprocalSquares n + R ((n : ℝ)+1) := by
  induction n, hn using Nat.le_induction with
  | base =>
    norm_num [reciprocalSquares, sum_range_succ, R, P]
  | succ n _ ih =>
    have h := step ((n : ℝ) + 1) (by positivity)
    have he : reciprocalSquares (n+1) =
        reciprocalSquares n + 1 / ((n : ℝ) + 1)^2 := sum_range_succ _ n
    rw [he, Nat.cast_add, Nat.cast_one, add_assoc]
    exact ih.trans (add_le_add_right h _)

/-- The required bound, retaining the exact rational surplus from Part B. -/
theorem lower_with_margin :
    Q1 + 1649 / 891000000000 < reciprocalSquares K := by
  have h := telescoping K (by norm_num [K])
  have htail : Q1 + 1649 / 891000000000 + R ((K : ℝ)+1) < 1172509 / 712800 := by
    norm_num [Q1, R, P, K]
  exact lt_of_add_lt_add_right (htail.trans_le h)

theorem lower : Q1 ≤ reciprocalSquares K :=
  le_trans (le_add_of_nonneg_right (by norm_num : (0 : ℝ) ≤ 1649 / 891000000000))
    lower_with_margin.le

theorem Q1_pos : 0 < Q1 := by norm_num [Q1]
theorem gamma_pos : 0 < gamma := by norm_num [gamma]

/-- Recover the required angular slack by dividing a cushioned upper bound. -/
theorem angular_slack {α x : ℝ} (hα : 1/8 ≤ α) (hx : x ≤ 2*Q0*α) :
    x/(1+cushion) ≤ 2*Q1*(α-gamma) := by
  rw [div_le_iff₀ (by norm_num [cushion] : 0 < 1 + cushion)]
  apply hx.trans
  norm_num [Q0, Q1, cushion, gamma]
  linarith only [hα]

/-- Finite coefficient transfer for any nonnegative chord products g.
Hypothesis hc is the external upper bound using the increment in every term. -/
theorem weighted_slack {ι : Type*} (E : Finset ι) (b g : ι → ℝ)
    {α : ℝ} (hα : 1/8 ≤ α) (hb : ∀ i ∈ E, b i ≤ 1) (hg : ∀ i ∈ E, 0 ≤ g i)
    (hc : (∑ i ∈ E, (b i + cushion) * g i) ≤ 2*Q0*α) :
    (∑ i ∈ E, b i * g i) ≤ 2*Q1*(α-gamma) := by
  apply le_trans _ (angular_slack hα hc)
  rw [le_div_iff₀ (by norm_num [cushion] : 0 < 1 + cushion), sum_mul]
  refine sum_le_sum fun i hi => ?_
  rw [mul_right_comm]
  apply mul_le_mul_of_nonneg_right _ (hg i hi)
  have h : 0 ≤ cushion := by norm_num [cushion]
  linarith only [mul_le_mul_of_nonneg_right (hb i hi) h]

/-- The rule works on open bins. Both nodes are strictly interior. -/
theorem nodes {l r : ℝ} (h : l < r) :
    l < (3*l+r)/4 ∧ (3*l+r)/4 < (l+5*r)/6 ∧ (l+5*r)/6 < r ∧
      0 < 4*(r-l)/7 ∧ 0 < 3*(r-l)/7 ∧ 4*(r-l)/7 + 3*(r-l)/7 = r-l := by
  constructor
  · linarith
  constructor
  · linarith
  constructor
  · linarith
  constructor
  · linarith
  exact ⟨by linarith, by ring⟩

def quad (a b c x : ℝ) : ℝ := a + b*x + c*x^2
def primitive (a b c x : ℝ) : ℝ := a*x + b*x^2/2 + c*x^3/3
def sample (l r : ℝ) (f : ℝ → ℝ) : ℝ :=
  4*(r-l)/7*f ((3*l+r)/4) + 3*(r-l)/7*f ((l+5*r)/6)

/-- An exact identity for one subinterval, with either orientation. -/
theorem two_nodes (a b c l r : ℝ) :
    sample l r (quad a b c) = primitive a b c r - primitive a b c l := by
  unfold sample quad primitive
  ring

/-- The sum over an arbitrary partition of the unit interval gives the
bin mean of the normalized quadratic. Uniform spacing is unnecessary. -/
theorem partition (a b c : ℝ) (t : ℕ → ℝ) (n : ℕ) (hl : t 0 = 0) (hr : t n = 1) :
    (∑ i ∈ range n, sample (t i) (t (i+1)) (quad a b c)) = a + b/2 + c/3 := by
  simp_rw [two_nodes]
  rw [sum_range_sub (fun i => primitive a b c (t i)) n, hr, hl]
  unfold primitive
  ring

/-- The verifier can integrate the product of two affine upper chords by
using their four endpoint values. -/
theorem endpoint_product (a₀ a₁ b₀ b₁ : ℝ) :
    sample 0 1 (fun x => ((1-x)*a₀ + x*a₁) * ((1-x)*b₀ + x*b₁)) =
      (2*a₀*b₀ + a₀*b₁ + a₁*b₀ + 2*a₁*b₁)/6 := by
  unfold sample
  ring

#print axioms NTL157.Slack.nodes
#print axioms NTL157.Slack.partition
#print axioms NTL157.Slack.endpoint_product
#print axioms NTL157.Slack.lower_with_margin
#print axioms NTL157.Slack.lower
#print axioms NTL157.Slack.angular_slack
#print axioms NTL157.Slack.weighted_slack

end NTL157.Slack
