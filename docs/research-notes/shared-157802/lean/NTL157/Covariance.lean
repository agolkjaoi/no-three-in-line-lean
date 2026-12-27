import NTL157.TiltBound
import NTL157.Phase

/-!
# Part D3. One-sided covariance on the matched grid

The signed pair a,b is already reduced, with |a| ≤ b. The two width
conditions 8b ≤ M t and 8b² ≤ M absorb the mesh error of (B).
Taking t = 1/P or t = 2/P gives the bound 8/(b P) in both cases.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Covariance

open Finset NTL157.TiltBound
open scoped Classical

private lemma budget {p d b n m r s h t : ℝ} (hb : 0 < b)
    (hn : 0 < n) (hm : 0 < m) (ht : 0 < t)
    (hr : r = n * b * t) (hs : s ≤ r) (hh : h ≤ n)
    (h₁ : 8*b ≤ m*t) (h₂ : 8*b^2 ≤ m)
    (hd : d - 1 ≤ n/(2*r))
    (hp : p/(4*t*t) ≤ d + (2 + 2*(r+s+h)/n)/(2*m*t*t)) :
    p - (2*t)^2 ≤ 4*t/b := by
  have hd' : d - 1 ≤ 1/(2*b*t) := by
    apply hd.trans
    rw [hr]
    apply le_of_eq
    field_simp
  have he : (r+s+h)/n ≤ 2*b*t + 1 := by
    apply (div_le_iff₀ hn).mpr
    linarith
  have he' : (2 + 2*(r+s+h)/n)/(2*m*t*t) ≤ 1/(2*b*t) := by
    calc
      _ ≤ (2 + 2*(2*b*t+1))/(2*m*t*t) := by
        apply div_le_div_of_nonneg_right _ (by positivity)
        rw [mul_div_assoc]
        linarith
      _ ≤ _ := by
        field_simp
        linarith [mul_le_mul_of_nonneg_right h₂ ht.le]
  have hratio : p/(4*t*t) ≤ 1+1/(b*t) := by
    linarith [show (1 : ℝ)/(b*t) = 2*(1/(2*b*t)) by field_simp]
  have h := (div_le_iff₀ (by positivity : 0 < 4*t*t)).mp hratio
  calc
    _ ≤ (1+1/(b*t))*(4*t*t) - (2*t)^2 := by linarith
    _ = _ := by field_simp; ring

variable {M N r s : ℕ} {a b U V : ℤ} {A B t : ℝ}

