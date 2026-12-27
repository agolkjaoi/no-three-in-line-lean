import NTL157.Penalty
import Mathlib.Data.Finset.Card

/-!
Part E, line alarms. Every block adds one unused point of the line,
different from its root. The ordered list is stored in reverse.
All admissible lists of length k are retained, including those with
the same final set in different orders. The weight at a prefix can be
computed using its set since only distinct points are admitted.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.LineTree

open Finset Score
open scoped Classical

variable {σ J : Type} {k : ℕ} {v : J} {T : Finset J}

/-- The only sites removed from a continuation are its root and
the previously selected sites of this prefix. -/
def blocked (T : Finset J) (v : J) (xs : List J) := T ∩ insert v xs.toFinset

def fresh (T : Finset J) (v : J) (xs : List J) := T \ blocked T v xs

def children (T : Finset J) (v : J) (xs : List J) :=
  (fresh T v xs).image fun i => i :: xs

def valid (T : Finset J) (v : J) (xs : List J) : Prop :=
  xs.Nodup ∧ v ∉ xs ∧ ∀ j ∈ xs, j ∈ T

theorem mem_fresh {xs : List J} {j : J} :
    j ∈ fresh T v xs ↔ j ∈ T ∧ j ≠ v ∧ j ∉ xs := by
  simp only [fresh, blocked, mem_sdiff, mem_inter, mem_insert, List.mem_toFinset]
  tauto

theorem throughout_lists {node leaf : List J → Prop}
    (hn : ∀ xs, valid T v xs → xs.length < k → node xs)
    (hl : ∀ xs, valid T v xs → xs.length = k → leaf xs) :
    throughout (children T v) node leaf k [] := by
  suffices ∀ d xs, valid T v xs → xs.length + d = k →
      throughout (children T v) node leaf d xs from
    this k [] (by simp [valid]) (by simp)
  intro d
  induction d with
  | zero =>
    intro xs hx hlen
    exact hl xs hx hlen
  | succ d ih =>
    intro xs hx hlen
    refine ⟨hn xs hx (by omega), ?_⟩
    intro ys hy
    obtain ⟨i,hi,rfl⟩ := mem_image.mp hy
    obtain ⟨hm,hv,hf⟩ := mem_fresh.mp hi
    refine ih _ ⟨List.nodup_cons.mpr ⟨hf,hx.1⟩,?_,?_⟩ (by simp only [List.length_cons]; omega)
    · simp [hx.2.1,Ne.symm hv]
    · intro j hj
      rcases List.mem_cons.mp hj with rfl|hj
      · exact hm
      · exact hx.2.2 j hj

/-- A bound B per site makes the discarded mass at most k B at every
proper prefix. At depth k-1 this includes all k excluded positions. -/
theorem fresh_lower {g : J → ℝ} {B a : ℝ}
    (hB : 0 ≤ B) (upper : ∀ j ∈ T, g j ≤ B) (ha : a + k*B ≤ ∑ j ∈ T, g j)
    (v : J) (xs : List J) (hlen : xs.length < k) :
    a ≤ ∑ j ∈ fresh T v xs, g j := by
  have sub : blocked T v xs ⊆ T := inter_subset_left
  have count : (blocked T v xs).card ≤ k := by
    have hs : blocked T v xs ⊆ insert v xs.toFinset := inter_subset_right
    apply (card_le_card hs).trans
    exact (card_insert_le _ _).trans ((Nat.succ_le_succ xs.toFinset_card_le).trans hlen)
  have small : ∑ j ∈ blocked T v xs, g j ≤ k*B := by
    apply (sum_le_sum (s := blocked T v xs) (fun j hj => upper j (sub hj))).trans
    rw [sum_const,nsmul_eq_mul]
    exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr count) hB
  rw [← sum_sdiff sub] at ha
  unfold fresh
  linarith only [ha,small]

def product (z : ℝ) (g : J → ℝ) (xs : List J) := z * ∏ i ∈ xs.toFinset, g i

theorem factor (z : ℝ) (g : J → ℝ) (T : Finset J) (v : J) (xs : List J) :
    ∑ ys ∈ children T v xs, product z g ys =
      (∑ i ∈ fresh T v xs, g i) * product z g xs := by
  have inj : Set.InjOn (fun i => i :: xs) ↑(fresh T v xs) := by
    intro i _ j _ h
    exact (List.cons.inj h).1
  rw [children,sum_image inj,sum_mul]
  refine sum_congr rfl fun i hi => ?_
  have hf : i ∉ xs.toFinset := by simpa using (mem_fresh.mp hi).2.2
  rw [product,product, List.toFinset_cons,prod_insert hf]
  ring

theorem product_nn {z : ℝ} {g : J → ℝ} (hz : 0 ≤ z) (nn : ∀ i ∈ T, 0 ≤ g i)
    {xs : List J} (hx : valid T v xs) : 0 ≤ product z g xs :=
  mul_nonneg hz <| prod_nonneg fun i hi => nn i (hx.2.2 i (List.mem_toFinset.mp hi))

