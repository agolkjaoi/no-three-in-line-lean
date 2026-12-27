import NTL157.TuneLines
import NTL157.TuneRisk
import NTL157.TuneValid

/-! Three geometric estimates on the unfiltered grid. The conditional
theorem uses no separate angular allowances for the two height ranges. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine Finset
open scoped Classical

variable {n u : ℕ} (b : Raw n)

def Raw.prev (x : Grid n) (d : Dir) :=
  (rest x d).filter fun y => y ∈ b.sites ∧ b.rank y < b.rank x

def Raw.risk (x : Grid n) : ℝ :=
  ∑ d ∈ dirs 0 n, lineRisk x d (b.prev x d) b.b b.role

structure Raw.Geometry : Prop where
  mass : (tableMass - tol/2)*n ≤ ∑ x ∈ b.sites, b.b x
  lines : b.Capacity
  angular : ∀ x ∈ b.sites, b.risk x ≤
    (Table.alpha (b.role x) - 7*Slack.gamma/8)*Real.log n

namespace Sample
variable {M P : ℕ} [Fact M.Prime] [NeZero P] {F : Type} {s : Setup n M}
    (e : Sample s P F) {f : Sieve u}

theorem discounted (h : f.Large n) (hb : b.Geometry) :
    (e.labels b).Discounted (e.phase b) id (cuts n) := by
  have hn : 50 ≤ n := by exact_mod_cast (show (50:ℝ) ≤ n by linarith only [h.board,h.big])
  refine ⟨e.ready b (fun x _ hd => b.all_lines hb.lines hn x (mem_dirs.mp hd).1),
    h.big,hb.mass,fun v t => (h.rounded v t.1 t.2).upper,?_⟩
  intro x hx
  rw [risk_eq (e.design b) id (by omega) s.positive s.root x]
  exact hb.angular x hx

theorem per_role (h : f.Large n) :
    Design.Motion.PerRole (e.labels b) (cuts n) (motion n f) u := by
  intro i hi
  obtain ⟨v,hv,rfl⟩ := mem_image.mp hi
  exact ⟨v,hv,rfl,e.valid b h v⟩

end Sample

end NTL157.Tune

#print axioms NTL157.Tune.Sample.discounted
#print axioms NTL157.Tune.Sample.per_role
