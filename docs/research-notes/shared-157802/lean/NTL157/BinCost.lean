import NTL157.Stride
import NTL157.Table

/-!
# D3. The expected cost at fixed gcd and exact height

Here R is the original half-width, Y = 1/R and P = p/R. Only the
progression term in the normal count uses a harmonic sum. We keep
that term separate from pR throughout the estimate.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four

/-- Multiply the normal-count bound by the probability bound for one
normal. The resulting coefficient of B² can be used in HeightSum.from_bins. -/
theorem bin_cost {n p B K : ℕ} {R : ℝ} (hp : 0 < p) (hb : 0 < B)
    (hr : 0 < R) (hk : (K:ℝ) ≤ 4*B*R) (hn : K ≤ 4*n) :
    (1024 * ((K:ℝ)^3 + B*(K:ℝ)^2*Stride.harm K/p)) * (18*R/((p:ℝ)^2*B)) ≤
      (1179648 * ((p:ℝ)*R + ((Nat.log 2 (4*n) : ℝ)+2)) / ((p:ℝ)/R)^3) * (B:ℝ)^2 := by
  let L := (Nat.log 2 (4*n) : ℝ) + 2
  have hL : 0 ≤ L := by unfold L; positivity
  have hs : Stride.harm K ≤ 4*L := by
    have h : (Nat.log 2 K : ℝ) + 2 ≤ L :=
      add_le_add_left (Nat.cast_le.mpr (Nat.log_mono_right hn)) _
    linarith only [Stride.harm_log K, h, hL]
  calc
    _ ≤ (1024 * ((4*B*R)^3 + B*(4*B*R)^2*(4*L)/p)) * (18*R/((p:ℝ)^2*B)) := by
      refine mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left ?_ (by norm_num))
        (by positivity)
      refine add_le_add (pow_le_pow_left₀ (by positivity) hk 3)
        (div_le_div_of_nonneg_right ?_ (by positivity))
      calc
        _ ≤ (B:ℝ)*K^2*(4*L) := mul_le_mul_of_nonneg_left hs (by positivity)
        _ ≤ _ := mul_le_mul_of_nonneg_right
          (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hk 2) (by positivity))
          (by positivity)
    _ = _ := by unfold L; field_simp; ring

/-- The table-specific exponent step, smaller than that in the general argument. -/
def tau : ℝ := 1/128
def kappa : ℝ := 12*tau
def alpha (v : Table.Role) : ℝ :=
  1 - ((Table.modulus v : ℝ) + Table.width v)/1000000000000
def gap (v : Table.Role) : ℝ :=
  ((Table.modulus v : ℝ) - Table.width v)/1000000000000

/-- Verify the exponent margins directly for each role. In order, the
last four statements cover low lines, crowded classes, the pR term and
the logarithmic term of the distinct-residue contribution. -/
theorem exponents (v : Table.Role) :
    16*tau ≤ alpha v ∧ gap v ≤ 8*tau ∧
    2*tau ≤ alpha v - kappa - 2*tau ∧
    13*tau ≤ alpha v - 3*tau ∧
    tau ≤ kappa - gap v - 3*tau ∧
    kappa - 3*tau = 9*tau := by
  have ht := Table.data v
  have hu : (Table.modulus v : ℝ) + Table.width v ≤ 872520289284 := by
    exact_mod_cast (show Table.modulus v + Table.width v ≤ 872520289284 by omega)
  have hg : 16*(Table.modulus v : ℝ) ≤ 1000000000000 + 16*Table.width v := by
    exact_mod_cast (show 16*Table.modulus v ≤ 1000000000000 + 16*Table.width v by omega)
  unfold alpha gap kappa tau
  constructor
  · linarith only [hu]
  constructor
  · linarith only [hg]
  constructor
  · linarith only [hu]
  constructor
  · linarith only [hu]
  constructor
  · linarith only [hg]
  · norm_num

/-- All pair cutoffs are strictly above the low-line exponent. -/
theorem cutoff (v i j : Table.Role) :
    kappa < 1 - (Table.discount v i j : ℝ) / Table.F := by
  have ht := Table.data i
  have h : (Table.discount v i j : ℝ) ≤ 6*436260144642 := by
    have h' : Table.discount v i j ≤ 6*436260144642 := by
      unfold Table.discount Table.common
      dsimp only
      split <;> try split
      all_goals omega
    exact_mod_cast h'
  unfold kappa tau Table.F
  push_cast
  linarith only [h]

end NTL157.Four

#print axioms NTL157.Four.bin_cost
#print axioms NTL157.Four.exponents
#print axioms NTL157.Four.cutoff
