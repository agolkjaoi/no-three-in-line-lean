import NTL157.GridExact

/-! Large loads force low height. Full-line capacity passes to the sweep. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} {ε s : ℝ}

def load (x : Grid n) (f : Grid n → ℝ) (d : Dir) := ∑ j ∈ line x d, f j

theorem line_card (x : Grid n) {d : Dir} (hd : good d) (hh : ht d ≤ n) :
    (line x d).card * ht d ≤ 3*n := by
  let k := n / ht d
  have h : (line x d).card ≤ (Icc (-(k:ℤ)) k).card := by
    apply card_le_card_of_injOn (idx x d) _ (index_inj x d)
    intro j hj
    have hi : (idx x d j).natAbs ≤ k := short hd hj
    exact mem_Icc.mpr (by omega)
  rw [Int.card_Icc] at h
  have hc : (line x d).card ≤ 2*k+1 := by omega
  apply (Nat.mul_le_mul_right (ht d) hc).trans
  rw [add_mul, one_mul, mul_assoc]
  have he : k*ht d ≤ n := Nat.div_mul_le_self _ _
  omega

namespace Design
variable (a : Design n L M E)

def largeDirs (x : Grid n) (f : Grid n → ℝ) (s : ℝ) :=
  (dirs 0 a.H ∪ dirs a.H n).filter fun d => s < load x f d

theorem capacity {f : Grid n → ℝ} (hf : a.Field f) (x : Grid n) {κ T : ℝ}
    (base : ∀ d ∈ dirs 0 a.H, load x (fun j => (a.site j).b) d ≤ T-κ)
    (small : 1/a.U ≤ κ) (high : a.cap ≤ T) :
    ∀ d ∈ dirs 0 a.H ∪ dirs a.H n, load x f d ≤ T := by
  intro d hd
  rcases mem_union.mp hd with h|h
  · exact (hf.low x d h).trans ((add_le_add (base d h) small).trans_eq (sub_add_cancel T κ))
  · exact (hf.high x d h).trans high

variable [NeZero L]

theorem cut_le (b : a.Margins ε) : a.H ≤ n := by
  have hu : 1 ≤ a.U := by linarith only [b.large]
  have hh : (a.H:ℝ) ≤ a.U^12 :=
    Nat.floor_le (pow_nonneg (zero_le_one.trans hu) _)
  exact_mod_cast (hh.trans ((pow_le_pow_right₀ hu (by decide : 12 ≤ 128)).trans_eq b.root))

theorem baseline_load (b : a.Margins ε) (x : Grid n) {d : Dir} (hd : d ∈ dirs 0 a.H) :
    load x (fun j => (a.site j).b) d ≤ 3*a.C/(ht d:ℝ) := by
  obtain ⟨hg,hp,hh⟩ := mem_dirs.mp hd
  have hu := (a.lines b).up
  have hn : 0 < (n:ℝ) := by rw [← b.root]; exact pow_pos hu 128
  have hh' : 0 < (ht d:ℝ) := by exact_mod_cast hp
  have hc : ((line x d).card:ℝ)*(ht d:ℝ) ≤ 3*(n:ℝ) := by
    exact_mod_cast line_card x hg (hh.trans (a.cut_le b))
  calc
    _ ≤ ∑ _j ∈ line x d, a.C/n := sum_le_sum fun j _ => a.layout.weight j
    _ = ((line x d).card:ℝ)*(a.C/n) := by rw [sum_const, nsmul_eq_mul]
    _ ≤ _ := by
      rw [← mul_div_assoc, div_le_div_iff₀ hn hh']
      calc
        _ = a.C * ((line x d).card * (ht d:ℝ)) := by ring
        _ ≤ a.C * (3*(n:ℝ)) := mul_le_mul_of_nonneg_left hc b.pos.le
        _ = _ := by ring

theorem large_bound (b : a.Margins ε) {f : Grid n → ℝ} (hf : a.Field f)
    (x : Grid n) (low : 2/a.U ≤ s) (high : a.cap ≤ s)
    {d : Dir} (hd : d ∈ a.largeDirs x f s) :
    good d ∧ 0 ≤ load x f d ∧ load x f d ≤ (6*a.C)/(ht d:ℝ) := by
  obtain ⟨hs,hgt⟩ := mem_filter.mp hd
  have hm : d ∈ dirs 0 a.H := (mem_union.mp hs).resolve_right
    (fun h => (not_lt_of_ge ((hf.high x d h).trans high)) hgt)
  have hp : 0 < s := lt_of_lt_of_le (div_pos (by norm_num) (a.lines b).up) low
  refine ⟨(mem_dirs.mp hm).1, (hp.trans hgt).le, ?_⟩
  have hu : load x f d ≤ 3*a.C/(ht d:ℝ) + 1/a.U :=
    (hf.low x d hm).trans (add_le_add (a.baseline_load b x hm) le_rfl)
  simp only [div_eq_mul_inv] at hu low ⊢
  linarith only [hu,low,hgt]

end Design
end NTL157.GridLine

#print axioms NTL157.GridLine.line_card
#print axioms NTL157.GridLine.Design.cut_le
#print axioms NTL157.GridLine.Design.baseline_load
#print axioms NTL157.GridLine.Design.capacity
#print axioms NTL157.GridLine.Design.large_bound
