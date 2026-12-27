import NTL157.SweepAccounts
import NTL157.ListDiscount

/-!
# Part E. A state function for the discount of a list

The same counters Q and P that enforce the sweep limits can pay for all
simultaneous updates, without a separate discount register for each list.
The estimate may charge pairs after a factor has frozen. Its upper bound
is uniform over complete histories and over their prefixes.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J) (s : State J)
    (F : Finset J) (skip : J → Finset J → Prop)

def pairCost (x y : J) :=
  2*(s.Q x y + if skip x (a.net.link x y) ∨ skip y (a.net.link x y)
    then 0 else s.P (a.net.link x y))

def cost := ∑ z ∈ F.offDiag, a.pairCost s skip z.1 z.2

def active (i : J) :=
  F.filter fun x => x ∈ s.live.erase i ∧ 0 < a.c s (a.net.link i x) ∧
    ¬skip x (a.net.link i x)

omit [DecidableEq J] in
theorem cost_start : a.cost a.start F skip = 0 := by
  simp [cost, pairCost, start]

variable (i : J) (X : Bool)

theorem pairCost_mono (hp : 0 ≤ s.credit i) (x y : J) :
    a.pairCost s skip x y ≤ a.pairCost (a.advance s i X) skip x y := by
  simp only [pairCost, advance, attempt]
  split_ifs <;> linarith

/-- On their common line the trial increases P and neither active factor
omits this line. Away from it the trial increases Q. -/
theorem pairCost_inc {x y : J} (hne : x ≠ y)
    (hx : x ∈ a.active s F skip i) (hy : y ∈ a.active s F skip i) :
    a.pairCost (a.advance s i X) skip x y - a.pairCost s skip x y = 2*s.credit i := by
  obtain ⟨_,hx,hcx,hox⟩ := mem_filter.mp hx
  obtain ⟨_,hy,hcy,hoy⟩ := mem_filter.mp hy
  by_cases hi : i ∈ a.net.link x y
  · obtain ⟨hl,hxl,hyl⟩ := a.net.joins x y hne
    rw [a.net.unique hl hi hxl (mem_erase.mp hx).1.symm] at hox
    rw [a.net.unique hl hi hyl (mem_erase.mp hy).1.symm] at hoy
    have hn : ¬a.charge s i x y := fun h => h.2.2.2.1 hi
    simp only [pairCost,advance,attempt,if_neg hn,if_pos hi,if_neg (not_or.mpr ⟨hox,hoy⟩)]
    ring
  · have hc : a.charge s i x y := ⟨hne,hx,hy,hi,hcx,hcy⟩
    simp only [pairCost,advance,attempt,if_pos hc,if_neg hi]
    ring

theorem cost_inc (hp : 0 ≤ s.credit i) :
    a.cost s F skip + (a.active s F skip i).offDiag.card * (2*s.credit i) ≤
      a.cost (a.advance s i X) F skip := by
  rw [← le_sub_iff_add_le',cost,cost,← sum_sub_distrib]
  let Δ (z : J × J) := a.pairCost (a.advance s i X) skip z.1 z.2 - a.pairCost s skip z.1 z.2
  calc
    _ = ∑ _ ∈ (a.active s F skip i).offDiag, 2*s.credit i := by
      rw [sum_const,nsmul_eq_mul]
    _ = ∑ z ∈ (a.active s F skip i).offDiag, Δ z := by
      refine sum_congr rfl fun z hz => ?_
      obtain ⟨hx,hy,hne⟩ := mem_offDiag.mp hz
      exact (a.pairCost_inc s F skip i X hne hx hy).symm
    _ ≤ ∑ z ∈ F.offDiag, Δ z := by
      have hs : a.active s F skip i ⊆ F := filter_subset _ _
      exact sum_le_sum_of_subset_of_nonneg (offDiag_mono hs)
        (fun z _ _ => sub_nonneg.mpr (a.pairCost_mono s skip i X hp z.1 z.2))

theorem charge_step (hp : 0 ≤ s.credit i) (hp1 : s.credit i ≤ 1/2) :
    Real.exp (-a.cost (a.advance s i X) F skip) ≤
      Real.exp (-a.cost s F skip) * Score.discount (s.credit i) (a.active s F skip i).card := by
  apply (Real.exp_le_exp_of_le (neg_le_neg (a.cost_inc s F skip i X hp))).trans
  rw [neg_add,Real.exp_add]
  exact mul_le_mul_of_nonneg_left (discount_step _ hp hp1) (Real.exp_pos _).le

omit [DecidableEq J] in
theorem cost_uniform {c k : ℕ} {B L : ℝ}
    (hk : 0 < k) (hc : F.card ≤ c*k+1) (hn : 0 ≤ B)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y → a.pairCost s skip x y ≤ 2*B)
    (budget : (c:ℝ)*(c+1)*(2*B) ≤ L) :
    a.cost s F skip ≤ L*(k:ℝ)^2 := by
  calc
    _ ≤ ∑ _ ∈ F.offDiag, 2*B := by
      refine sum_le_sum fun z hz => ?_
      obtain ⟨hx,hy,hne⟩ := mem_offDiag.mp hz
      exact pairs z.1 hx z.2 hy hne
    _ = (F.offDiag.card:ℝ)*(2*B) := by rw [sum_const,nsmul_eq_mul]
    _ ≤ (c:ℝ)*(c+1)*(k:ℝ)^2 * (2*B) :=
      mul_le_mul_of_nonneg_right (ordered_count hk hc) (by positivity)
    _ = (c:ℝ)*(c+1)*(2*B)*(k:ℝ)^2 := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right budget (sq_nonneg _)

