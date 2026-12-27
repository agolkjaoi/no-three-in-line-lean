import NTL157.GridLegal

/-! Lines as sets, with unique joins for distinct sites. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset NoThreeLine GridLine
open scoped Classical

structure Net (J : Type) where
  lines : Finset (Finset J)
  link : J → J → Finset J
  joins : ∀ x y, x ≠ y → link x y ∈ lines ∧ x ∈ link x y ∧ y ∈ link x y
  unique : ∀ {L}, L ∈ lines → ∀ {x y}, x ∈ L → y ∈ L → x ≠ y → link x y = L

variable {n : ℕ} {x y : Grid n}

def directions (n H : ℕ) := dirs 0 H ∪ dirs H n
def linesOn (n H : ℕ) : Finset (Finset (Grid n)) :=
  univ.biUnion fun x => (directions n H).image (line x)

theorem member {H : ℕ} {d : Dir} (x : Grid n) (hd : d ∈ directions n H) :
    line x d ∈ linesOn n H :=
  mem_biUnion.mpr ⟨x,mem_univ _,mem_image.mpr ⟨d,hd,rfl⟩⟩

theorem through_point {H : ℕ} {L : Finset (Grid n)} (hl : L ∈ linesOn n H) (hx : x ∈ L) :
    ∃ d ∈ directions n H, L = line x d := by
  obtain ⟨y,_,hy⟩ := mem_biUnion.mp hl
  obtain ⟨d,hd,rfl⟩ := mem_image.mp hy
  exact ⟨d,hd,(line_eq hx).symm⟩

def connect (H : ℕ) (x y : Grid n) : Finset (Grid n) :=
  if h : x ≠ y then line x (all_pairs H h).choose else ∅

theorem connect_eq {H : ℕ} {L : Finset (Grid n)} (hl : L ∈ linesOn n H)
    (hx : x ∈ L) (hy : y ∈ L) (hne : x ≠ y) : connect H x y = L := by
  obtain ⟨d,hd,rfl⟩ := through_point hl hx
  rw [connect,dif_pos hne]
  exact congrArg (line x) ((pair_unique H hne).unique
    (all_pairs H hne).choose_spec ⟨hd,hy⟩)

def gridNet (n H : ℕ) : Net (Grid n) where
  lines := linesOn n H
  link := connect H
  joins := by
    intro x y h
    rw [connect,dif_pos h]
    have hs := (all_pairs H h).choose_spec
    exact ⟨member x hs.1, self _ _, hs.2⟩
  unique := by intro L hl x y hx hy h; exact connect_eq hl hx hy h

theorem net_legal (H : ℕ) (s : Finset (Grid n))
    (legal : ∀ L ∈ (gridNet n H).lines, (s ∩ L).card ≤ 2) : NoThree s :=
  (noThree_iff_lines H s).mpr fun x _ _ hd => legal _ (member x hd)

end NTL157.Sweep

#print axioms NTL157.Sweep.connect_eq
#print axioms NTL157.Sweep.gridNet
#print axioms NTL157.Sweep.net_legal
