import NTL157.TuneRiskPair

/-! The low/high split is internal. At every low direction the
role-dependent primitive-height constraint is automatically satisfied. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open Finset NoThreeLine GridLine Plane
open scoped Classical

variable {n : ℕ} {U : ℝ}

theorem low_limit (hn : 1 ≤ n) (hu : 0 < U) (hr : U^128 = (n:ℝ))
    (v i j : Table.Role) :
    (Four.boundary U:ℝ) ≤ (n:ℝ)^(1-(Table.discount v i j:ℝ)/Table.F) := by
  have he : 12*46875000000 + Table.discount v i j ≤ Table.F := by
    have h := Table.data i
    unfold Table.F Table.discount Table.common
    dsimp only
    split <;> try split
    all_goals omega
  refine (Nat.floor_le (by positivity : 0 ≤ U^12)).trans ?_
  rw [← root_tick hu hr,← power_mul]
  apply Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn)
  rw [le_sub_iff_add_le,← add_div,div_le_iff₀ (by norm_num [Table.F] : (0:ℝ) < Table.F),one_mul]
  exact_mod_cast he

theorem low_line {d : Dir} (hn : 1 ≤ n) (hu : 0 < U) (hr : U^128 = (n:ℝ))
    (hd : ht d ≤ Four.boundary U) (x : Grid n) (S : Finset (Grid n))
    (f : Grid n → ℝ) (r : Grid n → Table.Role) :
    Pairs.risk S f = lineRisk x d S f r := by
  unfold Pairs.risk lineRisk
  refine congrArg (fun t : ℝ => t/2) (sum_congr rfl fun y _ => sum_congr rfl fun z _ => ?_)
  have hb := (Nat.cast_le.mpr hd).trans (low_limit hn hu hr (r x) (r y) (r z))
  by_cases he : y = z
  · simp [he]
  · rw [if_neg he,if_pos ⟨he,hb⟩]

theorem dirs_split (hn : 1 ≤ n) (hu : 0 < U) (hr : U^128 = (n:ℝ)) :
    dirs 0 n = dirs 0 (Four.boundary U) ∪ dirs (Four.boundary U) n := by
  have h₁ : 1 ≤ U := by
    rw [← root_tick hu hr]
    exact Real.one_le_rpow (by exact_mod_cast hn : (1:ℝ) ≤ n) (by positivity)
  have hh : Four.boundary U ≤ n :=
    Nat.cast_le.mp ((Nat.floor_le (by positivity : 0 ≤ U^12)).trans
      ((pow_le_pow_right₀ h₁ (by decide : 12 ≤ 128)).trans_eq hr))
  ext d
  rw [mem_union,mem_dirs,mem_dirs,mem_dirs]
  constructor
  · rintro ⟨hg,hp,hq⟩
    rcases le_or_gt (ht d) (Four.boundary U) with h|h
    · exact .inl ⟨hg,hp,h⟩
    · exact .inr ⟨hg,h,hq⟩
  · rintro (⟨hg,hp,hq⟩|⟨hg,hp,hq⟩)
    · exact ⟨hg,hp,hq.trans hh⟩
    · exact ⟨hg,ht_pos hg,hq⟩

end NTL157.Tune

#print axioms NTL157.Tune.low_limit
#print axioms NTL157.Tune.low_line
#print axioms NTL157.Tune.dirs_split
