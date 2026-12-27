import NTL157.TuneForms
import NTL157.TuneBatch

/-! A single draw for all roles, including the independent uniform shift.
The arbitrary three angular allowances are replaced downstream by the
discounted sum, so zero placeholders suffice here. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine
namespace Sample
variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {F : Type} {s : Setup n M}
    (e : Sample s P F) (b : Raw n)

def design : Design n (2001*M*P) M (ZMod M × F) where
  sites := b.sites
  rank := b.rank
  inj := b.inj
  site := e.site b
  positions _ := rfl
  lift := JointLift.lift 2001 P e.unit
  A _ := 0
  B _ := 0
  T _ := 0
  C := 9
  U := s.U
  W := 2048
  Y := 2049
  Z := 1
  q := 21
  layout := e.layout b
  prime := s.fact
  forms := e.form b
  coordinates := e.form_pos b

def labels : (e.design b).Labels where
  base := rfl
  unit := e.unit
  lift := rfl
  divides := e.divides
  theta := Prod.fst
  c := label
  quad y t := e.quad y t.2
  offset := e.offset b

def phase : (e.labels b).Phase F where
  split := Equiv.refl _
  value _ := rfl
  fixed _ _ _ := rfl

theorem all_forms (r : Table.Role) : (e.labels b).Everywhere (e.phase b) r := by
  letI := s.fact r
  obtain ⟨A,ha,g,hg⟩ := e.forms r
  exact ⟨A,ha,g,fun t => hg t.2⟩

end Sample

end NTL157.Tune

#print axioms NTL157.Tune.Sample.design
#print axioms NTL157.Tune.Sample.labels
#print axioms NTL157.Tune.Sample.all_forms
