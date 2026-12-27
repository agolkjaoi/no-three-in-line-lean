import NTL157.ShiftDomain

/-! Part D5. Replace the multiplicative inflation, boundary strips
and sieve tail by one additive error on the full coefficient square. -/
set_option autoImplicit false
namespace NTL157.Shift
open Finset

variable {s : Finset Index} {H N E D : ℕ} {η : ℝ}

theorem Domain.card_bound (dom : Domain s H N E) (hh : 0 < H) :
    (s.card:ℝ) ≤ (N:ℝ)^2 := by
  obtain ⟨l,h,a,b,hl,ha,hs⟩ := dom.box
  have sub : s ⊆ Icc (1:ℤ) N ×ˢ Icc (1:ℤ) N := by
    intro p hp
    have h₁ := ((hs p).mp hp).1
    have h₂ := dom.fits p hp
    unfold inside at h₁
    rw [mem_product, mem_Icc, mem_Icc]
    omega
  have hcard : (Icc (1:ℤ) N).card = N := by rw [Int.card_Icc]; omega
  have bound := card_le_card sub
  rw [card_product, hcard, ← pow_two] at bound
  exact_mod_cast bound

private theorem inflation_bound (hh : 0 < H) (he : 0 < η) (he1 : η ≤ 1)
    (h1 : 64*(E:ℝ) ≤ η*H) : inflation E H ≤ 1 + η/4 := by
  have ht : 3*(E:ℝ)/H ≤ 3*η/64 := by
    apply (div_le_iff₀ (by positivity)).mpr
    linarith only [h1]
  apply le_trans (pow_le_pow_left₀ (by positivity : 0 ≤ 1+3*(E:ℝ)/H)
    (add_le_add le_rfl ht) 2)
  linarith only [he, mul_le_mul_of_nonneg_right he1 he.le]

theorem additive (dom : Domain s H N E) (hh : 0 < H) (hn : H ≤ N)
    (he : 0 < η) (he1 : η ≤ 1) (h1 : 64*(E:ℝ) ≤ η*H) (h2 : 64 ≤ η*D) :
    inflation E H * (s.card + 6*(E:ℝ)*(2*N+1) + 4*(N:ℝ)^2/D) ≤
      s.card + η*(N:ℝ)^2 := by
  have hD : 0 < (D:ℝ) := by
    by_contra! h
    linarith only [h2,mul_nonpos_of_nonneg_of_nonpos he.le h]
  have hN : 1 ≤ (N:ℝ) := by exact_mod_cast (show 1 ≤ N by omega)
  have hE : (E:ℝ) ≤ η*N/64 := by
    linarith only [h1,mul_le_mul_of_nonneg_left (Nat.cast_le.mpr hn) he.le]
  have hstrip : 6*(E:ℝ)*(2*N+1) ≤ 18/64*η*(N:ℝ)^2 := by
    calc
      _ ≤ 6*(η*N/64)*(3*N) := mul_le_mul
        (mul_le_mul_of_nonneg_left hE (by norm_num))
        (by linarith only [hN]) (by positivity) (by positivity)
      _ = _ := by ring
  have htail : 4*(N:ℝ)^2/D ≤ η/16*(N:ℝ)^2 := by
    apply (div_le_iff₀ hD).mpr
    linarith only [mul_le_mul_of_nonneg_right h2 (sq_nonneg (N:ℝ))]
  have hi := inflation_bound hh he he1 h1
  have hi' : inflation E H ≤ 2 := by linarith only [hi,he1]
  have total := mul_le_mul_of_nonneg_right hi (Nat.cast_nonneg s.card)
  have base := mul_le_mul_of_nonneg_left (dom.card_bound hh) he.le
  have strips := mul_le_mul hi' hstrip (by positivity) (by norm_num)
  have tail := mul_le_mul hi' htail (by positivity) (by norm_num)
  linarith only [total,base,strips,tail,mul_nonneg he.le (sq_nonneg (N:ℝ))]

end NTL157.Shift

#print axioms NTL157.Shift.Domain.card_bound
#print axioms NTL157.Shift.additive
