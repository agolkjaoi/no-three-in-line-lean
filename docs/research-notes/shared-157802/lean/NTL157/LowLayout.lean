import NTL157.LowAlarm
import NTL157.LowShift
import Mathlib.Data.Set.Function

/-!
D3. A single role layout on the original sites. Only geometric alignment,
the cyclic parameters and per-site bounds are required. In particular
no identity of conditional expectations is assumed.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.LowRole
open Finset Four Plane
open scoped Classical

variable {J E : Type} {M n L q N : ℕ} [Fact M.Prime] [NeZero L] {C P : ℝ}
    {site : J → Site L E (ZMod M)} {ℓ : ZMod M →+ ZMod L}

/-- Data independent of the pivot, subset and draw. -/
structure Layout (site : J → Site L E (ZMod M)) (ℓ : ZMod M →+ ZMod L)
    (n q : ℕ) (C P : ℝ) where
  B : ℕ
  p : Fin q → ℕ
  k : Fin q → ℕ
  role : J → Fin q
  base : 0 < B
  pos : ∀ a, 0 < p a
  unit : ∀ a, IsUnit (p a : ZMod M)
  ticks : ∀ a, 0 < k a
  fits : ∀ a, 2*k a ≤ M
  mesh : ∀ a, 8*n ≤ k a
  proj : ∀ a, B*M*p a ∣ L
  lift : ∀ a v, ZMod.castHom (proj a) (ZMod (B*M*p a)) (ℓ v) =
      JointLift.lift B (p a) (unit a) v
  per : ∀ j, (site j).period = B*M*p (role j)
  rad : ∀ j, (site j).radius = B*p (role j)*k (role j)
  weight : ∀ j, (site j).b ≤ C/n
  width : ∀ a, (M:ℝ)/k a ≤ P

/-- Offset zero is excluded from a low-line variance test. -/
structure Chart (site : J → Site L E (ZMod M)) (x : J) (S : Finset J) (N : ℕ) where
  d : Point M
  nonzero : d ≠ 0
  idx : J → ℤ
  injective : Set.InjOn idx ↑S
  signed : ∀ j ∈ S, 0 < (idx j).natAbs ∧ (idx j).natAbs ≤ N
  along : ∀ j ∈ S, (site j).pos - (site x).pos =
    (((idx j):ZMod M)*d.1,((idx j):ZMod M)*d.2)

def change (site : J → Site L E (ZMod M)) (ℓ : ZMod M →+ ZMod L)
    (S : Finset J) (o : Plane.Draw L E (ZMod M)) : ℝ :=
  (∑ j ∈ S, (site j).mass ℓ o) - ∑ j ∈ S, (site j).b

variable (a : Layout site ℓ n q C P) {S : Finset J} {x : J}

include a in
theorem splits (ch : Chart site x S N) (hN : N ≤ n) (u : ZMod L) (e : E) :
    Splits M n q N C P
      (fun V => change site ℓ S (((site x).atPivot ℓ).symm (u,e,V))) := by
  letI : Nonempty J := ⟨x⟩
  let back := Function.invFunOn ch.idx (↑S : Set J)
  have left (j : J) (hj : j ∈ S) : back (ch.idx j) = j :=
    ch.injective.leftInvOn_invFunOn hj
  let F (r : Fin q) := S.filter fun j => a.role j = r
  let bl (r : Fin q) : Block M N := {
    B := a.B, p := a.p r, k := a.k r, hB := a.base, hp := a.pos r,
    unit := a.unit r, d := ch.d, hd := ch.nonzero, I := (F r).image ch.idx,
    hI := by
      intro i hi
      obtain ⟨j,hj,rfl⟩ := mem_image.mp hi
      exact ch.signed j (mem_filter.mp hj).1
    hk := a.ticks r, fits := a.fits r, mesh := (Nat.mul_le_mul_left 8 hN).trans (a.mesh r)
    U := fun i => ZMod.castHom (a.proj r) (ZMod (a.B*M*a.p r))
        (u + ((site (back i)).offset e - (site x).offset e))
    b := fun i => (site (back i)).b
    nn := fun i _ => (site (back i)).nonneg }
  refine ⟨bl, fun _ i _ => a.weight (back i), a.width, ?_⟩
  intro V
  dsimp only [change]
  rw [← sum_sub_distrib,
    ← sum_fiberwise_of_maps_to (t := (univ : Finset (Fin q))) (g := a.role)
      (fun _ _ => mem_univ _)]
  refine sum_congr rfl fun r _ => ?_
  have hinj : Set.InjOn ch.idx ↑(F r) :=
    ch.injective.mono (by exact fun j hj => (mem_filter.mp hj).1)
  unfold Block.error
  dsimp only [bl]
  rw [sum_image hinj]
  refine sum_congr rfl fun j hj => ?_
  obtain ⟨hj,hr⟩ := mem_filter.mp hj
  rw [left j hj]
  have hp := a.per j
  have hk := a.rad j
  rw [hr] at hp hk
  rw [raw (site x) (site j) ℓ (a.unit r) (ch.along j hj) hp hk (a.proj r)
    (a.lift r) u e V]

end NTL157.LowRole

#print axioms NTL157.LowRole.splits
