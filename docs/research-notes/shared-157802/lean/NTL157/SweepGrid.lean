import NTL157.SweepBoard
import NTL157.GridStart

/-!
From the selected grid field to a concrete sweep and its penalties.
The site order, line system, initial credit and transitions are fixed.
Only positive sites enter the queue. All line sums are unchanged since
the discarded sites have zero mass.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Sweep
open scoped Classical

namespace Design
variable {n L M : ℕ} [Fact M.Prime] {E : Type} {ε b t μ loss : ℝ}
    (a : Design n L M E) {f : Grid n → ℝ}

/-- The grid lines include the axes and the split used by the filter.
The sweep tolerance ε and the allowable loss are independent. -/
def sweepParams (f : Grid n → ℝ) (ε b t : ℝ) : Params (Grid n) where
  net := gridNet n a.H
  sites := a.sites.filter fun x => 0 < f x
  rank := a.rank
  m := f
  ε := ε
  b := b
  t := t

theorem sweep_mem (hf : a.Exact f) (x : Grid n) :
    x ∈ (a.sweepParams f ε b t).sites ↔ 0 < f x :=
  ⟨fun h => (mem_filter.mp h).2, fun h => mem_filter.mpr ⟨hf.support x h,h⟩⟩

theorem sweep_inj (f : Grid n → ℝ) (ε b t : ℝ) :
    Set.InjOn (a.sweepParams f ε b t).rank ↑(a.sweepParams f ε b t).sites :=
  a.inj.mono (fun _ h => (mem_filter.mp h).1)

theorem sweep_mass (hf : a.Exact f) (ε b t : ℝ) :
    (a.sweepParams f ε b t).mass = ∑ j ∈ a.sites, f j := by
  refine sum_subset (filter_subset _ _) ?_
  intro j hj hh
  exact le_antisymm (le_of_not_gt (fun h => hh (mem_filter.mpr ⟨hj,h⟩))) (hf.small j).1

/-- Numerical hypotheses on the design, independent of the selected draw. -/
structure SweepScales (ε b t : ℝ) : Prop where
  eps : 0 < ε
  eps1 : ε ≤ 1
  pos : 0 < t
  small : t ≤ ε/16
  scale : 2*b ≤ t
  cap : a.cap ≤ 2-ε
  low : ∀ x, ∀ d ∈ dirs 0 a.H, load x (fun j => (a.site j).b) d ≤ 2-ε-1/a.U

theorem sweep_fit (hf : a.Exact f) (sc : a.SweepScales ε b t)
    (peak : ∀ j, 0 < f j → f j < b) : (a.sweepParams f ε b t).Fit := by
  refine ⟨sc.eps,sc.eps1,sc.pos,sc.small,sc.scale,?_,?_⟩
  · intro j hj
    have hp := (a.sweep_mem hf j).mp hj
    exact ⟨hp,peak j hp⟩
  · intro S hS
    change S ∈ linesOn n a.H at hS
    obtain ⟨x,_,him⟩ := mem_biUnion.mp hS
    obtain ⟨d,hd,rfl⟩ := mem_image.mp him
    exact ⟨sum_nonneg fun j _ => (hf.small j).1,
      a.capacity hf.toField x (sc.low x) le_rfl sc.cap d hd⟩

/-- For an incident line counted as a set, distinct directions may
give the same singleton. Taking the image counts that line only once. -/
theorem sweep_image (f : Grid n → ℝ) (ε b t s : ℝ) (x : Grid n) :
    ((a.sweepParams f ε b t).net.lines.filter fun S =>
      x ∈ S ∧ s < (a.sweepParams f ε b t).A S) =
      (a.largeDirs x f s).image (line x) := by
  ext S
  constructor
  · intro h
    obtain ⟨hl,hx,hp⟩ := mem_filter.mp h
    obtain ⟨d,hd,rfl⟩ := through_point (show S ∈ linesOn n a.H from hl) hx
    exact mem_image.mpr ⟨d,mem_filter.mpr ⟨hd,hp⟩,rfl⟩
  · intro h
    obtain ⟨d,hd,rfl⟩ := mem_image.mp h
    obtain ⟨hd,hp⟩ := mem_filter.mp hd
    exact mem_filter.mpr ⟨Sweep.member x hd,self x d,hp⟩

