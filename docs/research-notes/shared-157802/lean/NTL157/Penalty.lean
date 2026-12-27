import NTL157.Score

/-!
Part E. Each alarm at a site has its own finite tree, depth, initial
budget and terminal threshold. On termination a site may have triggered
many alarms. One covering tree is enough for that site's unpaid credit.
Partitioning the record indices by root makes every charge disjoint
from those used for different sites.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset Score
open scoped Classical

variable {σ J R : Type}

/-- One witness tree. Prefixes encode all choices that must be counted
with multiplicity. The parameter scale can be taken to be exp J. -/
structure Alarm (σ : Type) where
  Prefix : Type
  children : Prefix → Finset Prefix
  root : Prefix
  k : ℕ
  φ : σ → Prefix → ℝ
  a : ℝ
  M : ℝ
  scale : ℝ
  positive : 0 < a
  budget : 0 ≤ M
  scale_nn : 0 ≤ scale

namespace Alarm
variable (A : Alarm σ) {s l r : σ} {p m c : ℝ}

def pay (m : ℝ) (s : σ) :=
  penalty A.children (A.φ s) A.k A.root m A.scale A.a

def rate := A.scale * (A.M / A.a)^A.k

/-- The prefix mass product starts at one. -/
def Initial (s : σ) : Prop :=
  ∃ w : A.Prefix → ℝ, w A.root = 1 ∧
    throughout A.children (fun x => ∑ y ∈ A.children x, w y ≤ A.M * w x)
      (fun x => A.φ s x ≤ w x) A.k A.root

def Step (s l r : σ) (p : ℝ) : Prop :=
  throughout A.children (fun _ => True)
    (fun x => average p (A.φ l x) (A.φ r x) ≤ A.φ s x) A.k A.root

def Nonnegative (s : σ) : Prop :=
  throughout A.children (fun _ => True) (fun x => 0 ≤ A.φ s x) A.k A.root

/-- The realized prefix product includes the frozen root weight Z.
The credit c is m Z for a skipped site. Using ≤ also permits partial
coverage of a smaller accounting entry. -/
def Covers (s : σ) (m c : ℝ) : Prop :=
  ∃ w : A.Prefix → ℝ, c ≤ m * w A.root ∧
    throughout A.children (fun x => A.a * w x ≤ ∑ y ∈ A.children x, w y)
      (fun x => w x ≤ A.scale * A.φ s x) A.k A.root

theorem initial (hm : 0 ≤ m) (h : A.Initial s) :
    A.pay m s ≤ m * A.rate := by
  obtain ⟨w,hw,h⟩ := h
  rw [rate, ← mul_assoc]
  exact penalty_initial A.positive A.budget hm A.scale_nn hw h

theorem step (hm : 0 ≤ m) (h : A.Step s l r p) :
    average p (A.pay m l) (A.pay m r) ≤ A.pay m s := by
  have h' := total_step (p := p) (f := A.φ s) (f₀ := A.φ l) (f₁ := A.φ r) h
  have hb := mul_le_mul_of_nonneg_left h'
    (div_nonneg (mul_nonneg hm A.scale_nn) (pow_nonneg A.positive.le A.k))
  unfold pay penalty average
  unfold average at hb
  exact le_trans (le_of_eq (by ring)) hb

private theorem total_nonneg {T : Type} {children : T → Finset T} {φ : T → ℝ}
    {k : ℕ} {x : T}
    (h : throughout children (fun _ => True) (fun y => 0 ≤ φ y) k x) :
    0 ≤ total children φ k x := by
  induction k generalizing x with
  | zero => exact h
  | succ k ih =>
    rw [total]
    exact sum_nonneg fun y hy => ih (h.2 y hy)

theorem nonneg (hm : 0 ≤ m) (h : A.Nonnegative s) : 0 ≤ A.pay m s :=
  mul_nonneg (div_nonneg (mul_nonneg hm A.scale_nn) (pow_nonneg A.positive.le A.k))
    (total_nonneg h)

theorem cover (hm : 0 ≤ m) (h : A.Covers s m c) : c ≤ A.pay m s := by
  obtain ⟨w,hw,h⟩ := h
  exact hw.trans (penalty_cover A.positive hm h)

