import NTL157.AtlasOrder
import NTL157.GridDesign

/-! # D4. The finite set of actual high pair codes at a pivot

The set is cut out by the original support, the high-line condition
and the two rank restrictions before any random coordinates are drawn.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {x : Grid n} {d : Dir} {c : Code}

def keys (x : Grid n) (d : Dir) :=
  (oriented x d (a.prev x d)).image (code x d)

def codes (x : Grid n) :=
  (dirs a.H n).biUnion (a.keys x)

theorem encode_oriented (hd : good d) {p : Grid n × Grid n}
    (hp : p ∈ oriented x d (a.prev x d)) :
    Encoded x p.1 p.2 d (code x d p) := by
  obtain ⟨y,z⟩ := p
  obtain ⟨hy,hz,hn,hf⟩ := mem_oriented.mp hp
  obtain ⟨hyx,h₁⟩ := mem_erase.mp (a.subset x d hy)
  obtain ⟨hzx,h₂⟩ := mem_erase.mp (a.subset x d hz)
  obtain ⟨c,h⟩ := encode hd h₁ h₂ hyx hzx hn hf
  rw [h.key]
  exact h

theorem mem_keys (hd : good d) :
    c ∈ a.keys x d ↔ (first x c,last x c) ∈ oriented x d (a.prev x d) ∧
      Encoded x (first x c) (last x c) d c := by
  constructor
  · intro hc
    obtain ⟨⟨y,z⟩,hp,rfl⟩ := mem_image.mp hc
    have h := a.encode_oriented hd hp
    rw [h.read.1,h.read.2]
    exact ⟨hp,h⟩
  · rintro ⟨hp,h⟩
    exact mem_image.mpr ⟨_,hp,h.key⟩

theorem mem_codes :
    c ∈ a.codes x ↔ ∃ d ∈ dirs a.H n,
      first x c ∈ a.prev x d ∧ last x c ∈ a.prev x d ∧ first x c ≠ last x c ∧
      front x d (first x c) (last x c) ∧ Encoded x (first x c) (last x c) d c := by
  rw [codes,mem_biUnion]
  refine exists_congr fun d => and_congr_right fun hd => ?_
  rw [a.mem_keys (mem_dirs.mp hd).1,mem_oriented]
  simp only [and_assoc]

theorem keys_disjoint (x : Grid n) :
    Set.PairwiseDisjoint (↑(dirs a.H n)) (a.keys x) := by
  intro d hd e he hne
  apply disjoint_left.mpr
  intro c hc hc'
  have h₁ := (mem_dirs.mp hd).1
  have h₂ := (mem_dirs.mp he).1
  have hy := (mem_oriented.mp ((a.mem_keys h₁).mp hc).1).1
  have hz := (mem_oriented.mp ((a.mem_keys h₂).mp hc').1).1
  obtain ⟨hyx,hl⟩ := mem_erase.mp (a.subset x d hy)
  exact hne (unique_dir hyx.symm h₁ h₂ hl (a.mem_prev.mp hz).1)

theorem code_inj (hd : good d) :
    Set.InjOn (code x d) ↑(oriented x d (a.prev x d)) := by
  intro u hu v hv he
  have h := a.encode_oriented hd hu
  rw [he] at h
  obtain ⟨h₁,h₂⟩ := h.decoded (a.encode_oriented hd hv)
  exact Prod.ext h₁ h₂

theorem code_risk (hd : good d) (f : Grid n → ℝ) :
    Pairs.risk (a.prev x d) f =
      ∑ c ∈ a.keys x d, f (first x c) * f (last x c) := by
  rw [risk_oriented (d := d) (x := x) (fun _ hy => (a.mem_prev.mp hy).1),
    keys,sum_image (a.code_inj hd)]
  refine sum_congr rfl fun p hp => ?_
  have h := a.encode_oriented hd hp
  rw [h.read.1,h.read.2]

theorem high_risk_codes [NeZero L] (x : Grid n) (f : Grid n → ℝ) :
    a.plan.highRisk x f = ∑ c ∈ a.codes x, f (first x c) * f (last x c) := by
  rw [codes,sum_biUnion (a.keys_disjoint x)]
  change (∑ d ∈ dirs a.H n, Pairs.risk (a.prev x d) f) = _
  exact sum_congr rfl fun d hd => a.code_risk (mem_dirs.mp hd).1 f

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.encode_oriented
#print axioms NTL157.GridLine.Design.mem_keys
#print axioms NTL157.GridLine.Design.mem_codes
#print axioms NTL157.GridLine.Design.keys_disjoint
#print axioms NTL157.GridLine.Design.code_inj
#print axioms NTL157.GridLine.Design.code_risk
#print axioms NTL157.GridLine.Design.high_risk_codes
