import NTL157.ChargedLeaf
import NTL157.Omitted
import NTL157.LineTree

/-! Complete lists for a line alarm. Use the frozen credit at the
root and omit the same line on every appended site. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset LineTree
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def lineSkip (v : J) (L : Finset J) (x : J) (K : Finset J) := x ≠ v ∧ K = L

def rootValue (l : List (J × Bool)) (v : J) := (a.run l).credit v / a.m v

def lineWeight (L : Finset J) (v : J) (l : List (J × Bool)) (x : J) :=
  if x = v then a.rootValue l v else a.atom L l x

def lineLeaf (L : Finset J) (v : J) (l : List (J × Bool)) (xs : List J) :=
  a.φ (a.run l) (insert v xs.toFinset) (lineSkip v L) (a.lineWeight L v l)

variable {a} {L : Finset J} {v x i : J} {xs : List J} {l : List (J × Bool)}

theorem line_sub (hv : v ∈ L) (hx : LineTree.valid L v xs) :
    insert v xs.toFinset ⊆ L := by
  intro j hj
  rcases mem_insert.mp hj with rfl|hh
  · exact hv
  · exact hx.2.2 j (List.mem_toFinset.mp hh)

theorem Path.root_nn (q : a.Path l) (h : a.Fit) (hv : v ∈ a.sites) :
    0 ≤ a.rootValue l v :=
  div_nonneg ((q.valid h).credit _ hv) (h.bound _ hv).1.le

theorem Path.line_nn (q : a.Path l) (h : a.Fit) (hl : L ∈ a.net.lines)
    (hv : v ∈ a.sites) (hx : x ∈ L) : 0 ≤ a.lineWeight L v l x := by
  unfold lineWeight
  split
  · exact q.root_nn h hv
  · exact q.atom_nonneg h hl hx

theorem Path.line_update (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i)
    (hl : L ∈ a.net.lines) (hv : v ∈ a.sites) (hx : x ∈ L) (X : Bool) :
    a.lineWeight L v ((i,X)::l) x ≤ a.lineWeight L v l x *
      a.mult (a.run l) (lineSkip v L) i X x := by
  by_cases he : x = v
  · subst x
    rw [lineWeight,if_pos rfl,lineWeight,if_pos rfl]
    by_cases hn : v = i
    · subst v
      have hh := q.root_nn h hv
      have hz : a.rootValue ((i,X)::l) i = 0 := by
        simp [rootValue,run,advance,attempt,newCredit]
      rw [hz]
      simpa [mult] using hh
    · exact root_update hn (fun h => h.1 rfl) X
  · simpa [lineWeight,he,mult,lineSkip] using q.atom_step h hd hl hx X

theorem Path.line_average (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i)
    (hl : L ∈ a.net.lines) (hv : v ∈ a.sites) (hvL : v ∈ L) (hx : LineTree.valid L v xs) :
    Score.average ((a.run l).credit i) (a.lineLeaf L v ((i,false)::l) xs)
      (a.lineLeaf L v ((i,true)::l) xs) ≤ a.lineLeaf L v l xs := by
  have hs := line_sub hvL hx
  refine φ_step (g := fun X => a.lineWeight L v ((i,X)::l))
    h (q.valid h) hd.1 (fun _ hj => q.line_nn h hl hv (hs hj))
    (fun X _ hj => (q.step hd X).line_nn h hl hv (hs hj))
    (fun X _ hj _ => q.line_update h hd hl hv (hs hj) X) ?_
  intro hi
  left
  intro X
  simpa [mult] using q.line_update h hd hl hv (hs hi) X

theorem line_product (a : Params J) (l : List (J × Bool)) (hx : LineTree.valid L v xs) :
    (∏ x ∈ insert v xs.toFinset, a.lineWeight L v l x) =
      product (a.rootValue l v) (a.atom L l) xs := by
  have hn : v ∉ xs.toFinset := by simpa using hx.2.1
  rw [prod_insert hn, lineWeight, if_pos rfl, product]
  congr 1
  refine prod_congr ?_ fun x hx' => ?_
  · ext j
    simp only [List.mem_toFinset]
  · have hne : x ≠ v := by
      intro he
      subst x
      apply hx.2.1
      simpa only [List.mem_toFinset] using hx'
    exact if_neg hne

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.line_update
#print axioms NTL157.Sweep.Params.Path.line_average
#print axioms NTL157.Sweep.Params.line_product