variable {a} {k : ℕ} {l : List (J × Bool)}

omit [DecidableEq J] in
private theorem four_le (h : a.Fit) : 4 ≤ 4/a.ε :=
  (le_div_iff₀ h.eps).mpr (by linarith only [h.eps1])

/-- The common line is omitted at an endpoint of every pair. -/
theorem Path.cost_line (h : a.Fit) (q : a.Path l) {L : Finset J}
    (hl : L ∈ a.net.lines) (sub : F ⊆ L)
    (omitLine : ∀ x ∈ F, ∀ y ∈ F, x ≠ y → skip x L ∨ skip y L)
    (hk : 0 < k) (hc : F.card ≤ k+1) :
    a.cost (a.run l) F skip ≤ 96*(4/a.ε)*a.t*(k:ℝ)^2 := by
  have ht := h.pos.le
  apply a.cost_uniform (a.run l) F skip (c := 1) (B := 3*a.t)
    hk (by simpa using hc) (by positivity)
  · intro x hx y hy hne
    rw [pairCost, a.net.unique hl (sub hx) (sub hy) hne, if_pos (omitLine x hx y hy hne),add_zero]
    exact mul_le_mul_of_nonneg_left ((q.limits h).1 x y) (by norm_num)
  · norm_num
    linarith only [ht,mul_le_mul_of_nonneg_right (four_le h) ht]

/-- Pair lists may use every line and contain at most three block
sites per step. The estimate allows arbitrary omissions. -/
theorem Path.cost_pair (h : a.Fit) (q : a.Path l)
    (hk : 0 < k) (hc : F.card ≤ 3*k+1) :
    a.cost (a.run l) F skip ≤ 96*(4/a.ε)*(k:ℝ)^2 := by
  have hK := four_le h
  have ht := h.pos.le
  apply a.cost_uniform (a.run l) F skip (B := 3*a.t + 2*(4/a.ε)) hk hc (by linarith)
  · intro x hx y hy hne
    unfold pairCost
    apply mul_le_mul_of_nonneg_left _ (by norm_num : (0:ℝ) ≤ 2)
    apply add_le_add ((q.limits h).1 x y)
    split
    · linarith only [hK]
    · exact ((q.limits h).2 _ (a.net.joins x y hne).1).1
  · norm_num
    linarith only [hK,h.small,h.eps1]

/-- Retirement lists are restricted to light links even between
sites belonging to different blocks of the list. -/
theorem Path.cost_retirement (h : a.Fit) (q : a.Path l)
    (light : ∀ x ∈ F, ∀ y ∈ F, x ≠ y → a.A (a.net.link x y) ≤ a.t)
    (hk : 0 < k) (hc : F.card ≤ 2*k+1) :
    a.cost (a.run l) F skip ≤ 96*(4/a.ε)*a.t*(k:ℝ)^2 := by
  have hK := four_le h
  have ht := h.pos.le
  have hb := mul_le_mul_of_nonneg_right hK ht
  apply a.cost_uniform (a.run l) F skip (B := 3*a.t + 5*(4/a.ε)*a.t)
    hk hc (by linarith only [ht,hb])
  · intro x hx y hy hne
    unfold pairCost
    apply mul_le_mul_of_nonneg_left _ (by norm_num : (0:ℝ) ≤ 2)
    apply add_le_add ((q.limits h).1 x y)
    split
    · linarith only [ht,hb]
    · exact ((q.limits h).2 _ (a.net.joins x y hne).1).2 (light x hx y hy hne)
  · norm_num
    linarith only [ht,hb]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.cost_start
#print axioms NTL157.Sweep.Params.pairCost_inc
#print axioms NTL157.Sweep.Params.cost_inc
#print axioms NTL157.Sweep.Params.charge_step
#print axioms NTL157.Sweep.Params.cost_uniform
#print axioms NTL157.Sweep.Params.Path.cost_line
#print axioms NTL157.Sweep.Params.Path.cost_pair
#print axioms NTL157.Sweep.Params.Path.cost_retirement
