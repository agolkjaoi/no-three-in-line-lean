import NTL157.TuneInput

/-! A proper affine line meets at most n sites of the square grid.
Project onto the coordinate that determines the other one, then sum
over all lines. Intersections may be counted more than once. -/
set_option autoImplicit false
namespace NTL157.Tune
open NoThreeLine Finset
open scoped Classical

structure Wall where
  X : ℝ
  Y : ℝ
  Z : ℝ
  proper : X ≠ 0 ∨ Y ≠ 0

def Wall.onGrid {n : ℕ} (d : Wall) (p : Grid n) :=
  d.X*p.1.val + d.Y*p.2.val = d.Z

theorem Wall.card_le {n : ℕ} (d : Wall) (s : Finset (Grid n)) :
    (s.filter d.onGrid).card ≤ n := by
  have hcard : (univ : Finset (Fin n)).card = n := by simp
  apply le_trans _ hcard.le
  rcases d.proper with hx | hy
  · refine card_le_card_of_injOn Prod.snd (fun _ _ => mem_univ _) ?_
    intro p hp q hq e
    have h := (mem_filter.mp hp).2.trans (mem_filter.mp hq).2.symm
    rw [e] at h
    refine Prod.ext (Fin.ext ?_) e
    exact_mod_cast mul_left_cancel₀ hx (add_right_cancel h)
  · refine card_le_card_of_injOn Prod.fst (fun _ _ => mem_univ _) ?_
    intro p hp q hq e
    have h := (mem_filter.mp hp).2.trans (mem_filter.mp hq).2.symm
    rw [e] at h
    refine Prod.ext e (Fin.ext ?_)
    exact_mod_cast mul_left_cancel₀ hy (add_left_cancel h)

theorem wall_bound {n w : ℕ} (s : Finset (Grid n)) (d : Fin w → Wall)
    (hs : ∀ x ∈ s, ∃ i, (d i).onGrid x) : s.card ≤ w*n := by
  have sub : s ⊆ univ.biUnion (fun i => s.filter (d i).onGrid) := by
    intro x hx
    obtain ⟨i,hi⟩ := hs x hx
    exact mem_biUnion.mpr ⟨i,mem_univ i,mem_filter.mpr ⟨hx,hi⟩⟩
  refine ((card_le_card sub).trans card_biUnion_le).trans ?_
  exact (sum_le_sum (s := univ) fun i _ => (d i).card_le s).trans_eq (by simp)

end NTL157.Tune

#print axioms NTL157.Tune.Wall.card_le
#print axioms NTL157.Tune.wall_bound
