import NTL157.LabelPrice

/-! D5. One short test per ordered pair of roles. The radius is the
larger of the two actual radii and the cutoff is supplied per pair.
Repeated labels may have different radii. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {d : l.Phase F} {role : Fin a.q → Table.Role}
    {x : Grid n} {J : Fin a.q × Fin a.q → ℕ}

def shortTriple (x : Grid n) (J : Fin a.q × Fin a.q → ℕ) (t : Fin a.q × Fin a.q) :
    Short.Triple where
  c := l.c (a.layout.role x)
  x := l.c t.1
  y := l.c t.2
  J := J t
  W := max (2001*a.layout.p t.1*a.layout.k t.1) (2001*a.layout.p t.2*a.layout.k t.2)

def shorts (x : Grid n) (J : Fin a.q × Fin a.q → ℕ) : Short.Batch where
  m := Fintype.card (Fin a.q × Fin a.q)
  triple j := l.shortTriple x J ((Fintype.equivFin (Fin a.q × Fin a.q)).symm j)

/-- The range test requires no membership proof for the code. -/
theorem shorts_cover (h : l.Ready d role) (J : Fin a.q × Fin a.q → ℕ)
    {x : Grid n} (c : Code) (hc : c.1 ≤ J (a.tag x c).2.2) :
    l.Covered x (l.shorts x J) (a.tag x c) := by
  let t := (a.tag x c).2.2
  let e := Fintype.equivFin (Fin a.q × Fin a.q)
  have he : (l.shorts x J).triple (e t) = l.shortTriple x J t := by
    exact congrArg (l.shortTriple x J) (e.symm_apply_apply t)
  refine ⟨e t,?_⟩
  rw [he]
  by_cases hs : l.c t.1 = l.c t.2 ∧ l.c (a.layout.role x) = l.c t.1
  · exact Or.inr ⟨rfl,rfl,rfl,le_max_left _ _,le_max_right _ _,hc,
      ⟨congrArg Nat.cast hs.1,congrArg Nat.cast hs.2⟩,
      (h.periods _ _).mp hs.2,(h.periods _ _).mp hs.1⟩
  · refine Or.inl ⟨rfl,rfl,rfl,le_max_left _ _,le_max_right _ _,hc,?_⟩
    simp only [shortTriple,Nat.cast_inj]
    exact hs

/-- Only the arithmetic tests and the price per pair remain.
The label bounds are already in Ready. -/
structure ShortTests (x : Grid n) (J : Fin a.q × Fin a.q → ℕ) : Prop where
  modulus : ∀ t, 2001*(16*J t) < M
  separated : ∀ t, l.c t.1 ≠ l.c t.2 →
    18*((l.shortTriple x J t).W + (a.site x).radius) < M
  strict : ∀ t, l.c t.1 = l.c t.2 → l.c (a.layout.role x) = l.c t.1 →
    2*J t*((l.shortTriple x J t).W + (a.site x).radius) < 2001*M
  cap : ∀ t, ((l.shortTriple x J t).cap (a.site x).radius:ℝ) / M ≤ tol^2/(432*441)

theorem shorts_checks (h : l.Ready d role) (ht : l.ShortTests x J) :
    (l.shorts x J).Checks M (a.site x).radius := by
  intro j
  let t := (Fintype.equivFin (Fin a.q × Fin a.q)).symm j
  change (l.shortTriple x J t).Check M (a.site x).radius
  refine ⟨?_,?_,?_,ht.modulus t,?_,?_⟩
  · simp only [shortTriple]
    exact_mod_cast h.labels (a.layout.role x)
  · simp only [shortTriple]
    exact_mod_cast h.labels t.1
  · simp only [shortTriple]
    exact_mod_cast h.labels t.2
  · intro he
    exact ht.separated t (fun he' => he (congrArg Nat.cast he'))
  · intro he hf
    exact ht.strict t (Nat.cast_injective he) (Nat.cast_injective hf)

/-- The 21 by 21 ordered role pairs fit the fixed short budget. -/
theorem shorts_allowance (h : l.Ready d role) (ht : l.ShortTests x J) :
    (l.shorts x J).allowance M (a.site x).radius ≤ tol^2/432 := by
  have hm : (l.shorts x J).m = 441 := by
    simp only [shorts,Fintype.card_prod,Fintype.card_fin,h.roles]
  unfold Short.Batch.allowance
  refine le_trans (b := ∑ _j : Fin (l.shorts x J).m, tol^2/(432*441)) (sum_le_sum ?_) ?_
  · intro j _
    exact ht.cap ((Fintype.equivFin (Fin a.q × Fin a.q)).symm j)
  rw [sum_const,nsmul_eq_mul,card_univ,Fintype.card_fin,hm]
  exact le_of_eq (by ring)

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.shorts_cover
#print axioms NTL157.GridLine.Design.Labels.shorts_checks
#print axioms NTL157.GridLine.Design.Labels.shorts_allowance
