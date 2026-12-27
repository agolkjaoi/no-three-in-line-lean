import NTL157.Label
import NTL157.TiltBound

/-! Convert a pair of affine residuals directly to the probability
in Part C. Different label periods and signed affine slopes are allowed.
Using one signed lift per test keeps both original half-open windows. -/

set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Finset
open scoped Classical

def val (B M p r : ℕ) (w : ℝ) (a X : ℤ) (j : ZMod M) :=
  Label.localMass B M p r w (((X + (B:ℤ)*p*a*j.val : ℤ) : ZMod (B*M*p)))

def width (B M p r : ℕ) : ℝ := (r:ℝ)/((B*M*p:ℕ):ℝ)

def phase (B M p : ℕ) (X : ℤ) : ℝ := (X:ℝ)/((B*M*p:ℕ):ℝ)

def holds (B M p r : ℕ) (a X j : ℤ) :=
  Label.inWindow r (((X + (B:ℤ)*p*a*j : ℤ) : ZMod (B*M*p)))

private theorem window {L : ℕ} (r : ℕ) (z : ℤ) :
    Label.inWindow r (z : ZMod L) ↔ ∃ m : ℤ, z - L*m ∈ Cyclic.ticks r := by
  simp only [Label.inWindow, ZMod.intCast_eq_intCast_iff_dvd_sub]
  constructor
  · rintro ⟨x,hx,m,hm⟩
    refine ⟨m,?_⟩
    rwa [show z - L*m = x by omega]
  · rintro ⟨m,hm⟩
    exact ⟨_,hm,m,by ring⟩

variable {B M p q r s : ℕ} [NeZero B] [NeZero M] [NeZero p] [NeZero q]

theorem holds_iff (a X j : ℤ) :
    holds B M p r a X j ↔
      ∃ m : ℤ, -width B M p r ≤ (a:ℝ)*j/M + phase B M p X - m ∧
        (a:ℝ)*j/M + phase B M p X - m < width B M p r := by
  have hB : 0 < B := NeZero.pos B
  have hM : 0 < M := NeZero.pos M
  have hp : 0 < p := NeZero.pos p
  have hl : (0:ℝ) < ((B*M*p:ℕ):ℝ) := by positivity
  rw [holds,window]
  refine exists_congr fun m => ?_
  have he : (a:ℝ)*j/M + phase B M p X - m =
      ((X+(B:ℤ)*p*a*j-((B*M*p:ℕ):ℤ)*m:ℤ):ℝ)/((B*M*p:ℕ):ℝ) := by
    unfold phase
    push_cast
    field_simp
    ring
  rw [he,width,← neg_div,div_le_div_iff_of_pos_right hl,div_lt_div_iff_of_pos_right hl,
    Cyclic.ticks,mem_Ico]
  norm_cast

theorem pair_iff (a b X Y j : ℤ) :
    holds B M p r a X j ∧ holds B M q s b Y j ↔
      TiltBound.both M a b (phase B M p X) (phase B M q Y)
        (width B M p r) (width B M q s) j := by
  rw [holds_iff,holds_iff]
  constructor
  · rintro ⟨⟨i,hi⟩,⟨k,hk⟩⟩
    exact ⟨i,k,hi,hk⟩
  · rintro ⟨i,k,hi,hk⟩
    exact ⟨⟨i,hi⟩,⟨k,hk⟩⟩

theorem sum_ico (f : ℤ → ℝ) :
    (∑ j : ZMod M, f j.val) = ∑ j ∈ Ico 0 (M:ℤ), f j := by
  refine sum_bij' (fun j _ => (j.val:ℤ)) (fun k _ => (k : ZMod M)) ?_
    (fun _ _ => mem_univ _) ?_ ?_ (fun _ _ => rfl)
  · intro j _
    exact mem_Ico.mpr ⟨by positivity, Int.ofNat_lt.mpr j.val_lt⟩
  · intro j _
    rw [Int.cast_natCast,ZMod.natCast_zmod_val]
  · intro k hk
    have h := mem_Ico.mp hk
    have hh : k.toNat < M := by omega
    have he : (k : ZMod M) = (k.toNat : ZMod M) := by
      rw [← Int.cast_natCast,Int.toNat_of_nonneg h.1]
    rw [he,ZMod.val_natCast_of_lt hh,Int.toNat_of_nonneg h.1]

/-- Uniform normalized product on the common mesh. This exact identity
does not require the two affine slopes to be coprime. -/
theorem product (hr : 0 < r) (hs : 0 < s) (w w' : ℝ) (a b X Y : ℤ) :
    (∑ j : ZMod M, val B M p r w a X j * val B M q s w' b Y j) / M =
      w*w' * (TiltBound.probability M a b (phase B M p X) (phase B M q Y)
        (width B M p r) (width B M q s) / (4*width B M p r*width B M q s)) := by
  let test := TiltBound.both M a b (phase B M p X) (phase B M q Y)
    (width B M p r) (width B M q s)
  let c := w*w' / (4*width B M p r*width B M q s)
  have hB : 0 < B := NeZero.pos B
  have hM : 0 < M := NeZero.pos M
  have hp : 0 < p := NeZero.pos p
  have hq : 0 < q := NeZero.pos q
  have he (j : ZMod M) :
      val B M p r w a X j * val B M q s w' b Y j =
        if test j.val then c else 0 := by
    unfold test val Label.localMass
    simp only [← pair_iff,holds]
    split
    · rename_i hx
      split
      · rename_i hy
        rw [if_pos ⟨hx,hy⟩]
        unfold c width
        field_simp
        ring
      · rename_i hy
        rw [if_neg (fun h => hy h.2),mul_zero]
    · rename_i hx
      rw [zero_mul,if_neg (fun h => hx h.1)]
  simp_rw [he]
  rw [sum_ico (M := M) (fun j => if test j then c else 0),
    ← sum_filter,sum_const,nsmul_eq_mul]
  unfold c test TiltBound.probability
  ring

end NTL157.Mesh

#print axioms NTL157.Mesh.holds_iff
#print axioms NTL157.Mesh.pair_iff
#print axioms NTL157.Mesh.sum_ico
#print axioms NTL157.Mesh.product
