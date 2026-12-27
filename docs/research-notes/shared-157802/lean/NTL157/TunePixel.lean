import NTL157.TuneInput

/-! Midpoint sampling on the 160 by 160 table. The lower bound discards two
coordinate slots per interval to avoid endpoint conventions. -/
set_option autoImplicit false
namespace NTL157.Tune

open NoThreeLine Finset

def pixel {n : ℕ} (p : Fin n) : Fin 160 :=
  ⟨160 * (2 * p.val + 1) / (2 * n), by
    have hp := p.isLt
    rw [Nat.div_lt_iff_lt_mul (by omega : 0 < 2 * n)]
    omega⟩

def pixel2 {n : ℕ} (p : Grid n) : Grid 160 := (pixel p.1, pixel p.2)

variable {n : ℕ}

private def inside (i : Fin 160) (k : Fin (n/160 - 2)) : Fin n :=
  ⟨n * i.val / 160 + 1 + k.val, by
    have h := Nat.mul_le_mul_left n (show i.val + 1 ≤ 160 from i.isLt)
    rw [Nat.mul_succ, Nat.mul_comm n 160] at h
    omega⟩

private theorem pixel_inside (i : Fin 160) (k : Fin (n/160 - 2)) :
    pixel (inside i k) = i := by
  have hk := k.isLt
  have hn : 0 < 2*n := by omega
  apply Fin.ext
  change 160 * (2 * (n * i.val / 160 + 1 + k.val) + 1) / (2 * n) = i.val
  apply le_antisymm
  · apply Nat.le_of_lt_succ
    rw [Nat.div_lt_iff_lt_mul hn, Nat.mul_comm (i.val + 1), Nat.mul_assoc, Nat.mul_succ n i.val]
    omega
  · rw [Nat.le_div_iff_mul_le hn, Nat.mul_comm i.val, Nat.mul_assoc]
    omega

private theorem inside_inj (i : Fin 160) : Function.Injective (inside (n := n) i) := by
  intro k l h
  exact Fin.ext (Nat.add_left_cancel (congrArg Fin.val h))

theorem pixel_card (i : Grid 160) :
    (n/160 - 2)^2 ≤ (univ.filter fun p : Grid n => pixel2 p = i).card := by
  have hc : (univ : Finset (Grid (n/160 - 2))).card = (n/160 - 2)^2 := by
    simp [Grid, sq]
  rw [← hc]
  apply card_le_card_of_injOn (fun k => (inside i.1 k.1, inside i.2 k.2))
  · intro k _
    exact mem_filter.mpr ⟨mem_univ _, Prod.ext (pixel_inside i.1 k.1) (pixel_inside i.2 k.2)⟩
  · intro k _ l _ h
    exact Prod.ext (inside_inj i.1 (congrArg Prod.fst h)) (inside_inj i.2 (congrArg Prod.snd h))

end NTL157.Tune

#print axioms NTL157.Tune.pixel_card
