import NTL157.HeightBudget
import NTL157.Padding
import NTL157.CanonicalShort
import NTL157.RangeBoard
import NTL157.LabelTarget

/-! D5. Local geometric inputs suffice for the comparison on every draw.
The original two risks pay for the tiling and two reserved margins. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable {d : l.Phase F} {g : Cuts a.q} {s : Shift.Batch}


structure Tiled (x : Grid n) (g : Cuts a.q) (s : Shift.Batch) : Prop where
  good : g.Good n
  tests : l.ShortTests x g.J
  checks : s.Checks M (a.site x).radius
  shifts : s.allowance ≤ tol^2/432
  pieces : ∃ (W : Fin s.k → Dir) (K : ℕ), s.Sparse n W K ∧ l.Tiling x s W ∧
    (∀ c ∈ s.tiles W, g.B (a.group x c) < c.1) ∧
    ∀ c ∈ a.codes x, g.long (a.group x) n c → c ∈ s.tiles W

variable {l}

omit [NeZero P] in
theorem Tiled.domains (h : l.Tiled x g s) (hr : l.Ready d role) :
    l.Domains (l.shorts x g.J) s x (a.gapPairs x g) := by
  obtain ⟨W,_,_,ht,_,hc⟩ := h.pieces
  refine ht.domains h.checks _ (a.gap_sub x g)
    (fun _ hk => .inl (a.gap_safe h.good hk)) ?_
  intro c hk
  obtain ⟨hm,hn⟩ := mem_sdiff.mp hk
  rcases g.outside (a.group x) (n := n) (c := c)
      (fun hh => hn (mem_filter.mpr ⟨hm,hh⟩)) with hj|hb
  · exact .inl (.inl (l.shorts_cover hr g.J c hj))
  · exact .inr (hc c hm hb)

theorem Tiled.fits (h : l.Tiled x g s) (hn : 0 < n) (hl : 1 ≤ Real.log n)
    (hr : a.debit x + a.heightRisk x (g.limit n) ≤
      (Table.alpha (role (a.layout.role x)) - 3*Slack.gamma/4)*Real.log n) :
    s.budget + Partner.margin n ≤ a.room role x := by
  obtain ⟨W,K,hp,ht,hc,_⟩ := h.pieces
  have hb : s.budget ≤ a.heightRisk x (g.limit n) + s.padding := by
    rw [ht.budget h.checks,a.heightRisk_eq]
    refine add_le_add (sum_le_sum_of_subset_of_nonneg ?_ (fun _ _ _ =>
      a.pairWeight_nn _ _)) le_rfl
    exact fun c hm => a.limited x (ht.actual hm) (hc c hm)
  have he := s.padding_le hp hn hl
  unfold room
  unfold Partner.margin at *
  linarith only [hb,he,hr]

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.Tiled.domains
#print axioms NTL157.GridLine.Design.Labels.Tiled.fits
