import NTL157.PartnerDraw
import NTL157.ScaleProfile

/-!
# D4. The discrepancy cutoff at the actual role widths

Let H = floor(n/b). For high displacements H exceeds the low cutoff
floor(U^12), so U^12 ≤ H and n ≤ 2bH. The role bound M/k ≤ 2048 U^112
then gives a uniform discrepancy cap. The two auxiliary factors B and p
cancel exactly before any scale comparison.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset

/-- Retain the radius of the farther coefficient even if the other
window is wider. -/
theorem tick_cap {B p b M k : ℕ} (hB : 0 < B) (hp : 0 < p) (hb : 0 < b)
    (hk : 0 < k) (s : ℕ) :
    ((p*(B*M) : ℕ) : ℝ)/(2*((max (b*(B*p*k)) s : ℕ) : ℝ)) ≤
      ((M : ℝ)/k)/(2*b) := by
  have h : ((b*(B*p*k) : ℕ) : ℝ) ≤ ((max (b*(B*p*k)) s : ℕ) : ℝ) :=
    Nat.cast_le.mpr (le_max_left _ _)
  calc
    _ ≤ ((p*(B*M) : ℕ) : ℝ)/(2*((b*(B*p*k) : ℕ) : ℝ)) :=
      div_le_div_of_nonneg_left (by positivity) (by positivity)
        (mul_le_mul_of_nonneg_left h (by norm_num))
    _ = _ := by push_cast; field_simp

private theorem side_bound {b n : ℕ} (hb : 0 < b) (hH : 0 < n/b) :
    (n : ℝ) ≤ 2*b*((n/b : ℕ) : ℝ) := by
  have h : n < (n/b+1)*b :=
    (Nat.div_lt_iff_lt_mul hb).mp (Nat.lt_succ_self _)
  have h' : n ≤ 2*b*(n/b) := by
    calc
      _ ≤ (n/b+1)*b := h.le
      _ ≤ (2*(n/b))*b := Nat.mul_le_mul_right _ (by omega)
      _ = _ := by ring
  exact_mod_cast h'

variable {n L M : ℕ} [Fact M.Prime] {E : Type}
    (a : GridLine.Design n L M E) {r : Fin a.q → Table.Role}
    {b : ℕ} {ε : ℝ}

/-- The scale test in Box is uniform over every high displacement box
and every second radius. -/
theorem scale_from_profile (h : a.Parameters r) (j : Fin a.q)
    (hb : 0 < b) (hH : a.H < n/b) (hu : 1 ≤ a.U) (hε : 2049 ≤ a.U^12*ε^2)
    (s : ℕ) :
    1 + ((a.layout.p j*(a.layout.B*M) : ℕ) : ℝ)/
        (2*((max (b*(a.layout.B*a.layout.p j*a.layout.k j)) s : ℕ) : ℝ)) ≤
      ((n/b : ℕ) : ℝ)*ε^2 := by
  have hU : 0 < a.U := h.positive
  have ht : a.U^12 ≤ ((n/b : ℕ) : ℝ) := by
    have h₁ : a.U^12 < (a.H : ℝ)+1 := Nat.lt_floor_add_one _
    exact h₁.le.trans (by exact_mod_cast (show a.H+1 ≤ n/b from hH))
  have hw : (M : ℝ)/a.layout.k j ≤ 2048*a.U^112 := by
    rw [← h.W]
    exact a.layout.width j
  have hpow : a.U^124 ≤ 2*b*((n/b : ℕ) : ℝ) :=
    ((pow_le_pow_right₀ hu (by decide : 124 ≤ 128)).trans_eq h.root).trans
      (side_bound hb (by omega))
  have hc := (tick_cap a.layout.base (a.layout.pos j) hb (a.layout.ticks j) s
    (M := M)).trans (div_le_div_of_nonneg_right hw (by positivity))
  apply le_of_mul_le_mul_right _ (pow_pos hU 12)
  rw [add_mul, one_mul]
  have hd : (2048*a.U^112/(2*b))*a.U^12 ≤ 2048*((n/b : ℕ) : ℝ) := by
    rw [div_mul_eq_mul_div, div_le_iff₀ (by positivity : 0 < (2 : ℝ)*b)]
    calc
      _ = 2048*a.U^124 := by ring
      _ ≤ 2048*(2*b*((n/b : ℕ) : ℝ)) := mul_le_mul_of_nonneg_left hpow (by norm_num)
      _ = _ := by ring
  calc
    _ ≤ ((n/b : ℕ) : ℝ) + 2048*((n/b : ℕ) : ℝ) := add_le_add ht
      ((mul_le_mul_of_nonneg_right hc (by positivity)).trans hd)
    _ = ((n/b : ℕ) : ℝ)*2049 := by ring
    _ ≤ ((n/b : ℕ) : ℝ)*(a.U^12*ε^2) :=
      mul_le_mul_of_nonneg_left hε (by positivity)
    _ = _ := by ring

/-- Construct the comparison box from the actual role data. The small
error test involving the label prime remains a separate hypothesis. -/
theorem box_from_profile (h : a.Parameters r) (j : Fin a.q)
    (hb : 0 < b) (hH : a.H < n/b) (hu : 1 ≤ a.U) (hε : 2049 ≤ a.U^12*ε^2)
    {s : ℕ} (hs : 0 < s) (I : Finset Point) (w : Point → ℝ) {C : ℝ} {l : ℤ}
    (hI : ∀ i ∈ I, |i.1| ≤ (n/b : ℕ) ∧ |i.2| ≤ (n/b : ℕ))
    (hv : ∀ i ∈ I, residue (a.layout.p j) i ≠ 0)
    (hc : 0 ≤ C) (hw : ∀ i ∈ I, 0 ≤ w i ∧ w i ≤ C)
    (hl : ¬ (a.layout.p j : ℤ) ∣ l) (he : 0 ≤ ε) (hp : 1 ≤ a.layout.p j*ε^2) :
    letI := a.prime j
    Box I w (a.layout.p j) (a.layout.B*M) (b*(a.layout.B*a.layout.p j*a.layout.k j))
      s (n/b) l C ε := by
  letI := a.prime j
  have h2 : ((2 : ℕ) : ZMod (a.layout.p j)) ≠ 0 := fun hz =>
    (h.widths j).odd.not_ge (Nat.le_of_dvd (by decide)
      ((ZMod.natCast_eq_zero_iff _ _).mp hz))
  exact ⟨by simpa using h2, Nat.mul_pos a.layout.base (NeZero.pos M),
    Nat.mul_pos hb (Nat.mul_pos (Nat.mul_pos a.layout.base (a.layout.pos j)) (a.layout.ticks j)),
    hs, by omega, hI, hv, hc, hw, hl, he, hp, scale_from_profile a h j hb hH hu hε s⟩

end NTL157.Partner

#print axioms NTL157.Partner.tick_cap
#print axioms NTL157.Partner.scale_from_profile
#print axioms NTL157.Partner.box_from_profile