/-- Product excess over (2t)². The assumptions allow shifts with NbA and
NaB integral. No marginal information or primality of M is used here. -/
theorem excess (hn : 0 < N) (hm : M ∣ N) (ha : a ≠ 0) (hb : 0 < b)
    (hle : |a| ≤ b) (hab : IsCoprime a b) (ht : 0 < t)
    (hU : (U : ℝ) = N * (b : ℝ) * A) (hV : (V : ℝ) = N * (a : ℝ) * B)
    (hr : (r : ℝ) = N * (b : ℝ) * t) (hs : (s : ℝ) = N * |(a : ℝ)| * t)
    (h₁ : 8*(b : ℝ) ≤ M*t) (h₂ : 8*(b : ℝ)^2 ≤ M) :
    probability M a b A B t t - (2*t)^2 ≤ 4*t/b := by
  have hm' : 0 < M := Nat.pos_of_dvd_of_pos hm hn
  have hbl : |(a : ℝ)| ≤ b := by exact_mod_cast hle
  have hsr : (s : ℝ) ≤ r := by
    rw [hs, hr]
    exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hbl (by positivity)) ht.le
  have hr0 : 0 < r := by
    have h : (0 : ℝ) < r := by rw [hr]; positivity
    exact_mod_cast h
  have hs0 : 0 < s := by
    have h : (0 : ℝ) < s := by rw [hs]; positivity
    exact_mod_cast h
  have hd := (le_abs_self _).trans (Kernel.discrepancy hn hr0 hs0 (U - V))
  rw [max_eq_left (show s ≤ r by exact_mod_cast hsr)] at hd
  have hh : (N / M * a.natAbs * b.natAbs) ≤ N := by
    have ha' : a.natAbs ≤ b.natAbs := by
      rw [← Int.natCast_natAbs] at hle
      omega
    have hb' : b.natAbs * b.natAbs ≤ M := by
      have h : (b.natAbs : ℝ)^2 ≤ M := by
        rw [Nat.cast_natAbs, Int.cast_abs, abs_of_pos (by positivity : (b : ℝ) > 0)]
        linarith
      rw [← pow_two]
      exact_mod_cast h
    rw [mul_assoc]
    exact (Nat.mul_le_mul_left _ ((Nat.mul_le_mul_right _ ha').trans hb')).trans
      (Nat.div_mul_le_self N M)
  exact budget (by positivity) (by positivity) (by positivity) ht hr hsr
    (Nat.cast_le.mpr hh) h₁ h₂ hd (matched_grid hn hm ha hb hab ht ht hU hV hr hs)

/-! ## Exact marginal for the D3 offsets -/

variable {q k : ℕ} [NeZero M]

def hit (a : ℤ) (A t : ℝ) (j : ZMod M) : Prop :=
  ∃ m : ℤ, -t ≤ a * (j.val : ℝ) / M + A - m ∧ a * (j.val : ℝ) / M + A - m < t

def ind (a : ℤ) (A t : ℝ) (j : ZMod M) : ℝ :=
  if hit a A t j then 1 else 0

/-- Integer form of a shifted half-open window with period q*M. -/
def window (q k : ℕ) (U : ℤ) (j : ZMod M) : Prop :=
  ∃ m : ℤ, -((q : ℤ)*k) ≤ U + q * (j.val : ℤ) - (q : ℤ)*M*m ∧
    U + q * (j.val : ℤ) - (q : ℤ)*M*m < (q : ℤ)*k

/-- Exact equivalence of the normalized test and its integer window. -/
theorem hit_iff (hq : 0 < q) (hU : (U : ℝ) = (q : ℝ)*M*A)
    (hk : (k : ℝ) = M*t) (a : ℤ) (j : ZMod M) :
    hit a A t j ↔ window q k U ((a : ZMod M)*j) := by
  let z := (a : ZMod M)*j
  have he : ((z.val : ℤ) : ZMod M) = ((a * j.val : ℤ) : ZMod M) := by
    simp [z]
  obtain ⟨c,hc⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp he
  have hc' : (a : ℝ) * j.val - z.val = M * (c : ℝ) := by exact_mod_cast hc
  have hm := NeZero.pos M
  have hp : 0 < (q : ℝ) * M := by positivity
  let raw (m : ℤ) := U + q * (z.val : ℤ) - (q : ℤ)*M*m
  have h (m : ℤ) : (-t ≤ a * (j.val : ℝ) / M + A - m ∧
      a * (j.val : ℝ) / M + A - m < t) ↔
      (-((q : ℤ)*k) ≤ raw (m-c) ∧ raw (m-c) < (q : ℤ)*k) := by
    have hv : (q : ℝ)*M*(a*(j.val : ℝ)/M + A - m) = raw (m-c) := by
      unfold raw
      push_cast
      rw [hU]
      have ht' : (q : ℝ)*M*(a*(j.val : ℝ)/M) = q*(a*(j.val : ℝ)) := by field_simp
      linarith [congrArg ((q : ℝ) * ·) hc']
    rw [← mul_le_mul_iff_right₀ hp, ← mul_lt_mul_iff_right₀ hp,
      hv, mul_neg, mul_assoc (q : ℝ) _ t, ← hk]
    norm_cast
  constructor
  · rintro ⟨m,hl,hr⟩
    exact ⟨m-c, (h m).mp ⟨hl,hr⟩⟩
  · rintro ⟨m,hl,hr⟩
    refine ⟨m+c,(h (m+c)).mpr ?_⟩
    rw [add_sub_cancel_right]
    exact ⟨hl,hr⟩

/-- On the actual D3 tick grid the integer modulus is q*M and the
half-width is k/M. Every unit coefficient gives an exact marginal. -/
theorem marginal (hq : 0 < q) (hU : (U : ℝ) = (q : ℝ)*M*A)
    (hk : (k : ℝ) = M*t) (hsmall : 2*k ≤ M) (ha : IsUnit (a : ZMod M)) :
    (∑ j : ZMod M, ind a A t j) = M*(2*t) := by
  let e := Equiv.ofBijective (fun j : ZMod M => (a : ZMod M)*j)
    ((Fintype.bijective_iff_injective_and_card _).mpr ⟨ha.mul_right_injective,rfl⟩)
  calc
    _ = ∑ j : ZMod M, (if window q k U j then 1 else 0 : ℝ) := by
      apply Fintype.sum_equiv e
      intro j
      rw [ind, hit_iff hq hU hk]
      rfl
    _ = ((2*k : ℕ) : ℝ) := by
      rw [sum_boole]
      exact congrArg Nat.cast (Phase.window_card (show 0 < (q : ℤ) by omega) U k hsmall)
    _ = _ := by push_cast; rw [hk]; ring

theorem joint (M : ℕ) [NeZero M] (a b : ℤ) (A B t : ℝ) :
    (∑ j : ZMod M, ind a A t j * ind b B t j) / M = probability M a b A B t t := by
  have hj (j : ZMod M) :
      ind a A t j * ind b B t j =
        if both M a b A B t t j.val then (1 : ℝ) else 0 := by
    have hi : both M a b A B t t j.val ↔ hit a A t j ∧ hit b B t j := by
      simp only [both, hit]
      push_cast
      constructor
      · rintro ⟨m,l,h₁,h₂⟩
        exact ⟨⟨m,h₁⟩,⟨l,h₂⟩⟩
      · rintro ⟨⟨m,h₁⟩,⟨l,h₂⟩⟩
        exact ⟨m,l,h₁,h₂⟩
    rw [hi]
    unfold ind
    split <;> split <;> simp_all
  have hcard : (univ.filter fun j : ZMod M => both M a b A B t t j.val).card =
      ((Ico 0 (M : ℤ)).filter (both M a b A B t t)).card := by
    refine card_bij (fun j _ => (j.val : ℤ)) ?_ ?_ ?_
    · intro j hj
      have := j.val_lt
      exact mem_filter.mpr ⟨mem_Ico.mpr (by omega), (mem_filter.mp hj).2⟩
    · intro i _ j _ he
      have e : i.val = j.val := by omega
      simpa using congrArg (fun x : ℕ => (x : ZMod M)) e
    · intro j hj
      obtain ⟨hj,ht⟩ := mem_filter.mp hj
      obtain ⟨hj0,hjM⟩ := mem_Ico.mp hj
      have he : (((j : ZMod M).val) : ℤ) = j := by
        rw [ZMod.val_intCast, Int.emod_eq_of_lt hj0 hjM]
      exact ⟨j, mem_filter.mpr ⟨mem_univ _, by rwa [he]⟩,he⟩
  simp_rw [hj]
  rw [sum_boole, hcard, probability]

/-- On-grid translation puts the precisely centered indicators into the
form required by the two-test inequality. -/
theorem centered_joint (hq : 0 < q)
    (hU : (U : ℝ) = (q : ℝ)*M*A) (hV : (V : ℝ) = (q : ℝ)*M*B)
    (hk : (k : ℝ) = M*t) (hsmall : 2*k ≤ M)
    (hua : IsUnit (a : ZMod M)) (hub : IsUnit (b : ZMod M)) :
    (∑ j : ZMod M, (ind a A t j - 2*t) * (ind b B t j - 2*t)) / M =
      probability M a b A B t t - (2*t)^2 := by
  have h₁ := marginal hq hU hk hsmall hua
  have h₂ := marginal hq hV hk hsmall hub
  have hM : (M : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  rw [← joint M]
  simp_rw [sub_mul, mul_sub, sum_sub_distrib, ← sum_mul, ← mul_sum, sum_const,
    nsmul_eq_mul, card_univ, ZMod.card, h₁, h₂]
  field_simp
  ring

/-- One-sided covariance for two actual indicators at a reduced signed pair.
The width t is a multiple of 1/M and the shifts are multiples of 1/(qM). -/
theorem off_diagonal (hq : 0 < q)
    (hU : (U : ℝ) = (q : ℝ)*M*A) (hV : (V : ℝ) = (q : ℝ)*M*B)
    (hk : (k : ℝ) = M*t) (hsmall : 2*k ≤ M)
    (hua : IsUnit (a : ZMod M)) (hub : IsUnit (b : ZMod M))
    (ha : a ≠ 0) (hb : 0 < b) (hle : |a| ≤ b) (hab : IsCoprime a b)
    (ht : 0 < t) (h₁ : 8*(b : ℝ) ≤ M*t) (h₂ : 8*(b : ℝ)^2 ≤ M) :
    (∑ j : ZMod M, (ind a A t j - 2*t) * (ind b B t j - 2*t)) / M ≤
      4*t/b := by
  rw [centered_joint hq hU hV hk hsmall hua hub]
  have hm := NeZero.pos M
  refine excess (N := q*M) (r := q*b.natAbs*k) (s := q*a.natAbs*k)
    (U := b*U) (V := a*V) (by positivity) (dvd_mul_left _ _)
    ha hb hle hab ht ?_ ?_ ?_ ?_ h₁ h₂
  · push_cast
    rw [hU]
    ring
  · push_cast
    rw [hV]
    ring
  · push_cast
    rw [hk, Nat.cast_natAbs, Int.cast_abs, abs_of_pos (by positivity : 0 < (b : ℝ))]
    ring
  · push_cast
    rw [hk, Nat.cast_natAbs, Int.cast_abs]
    ring

/-- Common D3 budget for either width t = 1/P or t = 2/P, and any intermediate
width satisfying the hypotheses of the finite bound. -/
theorem budget_d3 (hq : 0 < q)
    (hU : (U : ℝ) = (q : ℝ)*M*A) (hV : (V : ℝ) = (q : ℝ)*M*B)
    (hk : (k : ℝ) = M*t) (hsmall : 2*k ≤ M)
    (hua : IsUnit (a : ZMod M)) (hub : IsUnit (b : ZMod M))
    (ha : a ≠ 0) (hb : 0 < b) (hle : |a| ≤ b) (hab : IsCoprime a b)
    {P : ℝ} (hP : 0 < P) (ht : 0 < t) (htP : t ≤ 2/P)
    (h₁ : 8*(b : ℝ) ≤ M*t) (h₂ : 8*(b : ℝ)^2 ≤ M) :
    (∑ j : ZMod M, (ind a A t j - 2*t) * (ind b B t j - 2*t)) / M ≤
      8 / ((b : ℝ)*P) := by
  apply (off_diagonal hq hU hV hk hsmall hua hub ha hb hle hab ht h₁ h₂).trans
  calc
    _ ≤ 4*(2/P)/(b : ℝ) := by gcongr
    _ = _ := by field_simp; norm_num

#print axioms excess
#print axioms marginal
#print axioms centered_joint
#print axioms off_diagonal
#print axioms budget_d3

end NTL157.Covariance
