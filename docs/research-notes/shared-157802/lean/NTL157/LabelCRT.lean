import NTL157.LabelCRTForm
import NTL157.LabelReady

/-! The CRT polynomial evaluated using the auxiliary draw gives exactly
the phase factorization and all-role projection required by D4. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open NoThreeLine LabelCRT
open scoped Classical

variable {ι : Type} [Fintype ι] {p : ι → ℕ} [∀ i, Fact (p i).Prime]
    {n M : ℕ} [Fact M.Prime] {E F : Type}
    {a : Design n (2001*M*(∏ i, p i)) M E} (l : Labels a)
    (inj : Function.Injective p)

/-- Given any coding of the auxiliary draw by the product of good forms,
each prime divisor of the CRT modulus sees a single shared form at all
sites. The same coordinate may be used by several roles. -/
theorem everywhere_of_crt (d : l.Phase F) (g : F ≃ Draw p)
    (hQ : ∀ y t, l.quad y t = board p inj (g (d.split t).2) y) (r : Fin a.q) :
    l.Everywhere d r := by
  letI := a.prime r
  obtain ⟨A,hA,k,hk⟩ := factor p inj n (l.divides r)
  refine ⟨A,hA,g.trans k,fun t y => ?_⟩
  rw [hQ]
  exact hk _ y

/-- With the product draw itself, the phase and form conditions follow
together from two equalities defining the experiment. -/
theorem phase_of_crt (e : E ≃ ZMod M × Draw p)
    (hθ : ∀ t, l.theta t = (e t).1)
    (hQ : ∀ y t, l.quad y t = board p inj (e t).2 y) :
    ∃ d : l.Phase (Draw p), d.split = e ∧ ∀ r, l.Everywhere d r := by
  have hf (y : Grid n) (t : Draw p) (j : ZMod M) :
      l.quad y (e.symm (j,t)) = l.quad y (e.symm (0,t)) := by
    rw [hQ,hQ,Equiv.apply_symm_apply,Equiv.apply_symm_apply]
  let d : l.Phase (Draw p) := ⟨e,hθ,hf⟩
  exact ⟨d,rfl,l.everywhere_of_crt inj d (Equiv.refl _) hQ⟩

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.everywhere_of_crt
#print axioms NTL157.GridLine.Design.Labels.phase_of_crt
