import NTL157.Absorb

/-!
# D3 with the actual two rounding conventions

One threshold controls both the removal probability and the retained
mass of a role. The former needs the lower estimate on the ceiling,
the latter uses the upper estimate.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset

variable {U P : ℝ} {n : ℕ}

def boundary (U : ℝ) := ⌊U^12⌋₊
def marks (n : ℕ) (U P : ℝ) := ⌈(n:ℝ)/(U*P)⌉₊

theorem floor_cut (h : 3 ≤ U) :
    U^12 ≤ 2*(boundary U:ℝ) ∧ 16*U ≤ (boundary U:ℝ) := by
  have hu : 0 < U := by linarith
  have h1 : 17 ≤ U^11 :=
    le_trans (by norm_num : (17:ℝ) ≤ 3^11) (pow_le_pow_left₀ (by norm_num) h 11)
  have h2 : 17*U ≤ U^12 := by
    rw [pow_succ]
    exact mul_le_mul_of_nonneg_right h1 hu.le
  have h3 : U^12 < (boundary U:ℝ)+1 := Nat.lt_floor_add_one _
  constructor <;> linarith

theorem ceiling_cap (h : 0 < U) (hp : 0 < P) (fit : U*P ≤ n)
    {b C : ℝ} (hc : 0 ≤ C) (hb : b ≤ C*P/n) :
    ((4*marks n U P:ℕ):ℝ) * b ≤ 8*C/U := by
  have hn : 0 < (n:ℝ) := (mul_pos h hp).trans_le fit
  have h1 : 1 ≤ (n:ℝ)/(U*P) := (one_le_div (mul_pos h hp)).mpr fit
  have hm : (marks n U P:ℝ) ≤ 2*((n:ℝ)/(U*P)) := by
    have h2 : (marks n U P:ℝ) < (n:ℝ)/(U*P)+1 :=
      Nat.ceil_lt_add_one (by positivity)
    linarith
  push_cast
  calc
    _ ≤ 4*(marks n U P:ℝ) * (C*P/n) := mul_le_mul_of_nonneg_left hb (by positivity)
    _ ≤ 4*(2*((n:ℝ)/(U*P))) * (C*P/n) := by gcongr
    _ = _ := by field_simp; ring

variable {p M : ℕ} [Fact p.Prime] [Fact M.Prime] {ι : Type}
variable (a : Draw p M) (D : ℕ → Finset ι) (s : ℕ → ι → Segment p M)

theorem rounded {W Z δ : ℝ} (reg : Regime p M n a.k)
    (mesh : 8*n ≤ a.k) (error : 8*n^2 ≤ M) (fits : 4*a.k ≤ M)
    (count : ∀ h ∈ Ioc (boundary U) n, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Ioc (boundary U) n, ∀ i ∈ D h, (s h i).N*h ≤ n)
    (hP : 0 < P) (hU : 3 ≤ U) (hW : 0 ≤ W) (hZ : 0 ≤ Z)
    (size : U^128 = (n:ℝ)) (window : (a.k:ℝ)/M = 1/P)
    (gap : (p:ℝ)*((p:ℝ)*(1/P)) ≤ W*U^8) (ratio : (P/p)^2 ≤ Z*U^112)
    (hδ : 0 < δ) (limit : constant W Z / δ ≤ U) :
    avg (alarm a D s (boundary U) n (marks n U P)) ≤ δ := by
  obtain ⟨h1,h2⟩ := floor_cut hU
  apply alarm_budget hδ hU hZ size limit
  exact high_rate a D s reg mesh error fits count span hP (by linarith) hW
    size window (Nat.le_ceil _) h1 h2 gap ratio

end NTL157.Four

#print axioms NTL157.Four.floor_cut
#print axioms NTL157.Four.ceiling_cap
#print axioms NTL157.Four.rounded
