import NTL157.AtlasMean

/-! # D4. The actual role groups

Any subset of codes can be grouped by denominator, signed numerator
and ordered role pair. Within each group one vector indexes each term.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {x : Grid n} {d : Dir} {c : Code}

abbrev Tag (q : ℕ) := ℕ × ℤ × Fin q × Fin q

def tag (x : Grid n) (c : Code) : Tag a.q :=
  (c.1,c.2.1,a.layout.role (first x c),a.layout.role (last x c))

def tags (x : Grid n) (S : Finset Code) := S.image (a.tag x)

def box (x : Grid n) (S : Finset Code) (t : Tag a.q) :=
  (S.filter fun c => a.tag x c = t).image fun c => c.2.2

variable {S : Finset Code} {t : Tag a.q} {W : Dir}

theorem mem_box :
    W ∈ a.box x S t ↔ (t.1,t.2.1,W) ∈ S ∧ a.tag x (t.1,t.2.1,W) = t := by
  rw [box,mem_image]
  constructor
  · rintro ⟨c,hc,rfl⟩
    obtain ⟨hmem,hkey⟩ := mem_filter.mp hc
    rw [← hkey]
    exact ⟨hmem,rfl⟩
  · rintro ⟨hc,ht⟩
    exact ⟨(t.1,t.2.1,W),mem_filter.mpr ⟨hc,ht⟩,rfl⟩

theorem sum_boxes (x : Grid n) (S : Finset Code) (f : Code → ℝ) :
    ∑ c ∈ S, f c = ∑ t ∈ a.tags x S, ∑ W ∈ a.box x S t, f (t.1,t.2.1,W) := by
  rw [← sum_fiberwise_of_maps_to (t := a.tags x S) (g := a.tag x)
    (fun c hc => mem_image_of_mem _ hc)]
  refine sum_congr rfl fun t _ => ?_
  have he (c : Code) (hc : c ∈ S.filter fun c => a.tag x c = t) :
      (t.1,t.2.1,c.2.2) = c := by rw [← (mem_filter.mp hc).2]; rfl
  have hi : Set.InjOn (fun c : Code => c.2.2) ↑(S.filter fun c => a.tag x c = t) := by
    intro v hv w hw eq
    exact (he v hv).symm.trans ((congrArg (fun D => (t.1,t.2.1,D)) eq).trans (he w hw))
  rw [box,sum_image hi]
  exact sum_congr rfl fun c hc => congrArg f (he c hc).symm


theorem tag_primitive (hS : S ⊆ a.codes x) (ht : t ∈ a.tags x S) :
    Short.Primitive n t.1 t.2.1 := by
  obtain ⟨c,hc,rfl⟩ := mem_image.mp ht
  obtain ⟨_,_,_,_,_,_,he⟩ := a.mem_codes.mp (hS hc)
  exact he.primitive

theorem box_bounds (hS : S ⊆ a.codes x) (hw : W ∈ a.box x S t) :
    a.H < ht W ∧ ht W ≤ n/t.1 ∧ W ≠ 0 := by
  obtain ⟨_,hd,_,_,_,_,he⟩ := a.mem_codes.mp (hS (a.mem_box.mp hw).1)
  exact ⟨lt_of_lt_of_le (mem_dirs.mp hd).2.1 he.lower,he.upper,he.nonzero⟩

theorem tag_count (hS : S ⊆ a.codes x) (hq : a.q = 21) (b : ℕ) :
    ((a.tags x S).filter fun t => t.1 = b).card ≤ 882*b := by
  let T := (Cyclic.ticks b) ×ˢ (univ : Finset (Fin a.q × Fin a.q))
  have hh : T.card = 882*b := by
    unfold T
    rw [card_product,Cyclic.card_ticks,card_univ,Fintype.card_prod,Fintype.card_fin,hq]
    ring
  rw [← hh]
  apply card_le_card_of_injOn Prod.snd
  · intro i hi
    obtain ⟨hi',he⟩ := mem_filter.mp hi
    have h := a.tag_primitive hS hi'
    have h₁ := abs_le.mp h.bound
    have h₂ := h.distinct
    exact mem_product.mpr ⟨mem_Ico.mpr (by omega),mem_univ _⟩
  · intro i hi j hj he
    exact Prod.ext ((mem_filter.mp hi).2.trans (mem_filter.mp hj).2.symm) he

theorem originalMean_boxes [NeZero L] (x : Grid n) (u : ZMod L) (e : E) :
    a.plan.originalMean x u e =
      ∑ t ∈ a.tags x (a.codes x), ∑ W ∈ a.box x (a.codes x) t,
        a.codeMean x u e (t.1,t.2.1,W) :=
  (a.originalMean_codes x u e).trans (a.sum_boxes x (a.codes x) (a.codeMean x u e))

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.mem_box
#print axioms NTL157.GridLine.Design.sum_boxes
#print axioms NTL157.GridLine.Design.tag_primitive
#print axioms NTL157.GridLine.Design.box_bounds
#print axioms NTL157.GridLine.Design.tag_count
#print axioms NTL157.GridLine.Design.originalMean_boxes
