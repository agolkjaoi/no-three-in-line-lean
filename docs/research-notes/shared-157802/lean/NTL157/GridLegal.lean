import NTL157.GridFamily

/-!
The two height ranges give exactly one direction per distinct pair.
A line occupancy bound on these ranges is equivalent to the target
predicate, even on an empty board or when the high range is empty.
-/
set_option autoImplicit false

namespace NTL157.GridLine
open Finset NoThreeLine

variable {n : ℕ} {x y z : Grid n} {d e : Dir}

theorem unique_dir (hxy : x ≠ y) (hd : good d) (he : good e)
    (hy : y ∈ line x d) (hy' : y ∈ line x e) : d = e := by
  apply parallel_eq hd he
  apply mul_left_cancel₀ (Int.natAbs_pos.mp (index_ne hy hxy.symm))
  rw [← mul_assoc, ← mul_assoc, ← (spec hy).1, ← (spec hy).2,
    (spec hy').1, (spec hy').2]
  ring

theorem pair_unique (H : ℕ) (hxy : x ≠ y) :
    ∃! d, d ∈ dirs 0 H ∪ dirs H n ∧ y ∈ line x d := by
  have primitive {d} (h : d ∈ dirs 0 H ∪ dirs H n) : good d :=
    (mem_union.mp h).elim (fun h => (mem_dirs.mp h).1) (fun h => (mem_dirs.mp h).1)
  obtain ⟨d,hd,hy⟩ := all_pairs H hxy
  exact ⟨d, ⟨hd,hy⟩, fun e h => unique_dir hxy (primitive h.1) (primitive hd) h.2 hy⟩

theorem area_of_mem (hy : y ∈ line x d) (hz : z ∈ line x d) :
    orientedArea x y z = 0 := by
  rw [orientedArea, (spec hy).1, (spec hy).2, (spec hz).1, (spec hz).2]
  ring

theorem noThree_iff_lines (H : ℕ) (s : Finset (Grid n)) :
    NoThree s ↔ ∀ x ∈ s, ∀ d ∈ dirs 0 H ∪ dirs H n, (s ∩ line x d).card ≤ 2 := by
  constructor
  · intro h x _ d _
    apply le_of_not_gt
    intro hc
    obtain ⟨u,v,w,hu,hv,hw,huv,huw,hvw⟩ := two_lt_card_iff.mp hc
    obtain ⟨hu,hu'⟩ := mem_inter.mp hu
    obtain ⟨hv,hv'⟩ := mem_inter.mp hv
    obtain ⟨hw,hw'⟩ := mem_inter.mp hw
    rw [← line_eq hu'] at hv' hw'
    exact h u hu v hv w hw huv huw hvw (area_of_mem hv' hw')
  · intro h x hx y hy z hz hxy hxz hyz ha
    obtain ⟨d,hd,hy'⟩ := all_pairs H hxy
    have hg : good d := (mem_union.mp hd).elim
      (fun h => (mem_dirs.mp h).1) (fun h => (mem_dirs.mp h).1)
    have hz' := step_of_area hg (Int.natAbs_pos.mp (index_ne hy' hxy.symm)) (spec hy') ha
    exact (not_lt_of_ge (h x hx d hd)) (two_lt_card_iff.mpr
      ⟨x,y,z,mem_inter.mpr ⟨hx,self x d⟩,mem_inter.mpr ⟨hy,hy'⟩,
        mem_inter.mpr ⟨hz,mem_line.mpr hz'⟩,hxy,hxz,hyz⟩)

end NTL157.GridLine

#print axioms NTL157.GridLine.unique_dir
#print axioms NTL157.GridLine.pair_unique
#print axioms NTL157.GridLine.area_of_mem
#print axioms NTL157.GridLine.noThree_iff_lines
