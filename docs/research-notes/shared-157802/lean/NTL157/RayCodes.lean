import NTL157.AtlasCodes

/-! D5. Reconstruct actual codes along one displacement.
A retained displacement is an integer multiple of a high primitive
direction. The multiple need not be positive. For b > 1, coprimality
rules out the two equal-distance cases, so no tie convention is needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {x : Grid n} {W : Dir} {b : ℕ} {i : ℤ}

def rays (x : Grid n) := (a.codes x).image fun c => c.2.2

def rayEarlier (x : Grid n) (W : Dir) (i : ℤ) : Prop :=
  step W x (readPoint x W i) i ∧ readPoint x W i ∈ a.sites ∧
    a.rank (readPoint x W i) < a.rank x

theorem ray_bounds (hw : W ∈ a.rays x) : W ≠ 0 ∧ ht W ≤ n := by
  obtain ⟨c,hc,rfl⟩ := mem_image.mp hw
  obtain ⟨_,_,_,_,_,_,he⟩ := a.mem_codes.mp hc
  exact ⟨he.nonzero,he.upper.trans (Nat.div_le_self _ _)⟩

/-- The two original indices and a Bézout identity recover the signed
multiplier without requiring W itself to be primitive. -/
theorem ray_factor (hw : W ∈ a.rays x) :
    ∃ d ∈ dirs a.H n, ∃ g : ℤ, g ≠ 0 ∧ W = (g*d.1,g*d.2) ∧ ht d ≤ ht W := by
  obtain ⟨c,hc,rfl⟩ := mem_image.mp hw
  obtain ⟨d,hd,hy,hz,_,_,he⟩ := a.mem_codes.mp hc
  obtain ⟨u,v,huv⟩ := he.primitive.reduced
  let g := u*idx x d (last x c) + v*idx x d (first x c)
  have near := spec (a.mem_prev.mp hy).1
  have far := spec (a.mem_prev.mp hz).1
  have coord (w t : ℤ) (hb : (c.1:ℤ)*w = idx x d (last x c)*t)
      (hi : c.2.1*w = idx x d (first x c)*t) : w = g*t := by
    calc
      w = (u*c.1+v*c.2.1)*w := by rw [huv,one_mul]
      _ = g*t := by unfold g; rw [add_mul,mul_assoc,mul_assoc v,hb,hi]; ring
  have eq : c.2.2 = (g*d.1,g*d.2) :=
    Prod.ext (coord _ _ (he.far.1.symm.trans far.1) (he.near.1.symm.trans near.1))
      (coord _ _ (he.far.2.symm.trans far.2) (he.near.2.symm.trans near.2))
  refine ⟨d,hd,g,?_,eq,he.lower⟩
  intro hg
  exact he.nonzero (eq.trans (by rw [hg,zero_mul,zero_mul]; rfl))

private theorem ray_prev {d : Dir} {g : ℤ} (hd : good d) (he : W = (g*d.1,g*d.2))
    (h : a.rayEarlier x W i) :
    readPoint x W i ∈ a.prev x d ∧ idx x d (readPoint x W i) = i*g := by
  have hstep : step d x (readPoint x W i) (i*g) := by
    rw [step,h.1.1,h.1.2,he]
    exact ⟨(mul_assoc _ _ _).symm,(mul_assoc _ _ _).symm⟩
  have hl := mem_line.mpr ⟨_,hstep⟩
  refine ⟨a.mem_prev.mpr ⟨hl,h.2⟩,?_⟩
  obtain ⟨u,v,huv⟩ := hd.1
  have h₁ := (spec hl).1.symm.trans hstep.1
  have h₂ := (spec hl).2.symm.trans hstep.2
  let j := idx x d (readPoint x W i)
  calc
    j = u*(j*d.1) + v*(j*d.2) := by
      rw [show u*(j*d.1) + v*(j*d.2) = j*(u*d.1+v*d.2) by ring,huv,mul_one]
    _ = i*g := by
      unfold j
      rw [h₁,h₂,show u*(i*g*d.1) + v*(i*g*d.2) = i*g*(u*d.1+v*d.2) by ring,huv,mul_one]

theorem ray_codes (hb : 1 < b) :
    (b,i,W) ∈ a.codes x ↔ W ∈ a.rays x ∧ a.rayEarlier x W i ∧
      a.rayEarlier x W (b:ℤ) ∧ i ≠ 0 ∧ i.natAbs ≤ b ∧ Nat.Coprime b i.natAbs := by
  constructor
  · intro hc
    obtain ⟨_,_,hy,hz,_,_,he⟩ := a.mem_codes.mp hc
    have hp : Short.Primitive n b i := he.primitive
    refine ⟨mem_image_of_mem (fun c : Code => c.2.2) hc,
      ⟨he.near,(a.mem_prev.mp hy).2⟩,⟨he.far,(a.mem_prev.mp hz).2⟩,hp.index,?_,?_⟩
    · have := abs_le.mp hp.bound
      omega
    · simpa only [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,Int.natAbs_natCast,
        Nat.Coprime] using hp.reduced
  · rintro ⟨hw,hy,hz,hi,hle,hcop⟩
    obtain ⟨d,hd,g,hg,he,hl⟩ := a.ray_factor hw
    have hgood := (mem_dirs.mp hd).1
    obtain ⟨hy',hyidx⟩ := a.ray_prev hgood he hy
    obtain ⟨hz',hzidx⟩ := a.ray_prev hgood he hz
    have hlt : i.natAbs < b := lt_of_le_of_ne hle (by
      intro h
      rw [Nat.Coprime,h,Nat.gcd_self] at hcop
      omega)
    have hfront : (idx x d (readPoint x W i)).natAbs <
        (idx x d (readPoint x W b)).natAbs := by
      rw [hyidx,hzidx,Int.natAbs_mul,Int.natAbs_mul,Int.natAbs_natCast]
      exact Nat.mul_lt_mul_of_pos_right hlt (Int.natAbs_pos.mpr hg)
    have hne : readPoint x W i ≠ readPoint x W b := fun h =>
      hfront.ne (congrArg (fun y => (idx x d y).natAbs) h)
    have len := length hz.1
    rw [Int.natAbs_natCast] at len
    have hn := (Nat.le_mul_of_pos_right b ((ht_pos hgood).trans_le hl)).trans_lt len
    have hbound : ht W ≤ n / b := by
      rw [Nat.le_div_iff_mul_le (by omega : 0 < b),mul_comm]
      exact len.le
    have hp : Short.Primitive n b i := by
      refine ⟨by omega,by omega,hi,abs_le.mpr (by omega),by omega,?_⟩
      simpa only [Int.isCoprime_iff_gcd_eq_one,Int.gcd_def,Int.natAbs_natCast,
        Nat.Coprime] using hcop
    exact a.mem_codes.mpr ⟨d,hd,hy',hz',hne,Or.inl hfront,
      ⟨hp,hy.1,hz.1,hl,hbound,(a.ray_bounds hw).1⟩⟩

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.ray_bounds
#print axioms NTL157.GridLine.Design.ray_factor
#print axioms NTL157.GridLine.Design.ray_codes