/-- The tree for a single line and root. At an alarm we use
a = (1+η) M + t, with M the initial load of the line. -/
structure Data (σ J : Type) where
  line : Finset J
  root : J
  k : ℕ
  a : ℝ
  M : ℝ
  scale : ℝ
  positive : 0 < a
  budget : 0 ≤ M
  scale_nn : 0 ≤ scale
  φ : σ → List J → ℝ

namespace Data
variable (D : Data σ J) {s l r : σ} {p : ℝ}

def tree : Alarm σ where
  Prefix := List J
  children := children D.line D.root
  root := []
  k := D.k
  φ := D.φ
  a := D.a
  M := D.M
  scale := D.scale
  positive := D.positive
  budget := D.budget
  scale_nn := D.scale_nn

theorem initial (g : J → ℝ) (nn : ∀ i ∈ D.line, 0 ≤ g i)
    (cost : ∑ i ∈ D.line, g i ≤ D.M)
    (leaf : ∀ xs, valid D.line D.root xs → xs.length = D.k →
      D.φ s xs ≤ product 1 g xs) : D.tree.Initial s := by
  refine ⟨product 1 g, by simp [tree,product], throughout_lists ?_ leaf⟩
  intro xs hx _
  change (∑ ys ∈ children D.line D.root xs, product 1 g ys) ≤ D.M * product 1 g xs
  rw [factor]
  have sub : fresh D.line D.root xs ⊆ D.line := sdiff_subset
  exact mul_le_mul_of_nonneg_right
    ((sum_le_sum_of_subset_of_nonneg sub (fun i hi _ => nn i hi)).trans cost)
    (product_nn zero_le_one nn hx)

/-- Only complete lists must satisfy the local discounted comparison. -/
theorem step (leaf : ∀ xs, valid D.line D.root xs → xs.length = D.k →
    average p (D.φ l xs) (D.φ r xs) ≤ D.φ s xs) : D.tree.Step s l r p :=
  throughout_lists (fun _ _ _ => trivial) leaf

theorem nonneg (leaf : ∀ xs, valid D.line D.root xs → xs.length = D.k →
    0 ≤ D.φ s xs) : D.tree.Nonnegative s :=
  throughout_lists (fun _ _ _ => trivial) leaf

/-- At the terminal state, take g i to be the trial probability divided
by the omitted pre-trial line product, and zero on skips. -/
theorem covers (g : J → ℝ) {z m c B : ℝ} (hz : 0 ≤ z) (credit : c ≤ m*z)
    (nn : ∀ i ∈ D.line, 0 ≤ g i) (hB : 0 ≤ B) (upper : ∀ i ∈ D.line, g i ≤ B)
    (alarm : D.a + D.k*B ≤ ∑ i ∈ D.line, g i)
    (leaf : ∀ xs, valid D.line D.root xs → xs.length = D.k →
      product z g xs ≤ D.scale * D.φ s xs) : D.tree.Covers s m c := by
  refine ⟨product z g, by simpa [tree,product] using credit, throughout_lists ?_ leaf⟩
  intro xs hx hlen
  change D.a * product z g xs ≤ ∑ ys ∈ children D.line D.root xs, product z g ys
  rw [factor]
  exact mul_le_mul_of_nonneg_right (fresh_lower hB upper alarm D.root xs hlen)
    (product_nn hz nn hx)

/-- In the parameter range of E1 the single-line trigger pays the
entire prefix exclusion cost. Set η = ε/8 in the grid application. -/
theorem covers_line (g : J → ℝ) {z m c b t η : ℝ} (hz : 0 ≤ z) (credit : c ≤ m*z)
    (hb : 0 ≤ b) (ht : 3*(D.k:ℝ)*b ≤ t)
    (bounds : ∀ i ∈ D.line, 0 ≤ g i ∧ g i ≤ 2*b)
    (target : D.a = (1+η)*D.M + t)
    (alarm : (1+η)*D.M + 2*t < ∑ i ∈ D.line, g i)
    (leaf : ∀ xs, valid D.line D.root xs → xs.length = D.k →
      product z g xs ≤ D.scale * D.φ s xs) : D.tree.Covers s m c := by
  refine D.covers g hz credit (fun i hi => (bounds i hi).1)
    (mul_nonneg (by norm_num) hb) (fun i hi => (bounds i hi).2) ?_ leaf
  have hm : 0 ≤ (D.k:ℝ)*b := mul_nonneg (Nat.cast_nonneg _) hb
  linarith only [target, alarm, ht, hm]

end Data

end NTL157.Sweep.LineTree

#print axioms NTL157.Sweep.LineTree.throughout_lists
#print axioms NTL157.Sweep.LineTree.fresh_lower
#print axioms NTL157.Sweep.LineTree.factor
#print axioms NTL157.Sweep.LineTree.Data.initial
#print axioms NTL157.Sweep.LineTree.Data.step
#print axioms NTL157.Sweep.LineTree.Data.nonneg
#print axioms NTL157.Sweep.LineTree.Data.covers
#print axioms NTL157.Sweep.LineTree.Data.covers_line
