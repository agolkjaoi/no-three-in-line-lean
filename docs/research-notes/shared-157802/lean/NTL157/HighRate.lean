import NTL157.HighAlarm

/-!
# A uniform high-line bound for the corrected table

The reciprocal window size is P, and U^128 = n. Scaling assumptions
are upper or lower bounds so that the integer cutoffs need no exact
power identities. The two logs are confined to the smaller terms.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset HeightSum

variable {p M n m H : ℕ} [Fact p.Prime] [Fact M.Prime]
variable {ι : Type} (a : Draw p M) (D : ℕ → Finset ι) (s : ℕ → ι → Segment p M)
variable {P U W Z : ℝ}

omit [Fact p.Prime] in
theorem separation {N h : ℕ} (hP : 0 < P) (hU : 0 < U)
    (hs : N * h ≤ n) (hh : 16*U ≤ h) (hm : (n:ℝ)/(U*P) ≤ m) :
    16*((N/p:ℕ):ℝ)*(1/P) ≤ (m:ℝ) := by
  apply le_trans _ hm
  have hd : ((N/p:ℕ):ℝ) ≤ N := by exact_mod_cast Nat.div_le_self N p
  calc
    _ ≤ 16*(N:ℝ)*(1/P) := by gcongr
    _ = ((N:ℝ)*(16*U))/(U*P) := by field_simp
    _ ≤ ((N:ℝ)*h)/(U*P) := by gcongr
    _ ≤ _ := div_le_div_of_nonneg_right (by exact_mod_cast hs) (by positivity)

/-- No input in this statement is a bound on the probability of a bad event. -/
theorem high_rate (reg : Regime p M n a.k)
    (mesh : 8*n ≤ a.k) (error : 8*n^2 ≤ M) (fits : 4*a.k ≤ M)
    (count : ∀ h ∈ Ioc H n, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Ioc H n, ∀ i ∈ D h, (s h i).N*h ≤ n)
    (hP : 0 < P) (hU : 0 < U) (hW : 0 ≤ W)
    (size : U^128 = (n:ℝ)) (window : (a.k:ℝ)/M = 1/P)
    (hm : (n:ℝ)/(U*P) ≤ m) (cut : U^12 ≤ 2*(H:ℝ)) (far : 16*U ≤ H)
    (gap : (p:ℝ)*((p:ℝ)*(1/P)) ≤ W*U^8) (ratio : (P/p)^2 ≤ Z*U^112) :
    avg (alarm a D s H n m) ≤
      16*1179648/3 * (W/U + ((Nat.log 2 (4*n):ℝ)+2)/U^9) +
      4096*Z*((Nat.log 2 n:ℝ)+2)/U^13 := by
  have hp : 0 < p := by have := reg.odd; omega
  have hn : 0 < (n:ℝ) := by rw [← size]; positivity
  have h0 : 0 < (m:ℝ) := lt_of_lt_of_le (by positivity) hm
  have hH : 0 < (H:ℝ) := lt_of_lt_of_le (by positivity) far
  have b : Scales a D s H n m := by
    refine ⟨reg, Nat.cast_pos.mp hH, Nat.cast_pos.mp h0, mesh, error, fits, count, span, ?_⟩
    intro h hh i hi
    rw [window]
    exact separation hP hU (span h hh i hi)
      (far.trans (Nat.cast_le.mpr (mem_Ioc.mp hh).1.le)) hm
  apply (high_bound a D s b).trans
  unfold highCost price
  rw [window, show (p:ℝ)/((p:ℝ)*(1/P)) = P by field_simp]
  have scale : (n:ℝ) ≤ (m:ℝ)*P*U := by
    rw [mul_assoc, mul_comm P U]
    exact (div_le_iff₀ (mul_pos hU hP)).mp hm
  apply add_le_add
  · refine le_trans ?_ (table_rate (C := 1179648) (L := (Nat.log 2 (4*n):ℝ)+2)
      (by norm_num) hW (by positivity) hP hU h0 scale cut)
    gcongr
  · exact crowd_rate hp hP hU (by positivity) size hm ratio

end NTL157.Four

#print axioms NTL157.Four.separation
#print axioms NTL157.Four.high_rate
