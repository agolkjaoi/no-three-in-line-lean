import NTL157.Phase
import Mathlib.Data.Int.Interval

/-! Keep both translations divisible by Q. Newly introduced common
divisors on the interior must then exceed a chosen cutoff. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

abbrev Index := ℤ × ℤ
def primitive (p : Index) := Nat.Coprime p.1.natAbs p.2.natAbs

def close (E Q : ℕ) (p z : Index) :=
  (p.1-z.1).natAbs ≤ E ∧ (p.2-z.2).natAbs ≤ E ∧
    (Q:ℤ) ∣ p.1-z.1 ∧ (Q:ℤ) ∣ p.2-z.2

def zone (s : Finset Index) (N E Q : ℕ) :=
  ((Icc (-(N:ℤ)) N) ×ˢ (Icc (-(N:ℤ)) N)).filter fun p => ∃ z ∈ s, close E Q p z

variable {s : Finset Index} {N E Q D : ℕ}

theorem zone_spec {p : Index} :
    p ∈ zone s N E Q ↔ p.1.natAbs ≤ N ∧ p.2.natAbs ≤ N ∧ ∃ z ∈ s, close E Q p z := by
  simp only [zone,mem_filter,mem_product,mem_Icc]
  constructor
  · rintro ⟨h,t⟩
    exact ⟨by omega,by omega,t⟩
  · rintro ⟨h,g,t⟩
    exact ⟨by omega,t⟩

def move (u v : ℤ) (p : Index) : Index := (p.1+u,p.2+v)

theorem translate {u v : ℤ} (hu : u.natAbs ≤ E) (hv : v.natAbs ≤ E)
    (h₁ : (Q:ℤ) ∣ u) (h₂ : (Q:ℤ) ∣ v)
    (hs : ∀ z ∈ s, z.1.natAbs+E ≤ N ∧ z.2.natAbs+E ≤ N) :
    Set.MapsTo (move u v) s (zone s N E Q) ∧ Set.InjOn (move u v) ↑s := by
  constructor
  · intro z hz
    obtain ⟨h,g⟩ := hs z hz
    apply zone_spec.mpr
    simp only [move]
    refine ⟨by omega,by omega,z,hz,?_⟩
    simpa only [close,add_sub_cancel_left] using And.intro hu (And.intro hv (And.intro h₁ h₂))
  · intro p _ z _ he
    exact Prod.ext (add_right_cancel (Prod.mk.inj he).1)
      (add_right_cancel (Prod.mk.inj he).2)

theorem large_divisor {p z : Index} (hc : close E Q p z) (hz : primitive z)
    (hp : ¬primitive p) (hx : 0 < p.1.natAbs)
    (hq : ∀ d : ℕ, 0 < d → d ≤ D → d ∣ Q) :
    ∃ d : ℕ, D < d ∧ (d:ℤ) ∣ p.1 ∧ (d:ℤ) ∣ p.2 := by
  let d := Nat.gcd p.1.natAbs p.2.natAbs
  have h₁ : (d:ℤ) ∣ p.1 := Int.natCast_dvd.mpr (Nat.gcd_dvd_left _ _)
  have h₂ : (d:ℤ) ∣ p.2 := Int.natCast_dvd.mpr (Nat.gcd_dvd_right _ _)
  refine ⟨d,?_,h₁,h₂⟩
  by_contra! h
  have hq' : (d:ℤ) ∣ Q := by exact_mod_cast hq d (Nat.gcd_pos_of_pos_left _ hx) h
  have hz₁ : (d:ℤ) ∣ z.1 := by simpa using dvd_sub h₁ (hq'.trans hc.2.2.1)
  have hz₂ : (d:ℤ) ∣ z.2 := by simpa using dvd_sub h₂ (hq'.trans hc.2.2.2)
  have hd : d ∣ Nat.gcd z.1.natAbs z.2.natAbs :=
    Nat.dvd_gcd (Int.natCast_dvd.mp hz₁) (Int.natCast_dvd.mp hz₂)
  rw [show Nat.gcd z.1.natAbs z.2.natAbs = 1 from hz] at hd
  exact hp (Nat.eq_one_of_dvd_one hd)

end NTL157.Shift

#print axioms NTL157.Shift.zone_spec
#print axioms NTL157.Shift.translate
#print axioms NTL157.Shift.large_divisor
