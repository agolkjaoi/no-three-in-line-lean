import NTL157.TuneClock
import NTL157.TuneTarget
import NTL157.TuneMissing

/-! A clock description in the coordinates of the drawn board.
Only the phase and value need to be affine within a piece. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine GridLine.Design Finset
open scoped Classical

structure Picture (n : ℕ) where
  sites : Finset (Grid n)
  phase : Grid n → ℝ
  value : Grid n → ℝ
  role : Grid n → Table.Role

structure Pieces (u : ℕ) where
  sides : Fin u → List Face
  phase : Fin u → AffineKey
  value : Fin u → AffineKey
  role : Fin u → Table.Role
  cell : Fin u → Grid 160

variable {n u : ℕ} (a : Density) (p : Picture n) (v : Pieces u)

def Picture.raw : Raw n where
  sites := p.sites
  rank := clockRank p.phase p.value
  inj := (rank_inj p.phase p.value).injOn
  b := a.sample
  role := p.role
  nonneg _ := div_nonneg (a.nonneg _) (Nat.cast_nonneg n)
  weight _ := div_le_div_of_nonneg_right (a.upper _) (Nat.cast_nonneg n)

def Pieces.region (i : Fin u) (x : Grid n) := ∀ f ∈ v.sides i, f.holds x

structure Pieces.Fits : Prop where
  partition : ∀ x, (∃ i, v.region i x) ↔ x ∈ p.sites
  unique : ∀ (x : Grid n) i j, v.region i x → v.region j x → i = j
  roles : ∀ i x, v.region i x → p.role x = v.role i
  cells : ∀ i (x : Grid n), v.region i x → pixel2 x = v.cell i
  stages : ∀ i x, v.region i x → (v.phase i).val x = p.phase x
  times : ∀ i x, v.region i x → (v.value i).val x = p.value x

def Pieces.mosaic : Mosaic n u where
  sides := v.sides
  keys i := clockKeys (v.phase i) (v.value i)
  deadline := clockTime p.phase p.value
  role := v.role
  mass i := a.g (v.cell i)/n

theorem Pieces.to_exact (h : v.Fits p) : (v.mosaic a p).Exact (p.raw a) := by
  refine ⟨h.partition,h.unique,h.roles,?_,?_⟩
  · intro i x hx
    change a.g (pixel2 x)/n = a.g (v.cell i)/n
    rw [h.cells i x hx]
  · intro x _ i y hy
    exact (prior_clock p.phase p.value y x _ _ (h.stages i y hy)
      (h.times i y hy)).trans (rank_lt p.phase p.value y x).symm

def Picture.before (x : Grid n) (d : Dir) :=
  (rest x d).filter fun y => y ∈ p.sites ∧ earlier p.phase p.value y x

def Picture.Angular : Prop :=
  ∀ x ∈ p.sites, (∑ d ∈ dirs 0 n, lineRisk x d (p.before x d) a.sample p.role) ≤
    (Table.alpha (p.role x) - 7*Slack.gamma/8)*Real.log n

theorem Picture.risk (x : Grid n) :
    (p.raw a).risk x = ∑ d ∈ dirs 0 n, lineRisk x d (p.before x d) a.sample p.role := by
  have he (d : Dir) : (p.raw a).prev x d = p.before x d := by
    ext y
    simp only [Raw.prev,raw,before,mem_filter,rank_lt]
  unfold Raw.risk
  exact sum_congr rfl fun d _ => by rw [he]; rfl

end NTL157.Tune

#print axioms NTL157.Tune.Pieces.to_exact
#print axioms NTL157.Tune.Picture.risk
