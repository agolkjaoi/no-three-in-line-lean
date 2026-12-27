import NTL157.RayClock

/-! Cut the same partition at each pivot. Variable-length lists of
affine tests allow different clock pieces with lexicographic ties. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

structure Patches (a : Design n (2001*M*P) M E) (u : ℕ) where
  sides : Fin u → List Face
  keys : Fin u → List AffineKey
  deadline : Grid n → List ℝ
  role : Fin u → Fin a.q
  mass : Fin u → ℝ

namespace Patches
variable (v : a.Patches u)
def region (i : Fin u) (p : Grid n) := ∀ f ∈ v.sides i, f.holds p

structure Exact : Prop where
  partition : ∀ p, (∃ i, v.region i p) ↔ p ∈ a.sites
  unique : ∀ p i j, v.region i p → v.region j p → i = j
  roles : ∀ i p, v.region i p → a.layout.role p = v.role i
  masses : ∀ i p, v.region i p → (a.site p).b = v.mass i
  clock : ∀ x ∈ a.sites, ∀ i p, v.region i p →
    (prior (v.keys i) p (v.deadline x) ↔ a.rank p < a.rank x)

def cut (x : Grid n) : a.Cells x u where
  set i := univ.filter fun p => v.region i p ∧ prior (v.keys i) p (v.deadline x)
  role := v.role
  mass := v.mass

theorem mem_cut {i : Fin u} {p : Grid n} :
    p ∈ (v.cut x).set i ↔ v.region i p ∧ prior (v.keys i) p (v.deadline x) := by
  simp [cut]

variable {v}

theorem Exact.cut_exact (h : v.Exact) (hx : x ∈ a.sites) : (v.cut x).Exact := by
  refine ⟨?_,?_,fun i p hp => h.roles i p (v.mem_cut.mp hp).1,
    fun i p hp => h.masses i p (v.mem_cut.mp hp).1,?_⟩
  · intro p
    constructor
    · rintro ⟨i,hi⟩
      obtain ⟨h₁,h₂⟩ := v.mem_cut.mp hi
      exact ⟨(h.partition p).mp ⟨i,h₁⟩,(h.clock x hx i p h₁).mp h₂⟩
    · rintro ⟨hp,hr⟩
      obtain ⟨i,hi⟩ := (h.partition p).mpr hp
      exact ⟨i,v.mem_cut.mpr ⟨hi,(h.clock x hx i p hi).mpr hr⟩⟩
  · intro i j he
    exact disjoint_left.mpr fun p hi hj =>
      he (h.unique p i j (v.mem_cut.mp hi).1 (v.mem_cut.mp hj).1)
  · intro W _ s j l k m _ hl hm hy hz
    rcases hl.eq_or_lt with rfl|hl
    · exact hy
    rcases hm.eq_or_lt with rfl|hm
    · exact hz
    obtain ⟨t,ht,hb⟩ := between_steps hl.le hm.le hy.1 hz.1
    obtain ⟨fy,ky⟩ := v.mem_cut.mp hy.2
    obtain ⟨fz,kz⟩ := v.mem_cut.mp hz.2
    unfold Cells.hit
    rw [readPoint_eq ht]
    exact ⟨ht,v.mem_cut.mpr ⟨fun f hf => hb.face hl hm f (fy f hf) (fz f hf),
      hb.lex hl hm ky kz⟩⟩

end Patches

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Patches.mem_cut
#print axioms NTL157.GridLine.Design.Patches.Exact.cut_exact