end Alarm

/-- A finite set of records. Each record has one root site but the
types of prefixes need not coincide between records. -/
structure Penalties (σ J R : Type) where
  records : Finset R
  v : R → J
  tree : R → Alarm σ

namespace Penalties
variable (P : Penalties σ J R) {S : Finset J} {m f : J → ℝ} {s l r : σ} {p loss : ℝ}

def pay (m : J → ℝ) (s : σ) (i : R) := (P.tree i).pay (m (P.v i)) s

structure Initial (S : Finset J) (loss : ℝ) (s : σ) : Prop where
  roots : ∀ i ∈ P.records, P.v i ∈ S
  lists : ∀ i ∈ P.records, (P.tree i).Initial s
  rate : ∀ j ∈ S, ∑ i ∈ P.records.filter (fun i => P.v i = j), (P.tree i).rate ≤ loss

def Step (s l r : σ) (p : ℝ) : Prop :=
  ∀ i ∈ P.records, (P.tree i).Step s l r p

structure Terminal (S : Finset J) (s : σ) (m f : J → ℝ) : Prop where
  roots : ∀ i ∈ P.records, P.v i ∈ S
  nonneg : ∀ i ∈ P.records, (P.tree i).Nonnegative s
  witness : ∀ j ∈ S, 0 < f j → ∃ i ∈ P.records, P.v i = j ∧
    (P.tree i).Covers s (m j) (f j)

theorem initial (hm : ∀ j ∈ S, 0 ≤ m j) (h : P.Initial S loss s) :
    ∑ i ∈ P.records, P.pay m s i ≤ loss * ∑ j ∈ S, m j := by
  rw [← sum_fiberwise_of_maps_to h.roots, mul_sum]
  refine sum_le_sum fun j hj => ?_
  calc
    _ ≤ ∑ i ∈ P.records.filter (fun i => P.v i = j), m j * (P.tree i).rate := by
      refine sum_le_sum fun i hi => ?_
      obtain ⟨hi,he⟩ := mem_filter.mp hi
      rw [pay, he]
      exact (P.tree i).initial (hm j hj) (h.lists i hi)
    _ ≤ _ := by
      rw [← mul_sum, mul_comm loss]
      exact mul_le_mul_of_nonneg_left (h.rate j hj) (hm j hj)

theorem step (hm : ∀ i ∈ P.records, 0 ≤ m (P.v i)) (h : P.Step s l r p) :
    ∀ i ∈ P.records, average p (P.pay m l i) (P.pay m r i) ≤ P.pay m s i :=
  fun i hi => (P.tree i).step (hm i hi) (h i hi)

theorem terminal (hm : ∀ j ∈ S, 0 ≤ m j) (h : P.Terminal S s m f) :
    ∑ j ∈ S, f j ≤ ∑ i ∈ P.records, P.pay m s i := by
  rw [← sum_fiberwise_of_maps_to h.roots]
  refine sum_le_sum fun j hj => ?_
  have nn : ∀ i ∈ P.records.filter (fun i => P.v i = j), 0 ≤ P.pay m s i := by
    intro i hi
    obtain ⟨hi,he⟩ := mem_filter.mp hi
    rw [pay, he]
    exact (P.tree i).nonneg (hm j hj) (h.nonneg i hi)
  by_cases hf : 0 < f j
  · obtain ⟨i,hi,he,hc⟩ := h.witness j hj hf
    apply le_trans _ (single_le_sum nn (mem_filter.mpr ⟨hi,he⟩))
    rw [pay, he]
    exact (P.tree i).cover (hm j hj) hc
  · exact (le_of_not_gt hf).trans (sum_nonneg nn)

end Penalties
end NTL157.Sweep

#print axioms NTL157.Sweep.Alarm.initial
#print axioms NTL157.Sweep.Alarm.step
#print axioms NTL157.Sweep.Alarm.nonneg
#print axioms NTL157.Sweep.Alarm.cover
#print axioms NTL157.Sweep.Penalties.initial
#print axioms NTL157.Sweep.Penalties.step
#print axioms NTL157.Sweep.Penalties.terminal
