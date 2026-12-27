import NTL157.TuneShiftCommon

/-! All four branches of the D5 phase test follow from the same power
comparisons that control the short coefficients. Differences of labels
remain nonzero modulo M by the mesh bound. -/
set_option autoImplicit false
namespace NTL157.Tune

variable {M J A Q W V c i j : ℕ} {L z : ℝ}

private theorem label_sub (hm : 9 < M) (hi : 1 ≤ i ∧ i ≤ 9) (hj : 1 ≤ j ∧ j ≤ 9)
    (he : i ≠ j) : (((i:ℤ)-j:ℤ):ZMod M) ≠ 0 := by
  rw [Ne,ZMod.intCast_zmod_eq_zero_iff_dvd]
  intro hd
  have := Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega)
  omega

theorem Fits.shift [Fact M.Prime] (h : Fits M J A Q W V c i j L z) :
    ((Short.Triple.mk c i j J (2001*W)).rule M Q A (A*W)).Check
      M (2001*V) (10^31:ℝ) := by
  refine ⟨show 0 < (2001:ℕ) by decide,h.stride,?_⟩
  by_cases hb : M ≤ 2*(A*W)
  · exact .inl hb
  right
  by_cases he : i = j ∧ c = i
  · left
    obtain ⟨hij,hci⟩ := he
    rcases h.common hij hci with hw|⟨hv,hu,hw⟩
    · exact (hb (Move.wide h hw)).elim
    · refine ⟨?_,?_,?_,?_,Move.common h hv hu hw⟩ <;>
        simp only [Short.Triple.rule,hci,hij,sub_self,mul_zero]
  right
  have hq : (Q:ZMod M) ≠ 0 :=
    fun hz => h.small.not_ge (Nat.le_of_dvd h.stride ((ZMod.natCast_eq_zero_iff _ _).mp hz))
  refine ⟨h.upper,hq,(lt_of_not_ge hb).le,?_⟩
  obtain ⟨hc,hi,hj⟩ := h.labels
  rcases h.other he with hw|⟨hij,hw,hv⟩
  · refine .inl ⟨?_,Move.simple h hw⟩
    by_cases hci : c = i
    · exact .inr (label_sub h.mesh hc hj (by omega))
    · exact .inl (label_sub h.mesh hc hi hci)
  · refine .inr ⟨?_,?_,Nat.mul_pos h.pos.2.2.2.2 h.pos.2.1,(Move.large h).1,
      Move.mixed h hw hv⟩
    · intro e
      apply label_sub h.mesh hi hj hij
      simp only [Short.Triple.rule,Int.cast_sub] at e ⊢
      exact sub_eq_zero.mpr (sub_right_inj.mp e)
    · have hp := Nat.mul_le_mul_right A h.wide
      change Q*A ≤ 2001*(A*W)
      rw [mul_comm A]
      exact hp.trans (Nat.le_mul_of_pos_left _ (by decide))

end NTL157.Tune

#print axioms NTL157.Tune.Fits.shift
