import NTL157.RayCodes
import NTL157.RangeBoard
import NTL157.CanonicalShort
import NTL157.TilesPack
import NTL157.ShiftRect

/-! # From one-dimensional runs to signed rectangles
The run number may be reused on different rays. Empty intervals are
allowed. Only rays carrying an actual code are needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

structure Band (q : ℕ) where
  lo : ℕ
  hi : ℕ
  role : Fin q
  mass : ℝ

def Band.has {q : ℕ} (v : Band q) (k : ℕ) := v.lo ≤ k ∧ k ≤ v.hi

def signed (s : Bool) (k : ℕ) : ℤ := if s then -(k:ℤ) else k

structure Runs (a : Design n (2001*M*P) M E) (x : Grid n) (u : ℕ) where
  band : Dir → Bool → Fin u → Band a.q

namespace Runs

variable (r : a.Runs x u)

structure Exact : Prop where
  read : ∀ W ∈ a.rays x, ∀ s j k, 0 < k → (r.band W s j).has k →
    a.rayEarlier x W (signed s k) ∧
    a.layout.role (readPoint x W (signed s k)) = (r.band W s j).role ∧
    (a.site (readPoint x W (signed s k))).b = (r.band W s j).mass
  find : ∀ W ∈ a.rays x, ∀ s k, 0 < k → a.rayEarlier x W (signed s k) →
    ∃ j, (r.band W s j).has k
  unique : ∀ W ∈ a.rays x, ∀ s k, 0 < k → ∀ i j,
    (r.band W s i).has k → (r.band W s j).has k → i = j

abbrev Slot (u : ℕ) := Bool × Fin u × Fin u

def near (W : Dir) (y : Slot u) := r.band W y.1 y.2.1
def far (W : Dir) (y : Slot u) := r.band W false y.2.2
def roles (W : Dir) (y : Slot u) := ((r.near W y).role,(r.far W y).role)
def price (W : Dir) (y : Slot u) := (r.near W y).mass * (r.far W y).mass

variable (g : Cuts a.q)

def rect (W : Dir) (y : Slot u) : Shift.Rect :=
  let t := r.roles W y
  let L := n / ht W
  let H := L / g.D + 1
  ⟨max H (max (max (g.J t) (g.B t) + 1) (r.far W y).lo), min L (r.far W y).hi,
   max H (r.near W y).lo, min L (r.near W y).hi⟩

abbrev Tiles := {i : (↥(a.rays x)) × Slot u // (r.rect g i.1 i.2).box.Nonempty}

def slice (W : Dir) (y : Slot u) (c : Code) : Prop :=
  c.2.2 = W ∧ (if y.1 then c.2.1 < 0 else 0 < c.2.1) ∧
  (r.near W y).has c.2.1.natAbs ∧ (r.far W y).has c.1 ∧
  g.long (fun _ => r.roles W y) n c ∧ c.1 ≤ n / ht W ∧
  c.2.1.natAbs ≤ c.1 ∧ Nat.Coprime c.1 c.2.1.natAbs

theorem member (hd : 0 < g.D) (W : Dir) (y : Slot u) (p : Shift.Piece)
    (hp : p.neg = y.1) {c : Code} :
    c ∈ (r.rect g W y).box.image (p.signedCode W) ↔ r.slice g W y c := by
  rw [(r.rect g W y).mem_image p W (by
    exact lt_of_lt_of_le (Nat.succ_pos _) (le_max_left _ _)),hp]
  unfold slice
  refine and_congr_right fun hw => and_congr_right fun _ => ?_
  simp only [rect,Cuts.long,Band.has,hw,max_le_iff,le_min_iff]
  rw [show n / ht W < g.D*c.2.1.natAbs ↔ n / ht W / g.D < c.2.1.natAbs by
    rw [Nat.div_lt_iff_lt_mul hd,Nat.mul_comm g.D]]
  omega

end Runs

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Runs.member
