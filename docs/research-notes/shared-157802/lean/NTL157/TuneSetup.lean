import NTL157.TuneTicks
import NTL157.TunePay
import NTL157.TuneInput

/-! Simultaneously realize the phase prime, all nine group primes
and every role's tick count. The same mesh gives the growth, ceiling
and layout inequalities required by the board. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {n M u : ℕ} {s : Sieve u}

private theorem mesh_grid (hn : 10 ≤ n) (hm : n^12 ≤ M) : 8*n^2 ≤ M := by
  have h : 8 ≤ n^10 :=
    (le_trans (by decide) hn).trans (le_self_pow₀ (by omega) (by decide : 10 ≠ 0))
  exact (Nat.mul_le_mul_right (n^2) h).trans (by rwa [← pow_add])

private theorem ceiling (hn : 1 ≤ n) (r : Table.Role) :
    (n:ℝ)^(1-Table.alpha r) ≤ (power n 46875000000)^112 := by
  rw [← power_mul]
  have he : (↑(112*46875000000:ℕ):ℝ) / Table.F = 7/8 := by norm_num [Table.F]
  unfold power
  rw [he]
  exact Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn)
    (by linarith only [Table.alpha_lower r])

theorem Sieve.Large.setup_exists (h : s.Large n) :
    ∃ (M : ℕ) (_ : Fact M.Prime), Nonempty (Setup n M) := by
  have hn : 1 ≤ n := le_trans (by decide) h.base
  let U := power n 46875000000
  have hr : U^128 = (n:ℝ) := by
    dsimp only [U]
    rw [← power_mul]
    unfold power
    norm_num [Table.F]
  have hl : (10:ℝ)^100 ≤ 16*Real.log n := by linarith only [h.big]
  have hpow := min_power h.big
  have hu' : (10:ℝ)^100 ≤ U :=
    (hl.trans hpow).trans (power_mono hn (by decide : 60000 ≤ 46875000000))
  have hu : 0 < U := lt_of_lt_of_le (by norm_num) hu'
  obtain ⟨M,hM,hm⟩ := mesh_prime n
  obtain ⟨p,hp⟩ := primes_exist hn ((by norm_num : (16:ℝ) ≤ 10^100).trans (hl.trans hpow))
  let k := fun r => ticks n M (p r) r
  have hw (r) : 8 ≤ powWidth n r := le_trans (by norm_num) (hl.trans (h.width r))
  have hb (r) : (10:ℝ)^100 ≤ p r :=
    ((hl.trans (h.width r)).trans (powWidth_le_powMod hn r)).trans (hp.low r)
  have hk (r) := ticks_spec h.base hm (hw r) (hp.low r) (hp.high r)
  have hg (r) : Gain n M (p r) (k r) r U :=
    gain hn hu hr hM.pos (hw r) (hp.low r) (hp.high r) (hk r).2.1 (hk r).2.2
  have hm' := mesh_grid h.base hm
  refine ⟨M,⟨hM⟩,⟨U,p,k,hr,hu,hm,hm',hp,?_,?_,?_,fun r => (hk r).1,?_,hg,?_,?_,?_⟩⟩
  · intro r
    exact_mod_cast lt_of_lt_of_le (by norm_num : (2:ℝ) < 10^100) (hb r)
  · intro r
    have hc : powMod n r ≤ n :=
      (le_mul_of_one_le_right (by unfold powMod power; positivity)
        (le_trans (by norm_num) (hw r))).trans (powMod_mul_width_le hn r)
    have hh : p r ≤ 4*n :=
      by exact_mod_cast (hp.high r).trans (mul_le_mul_of_nonneg_left hc (by norm_num))
    have hn₂ := le_self_pow₀ hn (by decide : 2 ≠ 0)
    omega
  · intro r
    exact lt_of_lt_of_le (show 0 < 8*n by omega) (hk r).1
  · intro r
    refine ⟨?_,(hk r).2.2⟩
    have hh : (M:ℝ) ≤ powWidth n r * ↑(p r*k r:ℕ) := (hk r).2.1
    linarith only [hh,Nat.cast_nonneg M (α := ℝ)]
  · intro r
    exact (hg r).peak.trans (mul_le_mul_of_nonneg_left (ceiling hn r) (by norm_num))
  · have ht := le_self_pow₀ (le_trans (by norm_num : (1:ℝ) ≤ 10^100) hu') (by decide : 12 ≠ 0)
    unfold Partner.accuracy
    linarith only [hu',ht]
  · intro r
    unfold Partner.accuracy
    linarith only [hb r]

end NTL157.Tune

#print axioms NTL157.Tune.Sieve.Large.setup_exists
