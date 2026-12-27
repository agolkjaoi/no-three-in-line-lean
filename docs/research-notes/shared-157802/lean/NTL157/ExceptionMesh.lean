import NTL157.TiltBound
import NTL157.ScaleProfile

/-! D4. A uniform error term for either matched mesh.
The two scaled slopes may include the distinct label primes.
Both normalized widths need only be between 1/n and 1. -/

set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional

theorem mesh_scalar {n N M r s H t u : ℝ} (hn : 1 ≤ n) (hN : 0 < N)
    (hM : n^12 ≤ M) (ht : 1/n ≤ t) (hu : 1/n ≤ u)
    (hr : r ≤ N*n^2) (hs : s ≤ N*n^2) (hH : H ≤ N) :
    (2 + 2*(r+s+H)/N)/(2*M*t*u) ≤ 4/n^8 := by
  have hn' := zero_lt_one.trans_le hn
  have hm : 0 < M := (pow_pos hn' 12).trans_le hM
  have ht' : 0 < t := (by positivity : (0:ℝ)<1/n).trans_le ht
  have hu' : 0 < u := (by positivity : (0:ℝ)<1/n).trans_le hu
  have hsum : 2*(r+s+H)/N ≤ 2*(n^2+n^2+1) :=
    (div_le_iff₀ hN).mpr (by linarith only [hr,hs,hH])
  have hnum : 2 + 2*(r+s+H)/N ≤ 8*n^2 := by
    linarith only [hsum, one_le_pow₀ hn (n := 2)]
  have hden : 2*n^12*(1/n)*(1/n) ≤ 2*M*t*u :=
    mul_le_mul (mul_le_mul (mul_le_mul_of_nonneg_left hM (by norm_num)) ht
      (by positivity) (by positivity)) hu (by positivity) (by positivity)
  calc
    _ ≤ 8*n^2/(2*M*t*u) := div_le_div_of_nonneg_right hnum (by positivity)
    _ ≤ 8*n^2/(2*n^12*(1/n)*(1/n)) := div_le_div_of_nonneg_left
      (by positivity) (by positivity) hden
    _ = _ := by field_simp; norm_num

variable {n M N r s : ℕ} {a b U V : ℤ} {A B t u : ℝ}

private theorem radius {d : ℝ} (ht : t ≤ 1) (hd : 0 ≤ d) (hle : d ≤ (n:ℝ)^2)
    (hr : (r:ℝ) = N*d*t) : (r:ℝ) ≤ N*(n:ℝ)^2 := by
  rw [hr]
  exact (mul_le_of_le_one_right (by positivity) ht).trans
    (mul_le_mul_of_nonneg_left hle (by positivity))

theorem mesh_error (hn : 0 < n) (hN : 0 < N) (hM : n^12 ≤ M)
    (ha : a.natAbs ≤ n^2) (hb : 0 < b) (hb' : b.natAbs ≤ n^2)
    (ht : 1/(n:ℝ) ≤ t ∧ t ≤ 1) (hu : 1/(n:ℝ) ≤ u ∧ u ≤ 1)
    (hr : (r:ℝ) = N*(b:ℝ)*t) (hs : (s:ℝ) = N*|(a:ℝ)| * u) :
    let H := N / M * a.natAbs * b.natAbs
    (2 + 2*((r:ℝ)+s+H)/N)/(2*M*t*u) ≤ 4/(n:ℝ)^8 := by
  intro H
  have hb'' : (b:ℝ) ≤ (n:ℝ)^2 := by
    have he : (b.natAbs:ℝ) ≤ (n:ℝ)^2 := by exact_mod_cast hb'
    rwa [Nat.cast_natAbs,Int.cast_abs,abs_of_pos (by positivity : (0:ℝ)<b)] at he
  have ha' : |(a:ℝ)| ≤ (n:ℝ)^2 := by
    rw [← Int.cast_abs,← Nat.cast_natAbs]
    exact_mod_cast ha
  have hH : H ≤ N := by
    have hl : a.natAbs*b.natAbs ≤ M := by
      refine (Nat.mul_le_mul ha hb').trans ?_
      rw [← pow_add]
      exact (Nat.pow_le_pow_right hn (by decide : 2+2 ≤ 12)).trans hM
    unfold H
    rw [Nat.mul_assoc]
    exact (Nat.mul_le_mul_left _ hl).trans (Nat.div_mul_le_self N M)
  exact mesh_scalar (by exact_mod_cast (show 1 ≤ n from hn)) (by positivity)
    (by exact_mod_cast hM) ht.1 hu.1 (radius ht.2 (by positivity) hb'' hr)
    (radius hu.2 (abs_nonneg _) ha' hs) (Nat.cast_le.mpr hH)

/-- Equation (1), including both signs of the first scaled slope. -/
theorem mesh_bound (hn : 0 < n) (hN : 0 < N) (hM : n^12 ≤ M) (hm : M ∣ N)
    (ha : a ≠ 0) (ha' : a.natAbs ≤ n^2) (hb : 0 < b) (hb' : b.natAbs ≤ n^2)
    (hab : IsCoprime a b) (ht : 1/(n:ℝ) ≤ t ∧ t ≤ 1) (hu : 1/(n:ℝ) ≤ u ∧ u ≤ 1)
    (hU : (U:ℝ) = N*(b:ℝ)*A) (hV : (V:ℝ) = N*(a:ℝ)*B)
    (hr : (r:ℝ) = N*(b:ℝ)*t) (hs : (s:ℝ) = N*|(a:ℝ)| * u) :
    TiltBound.probability M a b A B t u / (4*t*u) ≤
      Kernel.D N r s (U-V) + 4/(n:ℝ)^8 := by
  have hp : 0 < 1/(n:ℝ) := by positivity
  exact (TiltBound.matched_grid hN hm ha hb hab (hp.trans_le ht.1)
    (hp.trans_le hu.1) hU hV hr hs).trans (add_le_add le_rfl
      (mesh_error hn hN hM ha' hb hb' ht hu hr hs))

variable {L : ℕ} [Fact M.Prime] {E : Type}
    (d : GridLine.Design n L M E) {role : Fin d.q → Table.Role}

/-- For the board layout, the existing reciprocal-width test and the
fixed root bound U ≥ 2 supply both hypotheses on a matched width. -/
theorem mesh_width (h : d.Parameters role) (hlarge : 2 ≤ d.U) (j : Fin d.q) :
    1/(n:ℝ) ≤ (d.layout.k j:ℝ)/M ∧ (d.layout.k j:ℝ)/M ≤ 1 := by
  have hM : 0 < (M:ℝ) := by exact_mod_cast NeZero.pos M
  have hn : 0 < (n:ℝ) := h.root ▸ pow_pos h.positive _
  have hk : 0 < (d.layout.k j:ℝ) := Nat.cast_pos.mpr (d.layout.ticks j)
  have hk' : (M:ℝ)/d.layout.k j ≤ (n:ℝ) := by
    refine (d.layout.width j).trans ?_
    rw [h.W,← h.root,show 128 = 16+112 by decide,pow_add]
    apply mul_le_mul_of_nonneg_right _ (by have := h.positive; positivity)
    exact le_trans (by norm_num) (pow_le_pow_left₀ (by norm_num) hlarge 16)
  constructor
  · rw [div_le_div_iff₀ hn hM,one_mul,mul_comm]
    exact (div_le_iff₀ hk).mp hk'
  · exact (div_le_one hM).mpr (Nat.cast_le.mpr (by have := d.layout.fits j; omega))

/-- Both windows from the same plan. -/
theorem mesh_from_profile (h : d.Parameters role) (hlarge : 2 ≤ d.U)
    (x y : Fin d.q) (hN : 0 < N) (hM : n^12 ≤ M) (hm : M ∣ N)
    (ha : a ≠ 0) (ha' : a.natAbs ≤ n^2) (hb : 0 < b) (hb' : b.natAbs ≤ n^2)
    (hab : IsCoprime a b)
    (hU : (U:ℝ) = N*(b:ℝ)*A) (hV : (V:ℝ) = N*(a:ℝ)*B)
    (hr : (r:ℝ) = N*(b:ℝ)*((d.layout.k x:ℝ)/M))
    (hs : (s:ℝ) = N*|(a:ℝ)| * ((d.layout.k y:ℝ)/M)) :
    TiltBound.probability M a b A B ((d.layout.k x:ℝ)/M) ((d.layout.k y:ℝ)/M) /
      (4*((d.layout.k x:ℝ)/M)*((d.layout.k y:ℝ)/M)) ≤ Kernel.D N r s (U-V) + 4/(n:ℝ)^8 := by
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) from h.root ▸ pow_pos h.positive _)
  exact mesh_bound hn hN hM hm ha ha' hb hb' hab (mesh_width d h hlarge x)
    (mesh_width d h hlarge y) hU hV hr hs

end NTL157.Exceptional

#print axioms NTL157.Exceptional.mesh_scalar
#print axioms NTL157.Exceptional.mesh_error
#print axioms NTL157.Exceptional.mesh_bound
#print axioms NTL157.Exceptional.mesh_width
#print axioms NTL157.Exceptional.mesh_from_profile
