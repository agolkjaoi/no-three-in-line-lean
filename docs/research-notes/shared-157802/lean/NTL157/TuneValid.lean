import NTL157.TuneDesign
import NTL157.TuneBatch
import NTL157.TuneShort
import NTL157.TuneShift

/-! D5. The label and scale comparisons on a raw board are uniform
in the pivot and require no separate tests for the occupied roles.
The low direction load estimate remains a geometric hypothesis. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune.Sample
open NoThreeLine GridLine

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {F : Type} {s : Setup n M}
    (e : Sample s P F) (b : Raw n)

theorem ready (hl : ∀ x, ∀ i ∈ dirs 0 (e.design b).H,
    load x b.b i ≤ 2-3*Slack.gamma/4) :
    (e.labels b).Ready (e.phase b) id := by
  refine ⟨⟨s.grid,s.root,s.positive,rfl,rfl,rfl,rfl,rfl,?_,
    fun i => (s.gain i).peak,hl⟩,s.mesh,label_range,?_,
    fun i => (s.gain i).wide,s.scale,s.growth,e.all_forms b⟩
  · intro i
    have hi := s.gain i
    exact ⟨s.odd i,hi.narrow,hi.fits,hi.gap,hi.ratio⟩
  · intro i j
    change Table.group i + 1 = Table.group j + 1 ↔ s.p i = s.p j
    rw [Nat.add_right_cancel_iff,s.primes.same]

theorem radius (x : Grid n) :
    ((e.design b).site x).radius = 2001*s.size (b.role x) := by
  change 2001 * s.p (b.role x) * s.k (b.role x) = _
  exact Nat.mul_assoc _ _ _

theorem triple (x : Grid n) (t : Table.Role × Table.Role) :
    (e.labels b).shortTriple x (cuts n (b.role x)).J t =
      ⟨label (b.role x),label t.1,label t.2,(cuts n (b.role x)).J t,2001*s.both t⟩ := by
  unfold Design.Labels.shortTriple
  congr 1
  change max (2001*s.p t.1*s.k t.1) (2001*s.p t.2*s.k t.2) = 2001*s.both t
  simp only [Setup.both,Setup.size,Nat.mul_assoc,
    ← mul_max_of_nonneg _ _ (Nat.zero_le 2001)]

variable {u : ℕ} {f : Sieve u}

theorem short_tests (h : f.Large n) (x : Grid n) :
    (e.labels b).ShortTests x (cuts n (b.role x)).J := by
  have hs (t) := (s.test h (b.role x) t).short
  refine ⟨fun t => (hs t).1,?_,?_,?_⟩
  · intro t he
    rw [e.triple b x t, e.radius b x]
    exact (hs t).2.1 he
  · intro t he hc
    rw [e.triple b x t, e.radius b x]
    exact (hs t).2.2.1 he hc
  · intro t
    rw [e.triple b x t,e.radius b x]
    exact (hs t).2.2.2

theorem valid (h : f.Large n) (x : Grid n) :
    (motion n f (b.role x)).Valid (e.labels b) x (cuts n (b.role x)) u := by
  have ht (t) := s.test h (b.role x) t
  have hr (t : Table.Role × Table.Role) := h.rounded (b.role x) t.1 t.2
  refine ⟨⟨fun t => (ht t).first,fun t => (hr t).ratio,?_⟩,e.short_tests b h x,
    f.start,f.multiple,fun t => (ht t).pos.2.2.2.2,f.pos,f.small,?_,?_,
    fun t => (hr t).relative h,f.enough,f.padding,?_⟩
  · change (10:ℝ)^46 ≤ ((10^46 : ℕ):ℝ)
    norm_num
  · change (0:ℝ) < 10^31
    norm_num
  · intro t
    rw [e.radius b x]
    exact (ht t).shift
  · change (441:ℝ)*(15/10^31) ≤ tol^2/432
    norm_num [tol]

end NTL157.Tune.Sample

#print axioms NTL157.Tune.Sample.ready
#print axioms NTL157.Tune.Sample.radius
#print axioms NTL157.Tune.Sample.triple
#print axioms NTL157.Tune.Sample.short_tests
#print axioms NTL157.Tune.Sample.valid
