import NTL157.TuneInput
import NTL157.LabelCRTForm

/-! Use one independently sampled anisotropic form for each distinct
role prime. Roles with a common prime see the same coordinate of the
draw at every grid point. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open Finset
open scoped Classical

theorem good_form_nonempty {p : ℕ} [Fact p.Prime] (h : 2 < p) :
    Nonempty (Four.GoodForm p) := by
  have ht : (2 : ZMod p) ≠ 0 := by
    have hu : ((2:ℕ) : ZMod p) ≠ 0 :=
      fun e => h.not_ge (Nat.le_of_dvd (by decide) ((ZMod.natCast_eq_zero_iff _ _).mp e))
    simpa using hu
  have hd := Anisotropic.forms_density ht
  have hh : 0 < Fintype.card (Excess.Form (ZMod p)) := Fintype.card_pos
  have hp : 0 < (Anisotropic.forms (ZMod p)).card := by omega
  obtain ⟨f,hf⟩ := card_pos.mp hp
  exact ⟨⟨f,hf⟩⟩

variable {n M : ℕ} [Fact M.Prime] (s : Setup n M)

private theorem pack {ι : Type} [Fintype ι] (p : ι → ℕ)
    [pr : ∀ i, Fact (p i).Prime] (inj : Function.Injective p)
    (key : ∀ i, ∃ r, s.p r = p i)
    (hd : ∀ r, s.p r ∣ ∏ i, p i) :
    ∃ (P : ℕ) (_ : NeZero P) (F : Type) (_ : Fintype F) (_ : Nonempty F),
      Nonempty (Sample s P F) := by
  have odd (i : ι) : 2 < p i := by
    obtain ⟨r,hr⟩ := key i
    exact hr ▸ s.odd r
  have unit : IsUnit ((↑(∏ i, p i) : ZMod M)) := by
    rw [Nat.cast_prod,isUnit_iff_ne_zero]
    refine prod_ne_zero_iff.mpr fun i _ e => ?_
    obtain ⟨r,hr⟩ := key i
    rw [← hr] at e
    exact (s.small r).not_ge (Nat.le_of_dvd (s.pos r)
      ((ZMod.natCast_eq_zero_iff _ _).mp e))
  have hn : Nonempty (LabelCRT.Draw p) :=
    ⟨fun i => Classical.choice (good_form_nonempty (odd i))⟩
  letI hp : NeZero (∏ i, p i) :=
    ⟨JointLift.prime_product_ne p fun i => (pr i).out⟩
  refine ⟨∏ i, p i,hp,LabelCRT.Draw p,inferInstance,hn,
    ⟨⟨unit,hd,fun y f => LabelCRT.board p inj f y,?_⟩⟩⟩
  intro r
  letI := s.fact r
  exact LabelCRT.factor p inj n (hd r)

theorem Setup.sample_exists :
    ∃ (P : ℕ) (_ : NeZero P) (F : Type) (_ : Fintype F) (_ : Nonempty F),
      Nonempty (Sample s P F) := by
  let S := univ.image s.p
  let p : ↥S → ℕ := Subtype.val
  have inj : Function.Injective p := fun _ _ h => Subtype.ext h
  have key (i : ↥S) : ∃ r, s.p r = p i := by
    obtain ⟨r,_,hr⟩ := mem_image.mp i.property
    exact ⟨r,hr⟩
  letI : ∀ i, Fact (p i).Prime := by
    intro i
    obtain ⟨r,hr⟩ := key i
    rw [← hr]
    exact s.fact r
  exact pack s p inj key fun r => JointLift.label_dvd p ⟨s.p r,mem_image_of_mem _ (mem_univ r)⟩

end NTL157.Tune

#print axioms NTL157.Tune.good_form_nonempty
#print axioms NTL157.Tune.Setup.sample_exists
