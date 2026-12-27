import NTL157.TuneGain
import NTL157.TunePrime
import NTL157.GridDesign
import NTL157.LabelReady

/-! Data used to construct the experiment. Geometry is deliberately
separated from the primes, ticks and auxiliary quadratic draw. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine
open scoped Classical

structure Raw (n : ℕ) where
  sites : Finset (Grid n)
  rank : Grid n → ℕ
  inj : Set.InjOn rank ↑sites
  b : Grid n → ℝ
  role : Grid n → Table.Role
  nonneg : ∀ x, 0 ≤ b x
  weight : ∀ x, b x ≤ 9/n

structure Setup (n M : ℕ) where
  U : ℝ
  p : Table.Role → ℕ
  k : Table.Role → ℕ
  root : U^128 = (n:ℝ)
  positive : 0 < U
  mesh : n^12 ≤ M
  grid : 8*n^2 ≤ M
  primes : Primes n p
  odd : ∀ r, 2 < p r
  small : ∀ r, p r < M
  ticks : ∀ r, 0 < k r
  long : ∀ r, 8*n ≤ k r
  window : ∀ r, Window n M (p r * k r) r
  gain : ∀ r, Gain n M (p r) (k r) r U
  cap : ∀ r, (M:ℝ)/k r ≤ 2048*U^112
  scale : 2049 ≤ U^12 * Partner.accuracy^2
  growth : ∀ r, 1 ≤ p r * Partner.accuracy^2

variable {n M P : ℕ} {F : Type} (s : Setup n M)

theorem Setup.fact (r : Table.Role) : Fact (s.p r).Prime := ⟨s.primes.prime r⟩

structure Sample (P : ℕ) (F : Type) where
  unit : IsUnit (P : ZMod M)
  divides : ∀ r, s.p r ∣ P
  quad : Grid n → F → ZMod P
  forms : ∀ r, letI := s.fact r
    ∃ (A : Type) (_ : Fintype A) (g : F ≃ A × Four.GoodForm (s.p r)),
      ∀ (f : F) (y : Grid n),
        ZMod.castHom (divides r) (ZMod (s.p r)) (quad y f) =
          Excess.eval (g f).2.val (pos (s.p r) y)

theorem Setup.pos (r : Table.Role) : 0 < s.p r := (s.primes.prime r).pos

end NTL157.Tune

#print axioms NTL157.Tune.Setup.fact
#print axioms NTL157.Tune.Setup.pos
