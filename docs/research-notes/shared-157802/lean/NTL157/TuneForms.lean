import NTL157.TuneLayout

/-! D3. In a fixed role the first two offset terms give one common
drift. Reassociate the auxiliary product to expose the projected
anisotropic form while retaining the phase with the other draws. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune.Sample
open NoThreeLine GridLine

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {F : Type} {s : Setup n M}
    (e : Sample s P F) (b : Raw n)

theorem form_exists (r : Table.Role) :
    letI : Fact ((e.layout b).p r).Prime := s.fact r
    ∃ w : (e.layout b).FormData r, ∀ x, w.pos x = pos (s.p r) x := by
  letI := s.fact r
  letI : Fact ((e.layout b).p r).Prime := s.fact r
  obtain ⟨A,hA,g,hg⟩ := e.forms r
  let factor : (ZMod M × F) ≃ ((ZMod M × A) × Four.GoodForm (s.p r)) :=
    (Equiv.prodCongr (Equiv.refl (ZMod M)) g).trans (Equiv.prodAssoc _ _ _).symm
  let drift (t : ZMod M × F) := (e.layout b).reduce r
    (JointLift.lift 2001 P e.unit (-(((Table.group r+1:ℕ) : ZMod M)*t.1)) -
    ((M*(Table.group r+1)^2:ℕ) : ZMod (2001*M*P)))
  refine ⟨⟨ZMod M × A,inferInstance,factor,pos (s.p r),drift,?_⟩,fun _ => rfl⟩
  intro x hx t
  change b.role x = r at hx
  rw [e.offset,hx,map_sub]
  apply congrArg (fun q => drift t - q)
  change ZMod.castHom (Nat.mul_dvd_mul_left (2001*M) (e.divides r))
      (ZMod (2001*M*s.p r)) (Label.whole (2001*M) (e.quad x t.2)) =
    Label.whole (2001*M) (Excess.eval (g t.2).2.val (pos (s.p r) x))
  rw [← hg]
  exact Label.project_integer (2001*M) (e.divides r) (e.quad x t.2)

def form (r : Table.Role) :
    letI : Fact ((e.layout b).p r).Prime := s.fact r
    (e.layout b).FormData r :=
  (e.form_exists b r).choose

theorem form_pos (r : Table.Role) (x : Grid n) :
    letI : Fact ((e.layout b).p r).Prime := s.fact r
    (e.form b r).pos x = pos (s.p r) x :=
  (e.form_exists b r).choose_spec x

end NTL157.Tune.Sample

#print axioms NTL157.Tune.Sample.form_exists
#print axioms NTL157.Tune.Sample.form_pos
