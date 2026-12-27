import NTL157.AnglePrimeSum

/-! Multiply each primitive slope by every integer from 1 through K.
The gcd recovers the multiplier, so no entry is charged twice. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

private def dilate (p : ℕ × Index) : Index :=
  ((p.1+1)*p.2.1, (p.1+1)*p.2.2)

private theorem gcd_dilate {m : ℕ} {k : Index} (hk : k.1.Coprime k.2) :
    Nat.gcd (dilate (m,k)).1 (dilate (m,k)).2 = m+1 := by
  simp only [dilate, Nat.gcd_mul_left, Nat.coprime_iff_gcd_eq_one.mp hk, mul_one]

private theorem dilation_inj (n K : ℕ) (β : ℝ) :
    Set.InjOn dilate ↑(range K ×ˢ eligible n β) := by
  rintro ⟨m,k⟩ hx ⟨l,i⟩ hy he
  have hk := (mem_slopes.mp (mem_filter.mp (mem_product.mp hx).2).1).2.2.2.2
  have hi := (mem_slopes.mp (mem_filter.mp (mem_product.mp hy).2).1).2.2.2.2
  have hg := congrArg (fun j : Index => Nat.gcd j.1 j.2) he
  change Nat.gcd (dilate (m,k)).1 (dilate (m,k)).2 =
    Nat.gcd (dilate (l,i)).1 (dilate (l,i)).2 at hg
  rw [gcd_dilate hk, gcd_dilate hi] at hg
  have : l = m := by omega
  subst l
  exact Prod.ext rfl (Prod.ext (Nat.eq_of_mul_eq_mul_left (Nat.succ_pos m) (congrArg Prod.fst he))
    (Nat.eq_of_mul_eq_mul_left (Nat.succ_pos m) (congrArg Prod.snd he)))

private theorem dilation_subset (n K : ℕ) (β : ℝ) :
    (range K ×ˢ eligible n β).image dilate ⊆ square (K * ⌊(n:ℝ)^β⌋₊) := by
  intro k hk
  obtain ⟨⟨l,i⟩,hp,rfl⟩ := mem_image.mp hk
  obtain ⟨hl,hi⟩ := mem_product.mp hp
  have hK : l+1 ≤ K := mem_range.mp hl
  obtain ⟨ha,hb⟩ := mem_filter.mp hi
  obtain ⟨hd,_,hj,hjd,_⟩ := mem_slopes.mp ha
  have hu : i.1 ≤ ⌊(n:ℝ)^β⌋₊ := Nat.le_floor hb
  exact mem_product.mpr ⟨mem_Icc.mpr ⟨Nat.mul_pos (Nat.succ_pos l) hd,
    Nat.mul_le_mul hK hu⟩, mem_Icc.mpr ⟨Nat.mul_pos (Nat.succ_pos l) hj,
    Nat.mul_le_mul hK (hjd.le.trans hu)⟩⟩

private theorem interval_dilate (a b : ℝ) (m : ℕ) (k : Index) :
    intervalTerm a b (dilate (m,k)) = 1 / ((m:ℝ)+1)^2 * intervalTerm a b k := by
  have he : slope (dilate (m,k)) = slope k := by
    simp only [slope, dilate, Nat.cast_mul]
    exact mul_div_mul_left _ _ (by positivity)
  rw [intervalTerm, he, intervalTerm]
  simp only [dilate, Nat.cast_mul, Nat.cast_add, Nat.cast_one, mul_pow]
  rw [div_mul_div_comm,one_mul]

theorem dilated_sum (n K : ℕ) (β a b : ℝ) :
    Slack.reciprocalSquares K * primitive n β (fun t => if a ≤ t ∧ t ≤ b then 1 else 0) ≤
      ∑ k ∈ square (K * ⌊(n:ℝ)^β⌋₊), intervalTerm a b k := by
  refine le_trans ?_ (sum_le_sum_of_subset_of_nonneg (f := intervalTerm a b)
    (dilation_subset n K β) ?_)
  · rw [sum_image (dilation_inj n K β), sum_product, Slack.reciprocalSquares, sum_mul]
    apply le_of_eq
    refine sum_congr rfl fun m _ => ?_
    rw [primitive, mul_sum]
    exact sum_congr rfl fun k _ => (interval_dilate a b m k).symm
  · intro k _ _
    unfold intervalTerm
    split <;> positivity

end NTL157.Angle

#print axioms NTL157.Angle.dilated_sum
