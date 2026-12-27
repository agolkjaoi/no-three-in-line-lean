import NTL157.LowLayout

/-!
# D3. Diagonal correction for unordered distinct pairs on low lines

A chart assigns distinct nonzero signed offsets to the earlier sites.
This counts the squares of the original masses without any assumption
on the filtered masses or the independence of their pass events.
-/

set_option autoImplicit false
namespace NTL157.LowRole
open Finset

/-- Each line contributes at most twice its span times the squared
per-site bound. The shell count cancels the height in the span. -/
theorem diagonal {J E I : Type} {n L M q H : ℕ} [Fact M.Prime] [NeZero L]
    {site : J → Plane.Site L E (ZMod M)} {ℓ : ZMod M →+ ZMod L}
    {C P : ℝ} {S : Finset I} {height : I → ℕ} {x : J}
    (a : Layout site ℓ n q C P) (earlier : I → Finset J)
    (sh : Shells S height H)
    (ch : ∀ i ∈ S, Nonempty (Chart site x (earlier i) (n/height i))) :
    (∑ i ∈ S, ∑ j ∈ earlier i, (site j).b^2) ≤ 8*(2*(C/n)^2)*n*H := by
  rw [← sum_fiberwise_of_maps_to sh.range]
  refine LowSum.sum_bound (fun h => S.filter (fun i => height i = h))
    (fun _ i => n/height i) (fun _ i => ∑ j ∈ earlier i, (site j).b^2)
    (by positivity) sh.count ?_ ?_
  · intro h _ i hi
    rw [← (mem_filter.mp hi).2]
    exact Nat.div_mul_le_self n _
  · intro h _ i hi
    obtain ⟨c⟩ := ch i (mem_filter.mp hi).1
    have count : (earlier i).card ≤ 2*(n/height i) := by
      rw [← Four.card_signed]
      exact card_le_card_of_injOn c.idx
        (fun j hj => Four.mem_signed.mpr (c.signed j hj)) c.injective
    calc
      _ ≤ ∑ _ ∈ earlier i, (C/n)^2 :=
        sum_le_sum fun j _ => pow_le_pow_left₀ (site j).nonneg (a.weight j) 2
      _ = ((earlier i).card:ℝ)*(C/n)^2 := by rw [sum_const, nsmul_eq_mul]
      _ ≤ 2*((n/height i:ℕ):ℝ)*(C/n)^2 :=
        mul_le_mul_of_nonneg_right (by exact_mod_cast count) (sq_nonneg _)
      _ = _ := by ring

end NTL157.LowRole

#print axioms NTL157.LowRole.diagonal
