import NTL157.SweepNet
import NTL157.LineBalance

/-! Credit is m_j Z_j until trial and zero afterwards. A skipped
site leaves the queue immediately and keeps its frozen credit. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset
open scoped Classical

structure Params (J : Type) where
  net : Net J
  sites : Finset J
  rank : J → ℕ
  m : J → ℝ
  ε : ℝ
  b : ℝ
  t : ℝ

structure State (J : Type) where
  live : Finset J
  out : Finset J
  credit : J → ℝ
  F : Finset J → ℝ
  S : Finset J → ℝ
  P : Finset J → ℝ
  Q : J → J → ℝ

variable {J : Type} [DecidableEq J]

namespace State
def hits (s : State J) (L : Finset J) := (s.out ∩ L).card
end State

namespace Params
variable (a : Params J)

def start : State J :=
  ⟨a.sites,∅,a.m,fun _ => 1,fun _ => 0,fun _ => 0,fun _ _ => 0⟩

def A (L : Finset J) := ∑ x ∈ L, a.m x

def heavy (L : Finset J) := decide ((1:ℝ)/4 < a.A L)

def c (s : State J) (L : Finset J) := coeff (a.heavy L) (s.hits L)

def bar (L : Finset J) := (1+a.ε/8)*a.A L + 2*a.t

def mass := ∑ x ∈ a.sites, a.m x

def gross (s : State J) := (s.out.card:ℝ) + ∑ x ∈ a.sites, s.credit x

def due (s : State J) (i : J) :=
  i ∈ s.live ∧ ∀ x ∈ s.live, a.rank i ≤ a.rank x

def update (s : State J) (i : J) (X : Bool) (L : Finset J) :=
  Score.factor (s.credit i) (a.c s L) (if X then 1 else 0)

def newCredit (s : State J) (i : J) (X : Bool) (x : J) :=
  if x = i then 0 else if x ∈ s.live then
    s.credit x * a.update s i X (a.net.link i x) else s.credit x

def charge (s : State J) (i x y : J) : Prop :=
  x ≠ y ∧ x ∈ s.live.erase i ∧ y ∈ s.live.erase i ∧ i ∉ a.net.link x y ∧
    0 < a.c s (a.net.link i x) ∧ 0 < a.c s (a.net.link i y)

def attempt (s : State J) (i : J) (X : Bool) : State J where
  live := s.live.erase i
  out := if X then insert i s.out else s.out
  credit := a.newCredit s i X
  F := fun L => if i ∈ L then s.F L * a.update s i X L else s.F L
  S := fun L => if i ∈ L then s.S L + s.credit i / s.F L else s.S L
  P := fun L => if i ∈ L then s.P L + s.credit i else s.P L
  Q := fun x y => if a.charge s i x y then s.Q x y + s.credit i else s.Q x y

def quiet (s : State J) (x : J) : Prop :=
  0 < s.credit x ∧ s.credit x < a.b ∧
  (∀ L ∈ a.net.lines, x ∈ L → s.S L ≤ a.bar L) ∧
  ∀ y, s.Q x y ≤ 2*a.t ∧ s.Q y x ≤ 2*a.t

def advance (s : State J) (i : J) (X : Bool) : State J :=
  let r := a.attempt s i X
  {r with live := r.live.filter (a.quiet r)}

/-- Histories are stored in reverse chronological order. -/
def run : List (J × Bool) → State J
  | [] => a.start
  | (i,X)::l => a.advance (run l) i X

inductive Path : List (J × Bool) → Prop
  | nil : Path []
  | step {l i} : Path l → a.due (a.run l) i → (X : Bool) → Path ((i,X)::l)

variable {s : State J} {i x : J} {X : Bool}

theorem surviving :
    x ∈ (a.advance s i X).live ↔ x ∈ s.live.erase i ∧ a.quiet (a.advance s i X) x := by
  exact mem_filter

theorem decreases (hi : i ∈ s.live) (X : Bool) :
    (a.advance s i X).live.card < s.live.card :=
  lt_of_le_of_lt (card_le_card (filter_subset _ _)) (card_erase_lt_of_mem hi)

omit [DecidableEq J] in
theorem exists_due (h : 0 < s.live.card) : ∃ i, a.due s i :=
  exists_min_image s.live a.rank (card_pos.mp h)

theorem hits_on (hi : i ∉ s.out) {L : Finset J} (hl : i ∈ L) (X : Bool) :
    (a.advance s i X).hits L = s.hits L + if X then 1 else 0 := by
  cases X
  · simp [State.hits, advance, attempt]
  · have he : insert i s.out ∩ L = insert i (s.out ∩ L) := by
      ext x
      by_cases h : x = i <;> simp [h,hl]
    simp [State.hits, advance, attempt, he, hi]

theorem hits_off {L : Finset J} (hl : i ∉ L) (X : Bool) :
    (a.advance s i X).hits L = s.hits L := by
  have he : insert i s.out ∩ L = s.out ∩ L := by
    ext x
    by_cases h : x = i <;> simp [h,hl]
  cases X <;> simp [State.hits, advance, attempt, he]

end Params
end NTL157.Sweep

#print axioms NTL157.Sweep.Params.surviving
#print axioms NTL157.Sweep.Params.decreases
#print axioms NTL157.Sweep.Params.exists_due
#print axioms NTL157.Sweep.Params.hits_on
#print axioms NTL157.Sweep.Params.hits_off