theorem sweep_incidence [NeZero L] (mg : a.Margins loss) (hf : a.Exact f)
    (ε b t : ℝ) (x : Grid n) {s : ℝ} (low : 2/a.U ≤ s) (high : a.cap ≤ s) :
    let p := a.sweepParams f ε b t
    let family := p.net.lines.filter fun S => x ∈ S ∧ s < p.A S
    (family.card:ℝ)*s^2 ≤ 8*(6*a.C)^2 ∧ (∑ S ∈ family, (p.A S)^4) ≤ 16*(6*a.C)^4 := by
  dsimp only
  rw [a.sweep_image]
  obtain ⟨hc,hw⟩ := a.incidence mg hf.toField x low high
  constructor
  · exact (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr card_image_le) (sq_nonneg s)).trans hc
  · apply le_trans _ hw
    exact sum_image_le_of_nonneg (f := fun S => ((a.sweepParams f ε b t).A S)^4)
      (fun _ _ => by positivity)

/-- The remaining sweep premise is about explicit penalty trees on
histories of the fixed dynamics. The uniform cap suffices to start
the sweep. The trees may still use the sharper role-dependent bound. -/
structure SweepCertificates (μ loss ε b t : ℝ) : Prop where
  scales : a.SweepScales ε b t
  peak : 1/(2*a.U) < b
  penalties : ∀ f : Grid n → ℝ, a.Exact f → (μ-3*loss)*n < ∑ j ∈ a.sites, f j →
    ∃ (R : Type) (P : Penalties (Params.History (Grid n)) (Grid n) R),
      (a.sweepParams f ε b t).Certificate loss P

theorem sweeps_of_certificates (w : a.SweepCertificates μ loss ε b t) :
    a.ExactSweeps μ loss := by
  intro f hf hm
  obtain ⟨R,P,cert⟩ := w.penalties f hf hm
  have fit := a.sweep_fit hf w.scales (fun j _ => (hf.small j).2.trans_lt w.peak)
  rw [← a.sweep_mass hf ε b t]
  exact ⟨(a.sweepParams f ε b t).board fit (H := a.H) rfl cert⟩

theorem sweep_finish [NeZero L] [Fintype E] [Nonempty E] (mg : a.Margins tol)
    (e : a.Estimates tableMass tol) (w : a.SweepCertificates tableMass tol ε b t) :
    ∃ s : Finset (Grid n), NoThree s ∧ 157802*n ≤ 100000*s.card :=
  a.exact_finish mg e (a.sweeps_of_certificates w)

end Design

def SweepInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E) (ε b t : ℝ),
    a.Margins tol ∧ a.Estimates tableMass tol ∧ a.SweepCertificates tableMass tol ε b t

theorem target_of_sweep_inputs (h : SweepInputs) : Target157802 := by
  obtain ⟨N,h⟩ := h
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨L,M,hL,hM,E,fE,ne,a,ε,b,t,mg,e,w⟩ := h n hn
  exact a.sweep_finish mg e w

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.sweep_mem
#print axioms NTL157.GridLine.Design.sweep_inj
#print axioms NTL157.GridLine.Design.sweep_mass
#print axioms NTL157.GridLine.Design.sweep_fit
#print axioms NTL157.GridLine.Design.sweep_image
#print axioms NTL157.GridLine.Design.sweep_incidence
#print axioms NTL157.GridLine.Design.sweeps_of_certificates
#print axioms NTL157.GridLine.Design.sweep_finish
#print axioms NTL157.GridLine.target_of_sweep_inputs
