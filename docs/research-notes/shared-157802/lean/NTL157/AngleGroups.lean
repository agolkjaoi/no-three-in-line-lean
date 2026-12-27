import NTL157.AngleBase

/-! Split the ordered risk sum by pieces of the predecessor partition.
Dropping the unequal-point restriction in each group gives an upper
bound, including when both points belong to the same piece. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle

open Tune NoThreeLine GridLine Finset
open scoped Classical

variable {n u : ℕ}

def crowd (p : Picture n) (v : Pieces u) (x : Grid n) (d : Dir) (i : Fin u) :=
  (p.before x d).filter (v.region i)

def count (p : Picture n) (v : Pieces u) (x : Grid n) (d : Dir) (i : Fin u) : ℝ :=
  ((crowd p v x d i).card:ℝ) / n

theorem count_small (p : Picture n) (v : Pieces u) (x : Grid n)
    {d : Dir} (hd : d ∈ shell 1) (i : Fin u) : count p v x d i ≤ 3 := by
  have hn : 0 < n := Nat.zero_lt_of_lt x.1.isLt
  have sub : crowd p v x d i ⊆ line x d := by
    intro y hy
    exact (mem_erase.mp (mem_filter.mp (mem_filter.mp hy).1).1).2
  obtain ⟨hg,hh⟩ := mem_shell.mp hd
  have hc := line_card x hg (hh.le.trans hn)
  rw [hh,mul_one] at hc
  unfold count
  rw [div_le_iff₀ (by positivity : (0:ℝ) < n)]
  exact_mod_cast (card_le_card sub).trans hc

private theorem crowd_sum (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (d : Dir) (f : Grid n → ℝ) :
    ∑ y ∈ p.before x d, f y = ∑ i, ∑ y ∈ crowd p v x d i, f y := by
  simp only [crowd,sum_filter]
  rw [sum_comm (s := (univ : Finset (Fin u)))]
  refine sum_congr rfl fun y hy => ?_
  obtain ⟨i,hi⟩ := (hv.partition y).mpr (mem_filter.mp hy).2.1
  rw [sum_eq_single i]
  · rw [if_pos hi]
  · intro j _ hji
    exact if_neg (fun hj => hji (hv.unique y j i hj hi))
  · exact fun h => (h (mem_univ i)).elim

private theorem crowd_pairs (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (d : Dir) (f : Grid n → Grid n → ℝ) :
    (∑ y ∈ p.before x d, ∑ z ∈ p.before x d, f y z) =
      ∑ i, ∑ j, ∑ y ∈ crowd p v x d i, ∑ z ∈ crowd p v x d j, f y z := by
  rw [crowd_sum p v hv x d]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_comm (s := (univ : Finset (Fin u)))]
  exact sum_congr rfl fun y _ => crowd_sum p v hv x d (f y)

theorem grouped (a : Density) (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (d : Dir) :
    2*lineRisk x d (p.before x d) a.sample p.role ≤
      ∑ i, ∑ j, if (ht d:ℝ) ≤ (n:ℝ)^(Table.beta (p.role x) (v.role i) (v.role j))
        then (a.g (v.cell i)*a.g (v.cell j))*(count p v x d i * count p v x d j)
        else 0 := by
  rw [lineRisk,mul_div_cancel₀ _ (by norm_num : (2:ℝ) ≠ 0),crowd_pairs p v hv x d]
  refine sum_le_sum fun i _ => sum_le_sum fun j _ => ?_
  let b := (ht d:ℝ) ≤ (n:ℝ)^(Table.beta (p.role x) (v.role i) (v.role j))
  let t := (a.g (v.cell i)/n)*(a.g (v.cell j)/n)
  have hp : 0 ≤ t := mul_nonneg (div_nonneg (a.nonneg _) (Nat.cast_nonneg _))
    (div_nonneg (a.nonneg _) (Nat.cast_nonneg _))
  refine le_trans (b := ∑ _y ∈ crowd p v x d i, ∑ _z ∈ crowd p v x d j,
    if b then t else 0) ?_ ?_
  · refine sum_le_sum fun y hy => sum_le_sum fun z hz => ?_
    have hi := (mem_filter.mp hy).2
    have hj := (mem_filter.mp hz).2
    rw [hv.roles i y hi,hv.roles j z hj,Density.sample,Density.sample,
      hv.cells i y hi,hv.cells j z hj]
    change (if y ≠ z ∧ b then t else 0) ≤ if b then t else 0
    by_cases hb : b
    · simp only [hb,and_true,if_true]
      split <;> first | exact le_rfl | exact hp
    · simp [hb]
  · simp only [sum_const,nsmul_eq_mul,count]
    change _ ≤ if b then _ else _
    by_cases hb : b
    · simp only [if_pos hb,t,div_eq_mul_inv]
      exact le_of_eq (by ring)
    · simp [hb]

end NTL157.Angle

#print axioms NTL157.Angle.count_small
#print axioms NTL157.Angle.grouped
