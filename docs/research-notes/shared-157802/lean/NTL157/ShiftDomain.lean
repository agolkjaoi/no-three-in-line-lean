import NTL157.ShiftAverage
import NTL157.ShiftCount
import NTL157.ShiftWindow

/-! Deterministic large-coefficient comparison for one entire domain.
The target set is independent of the column j. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

variable {H N E A B M Q D a b r : ℕ} [NeZero M] {X Y : ℤ}

def price (M B a b : ℕ) (X Y : ℤ) (p : Index) :=
  Kernel.D (M*B) (p.1.natAbs*a) (p.2.natAbs*b) (p.1*X-p.2*Y)

def inflation (E H : ℕ) := (1+3*(E:ℝ)/H)^2

theorem zone_shift {s : Finset Index} (dom : Domain s H N E)
    (hh : 0 < H) (he : 0 < E) (hB : 0 < B) (ha : 0 < a) (hb : 0 < b) (hd : B ∣ a)
    (fit : Q*A ≤ E) (err : 2*(B*r) ≤ E * max a b)
    (sh : ∀ j : ZMod M, Phase.allows A B Q X Y ((B:ℤ)*r) j) :
    (∑ p ∈ s, price M B a b X Y p) ≤ inflation E H * (zone s N E Q).card := by
  apply majorize (M := M) s (zone s N E Q) _
    (fun z => (z.1.natAbs+2*E)*a) (fun z => (z.2.natAbs+2*E)*b)
    (fun z => z.1*X-z.2*Y) _ hB (sq_nonneg _)
  · intro z _
    exact ⟨by positivity,by positivity,dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hd _) _⟩
  intro j
  obtain ⟨u,v,k,du,dv,hu,hv,hk⟩ := sh j
  have hu' : u.natAbs ≤ E := by rw [abs_le,← Nat.cast_mul] at hu; exact le_trans (by omega) fit
  have hv' : v.natAbs ≤ E := by rw [abs_le,← Nat.cast_mul] at hv; exact le_trans (by omega) fit
  let c := u*X-v*Y+B*j.val-(B:ℤ)*M*k
  have hc : c.natAbs ≤ E * max a b := by
    have h : |c| ≤ ((2*(B*r):ℕ):ℤ) := by push_cast; exact hk
    rw [abs_le] at h
    exact le_trans (by omega) err
  obtain ⟨ht,hi⟩ := translate hu' hv' du dv dom.fits
  refine ⟨move u v,ht,hi,?_⟩
  intro p hp
  obtain ⟨hx,hy⟩ := dom.lower hp
  apply compare_window ha hb hh hx hy hu' hv' hc
  refine ⟨-k,?_⟩
  simp only [move,c,Nat.cast_mul]
  ring

theorem compare_domain {s : Finset Index} (dom : Domain s H N E)
    (hh : 0 < H) (he : 0 < E) (hB : 0 < B) (ha : 0 < a) (hb : 0 < b) (hd : B ∣ a)
    (fit : Q*A ≤ E) (err : 2*(B*r) ≤ E * max a b)
    (hd₀ : 0 < D) (hq : ∀ d : ℕ, 0 < d → d ≤ D → d ∣ Q)
    (sh : ∀ j : ZMod M, Phase.allows A B Q X Y ((B:ℤ)*r) j) :
    (∑ p ∈ s, price M B a b X Y p) ≤
      inflation E H * (s.card + 6*(E:ℝ)*(2*N+1) + 4*(N:ℝ)^2/D) :=
  (zone_shift dom hh he hB ha hb hd fit err sh).trans
    (mul_le_mul_of_nonneg_left (zone_count dom hh hd₀ hq) (sq_nonneg _))

end NTL157.Shift

#print axioms NTL157.Shift.zone_shift
#print axioms NTL157.Shift.compare_domain
