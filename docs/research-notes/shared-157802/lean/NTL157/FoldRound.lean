import NTL157.FoldBase

/-! Safety of the three upward roundings in assembly. The first lifts
two endpoint residuals to a child vertex. The second restricts these
values to a fine slope endpoint. The last includes the total term and
returns to chord ticks. Only the outer weights need to be nonnegative. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Angle Finset

theorem up_mul_bound (x d : ℕ) (hd : 0 < d) : x ≤ up x d * d := by
  have hr := Nat.mod_lt (x+d-1) hd
  have he := Nat.mod_add_div (x+d-1) d
  unfold up
  rw [mul_comm]
  omega

theorem up_bound (x d : ℕ) (hd : 0 < d) : (x:ℝ) / d ≤ (up x d : ℝ) := by
  apply (div_le_iff₀ (show (0:ℝ) < d by exact_mod_cast hd)).mpr
  exact_mod_cast up_mul_bound x d hd

private theorem round_mix {u a b c d : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1)
    (ha : a ≤ c) (hb : b ≤ d) : mix u a b ≤ mix u c d :=
  add_le_add (mul_le_mul_of_nonneg_left ha (sub_nonneg.mpr hu'))
    (mul_le_mul_of_nonneg_left hb hu)

theorem carry_bound (G : Rows) (g : ℕ) (hg : 0 < g) (E : Ends) (a : Fin 3) (e : Fin 2) :
    blend (row G g a) (fun i => (E i e : ℝ)) ≤ carry G g E a e := by
  unfold carry
  refine le_trans (le_of_eq ?_) (up_bound _ _ hg)
  unfold blend row
  push_cast
  rw [div_eq_mul_inv (∑ i, (G a i : ℝ) * (E i e : ℝ)),sum_mul]
  exact sum_congr rfl fun i _ => by ring

private theorem expand_lerp (w : Wts) (E : Ends) (u : ℝ) :
    blend w (lerp u E) = mix u (blend w (fun i => (E i 0 : ℝ)))
      (blend w (fun i => (E i 1 : ℝ))) := by
  unfold blend lerp mix
  rw [mul_sum,mul_sum,← sum_add_distrib]
  exact sum_congr rfl fun i _ => by ring

theorem piece_bound (G : Rows) (g m k : ℕ) (hg : 0 < g) (hm : 0 < m) (hk : k ≤ m)
    (E : Ends) (a : Fin 3) :
    blend (row G g a) (lerp (pos k m) E) ≤ piece G g m k E a := by
  have hm' : (0:ℝ) < m := by exact_mod_cast hm
  have hk' : pos k m ≤ 1 := (div_le_one hm').mpr (by exact_mod_cast hk)
  have hn : 0 ≤ pos k m := div_nonneg (Nat.cast_nonneg _) hm'.le
  rw [expand_lerp]
  refine le_trans (round_mix hn hk' (carry_bound G g hg E a 0) (carry_bound G g hg E a 1)) ?_
  unfold piece
  refine le_trans (le_of_eq ?_) (up_bound _ _ hm)
  rw [Nat.cast_add,Nat.cast_mul,Nat.cast_mul,Nat.cast_sub hk]
  unfold pos mix
  field_simp

theorem assemble_endpoint (G : Rows) (g m k eta : ℕ) (hg : 0 < g) (hk : k < m)
    (E U : Ends) (a : Fin 3) (e : Fin 2) :
    (blend (row G g a) (lerp (pos (k+e.val) m) E) + (eta:ℝ)*(U a e:ℝ)) / scale ≤
      assemble G g m k eta E U a e := by
  have hc := piece_bound G g m (k+e.val) hg (by omega) (by omega) E a
  refine le_trans (div_le_div_of_nonneg_right (add_le_add hc le_rfl) (Nat.cast_nonneg _)) ?_
  unfold assemble
  refine le_trans (le_of_eq ?_) (up_bound _ _ scale_pos)
  rw [Nat.cast_add,Nat.cast_mul]

theorem assemble_vertex (G : Rows) (g m k eta : ℕ) (hg : 0 < g) (hk : k < m)
    (E U : Ends) (u : ℝ) (hu : 0 ≤ u) (hu' : u ≤ 1) (a : Fin 3) :
    (blend (row G g a) (lerp (subpos k m u) E) + (eta:ℝ) * lerp u U a) / scale ≤
      lerp u (assemble G g m k eta E U) a := by
  have h := assemble_endpoint G g m k eta hg hk E U a
  refine le_trans (le_of_eq ?_) (round_mix hu hu' (h 0) (h 1))
  simp only [expand_lerp,subpos,lerp,mix,Fin.val_zero,Fin.val_one,Nat.add_zero]
  ring

theorem assemble_bound (w : Wts) (hw : Mirror.Simplex w) (G : Rows) (g m k eta : ℕ)
    (hg : 0 < g) (hk : k < m) (E U : Ends) (u : ℝ) (hu : 0 ≤ u) (hu' : u ≤ 1) :
    (coarse w G g (subpos k m u) E + (eta:ℝ) * fine w u U) / scale ≤
      fine w u (assemble G g m k eta E U) := by
  unfold coarse fine blend
  rw [mul_sum,← sum_add_distrib,div_eq_mul_inv,sum_mul]
  refine sum_le_sum fun a _ => ?_
  refine le_trans (le_of_eq ?_) (mul_le_mul_of_nonneg_left
    (assemble_vertex G g m k eta hg hk E U u hu hu' a) (hw.1 a))
  unfold blend
  ring

end NTL157.Fold

#print axioms NTL157.Fold.up_mul_bound
#print axioms NTL157.Fold.up_bound
#print axioms NTL157.Fold.carry_bound
#print axioms NTL157.Fold.piece_bound
#print axioms NTL157.Fold.assemble_endpoint
#print axioms NTL157.Fold.assemble_vertex
#print axioms NTL157.Fold.assemble_bound
