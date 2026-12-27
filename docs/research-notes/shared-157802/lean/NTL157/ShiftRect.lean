import NTL157.TilingIndex

/-! D5. Coefficient tiles from four nonnegative endpoints.
Both intervals are closed. Intersect the rectangle with the triangle
of ordered magnitudes, then keep exactly the primitive pairs. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open GridLine Finset
open scoped Classical

structure Rect where
  lo : ℕ
  hi : ℕ
  start : ℕ
  stop : ℕ

namespace Rect
variable (r : Rect)

def box : Finset Index :=
  ((Icc (r.lo:ℤ) r.hi) ×ˢ (Icc (r.start:ℤ) r.stop)).filter
    fun p => inside r.lo r.hi r.start r.stop p ∧ primitive p

theorem mem_box {p : Index} :
    p ∈ r.box ↔ inside r.lo r.hi r.start r.stop p ∧ primitive p := by
  rw [box,mem_filter]
  refine ⟨And.right,fun h => ⟨?_,h⟩⟩
  obtain ⟨a,b,c,d,_⟩ := h.1
  exact mem_product.mpr ⟨mem_Icc.mpr ⟨a,b⟩,mem_Icc.mpr ⟨c,d⟩⟩

def piece (H E D N a b : ℕ) (neg : Bool) (w : ℝ) : Piece where
  s := r.box
  N := N
  H := H
  E := E
  D := D
  a := a
  b := b
  neg := neg
  weight := w

variable {H E D N a b : ℕ} {neg : Bool} {w η : ℝ} {d : Rule}

theorem domain (hlo : H ≤ r.lo) (hstart : H ≤ r.start)
    (hhi : r.hi+E ≤ N) (hstop : r.stop+E ≤ N) : Domain r.box H N E := by
  refine ⟨⟨r.lo,r.hi,r.start,r.stop,Int.ofNat_le.mpr hlo,Int.ofNat_le.mpr hstart,
    fun _ => r.mem_box⟩,?_⟩
  intro p hp
  have hd := (r.mem_box.mp hp).1
  unfold inside at hd
  omega

theorem fits (hlo : H ≤ r.lo) (hstart : H ≤ r.start)
    (hhi : r.hi+E ≤ N) (hstop : r.stop+E ≤ N)
    (hw : 0 ≤ w) (hsize : H ≤ N) (hH : 0 < H) (hE : 0 < E) (hD : 0 < D)
    (hwidth : 0 < a ∧ 0 < b ∧ d.B ∣ a)
    (hmotion : d.Q*d.A ≤ E) (hstep : 2*(d.B*d.r) ≤ E * max a b)
    (hdiv : ∀ k : ℕ, 0 < k → k ≤ D → k ∣ d.Q)
    (hrel : 64*(E:ℝ) ≤ η*H) (hsieve : 64 ≤ η*D) :
    (r.piece H E D N a b neg w).Fits d η :=
  ⟨hw,r.domain hlo hstart hhi hstop,hsize,hH,hE,hD,hwidth,hmotion,hstep,hdiv,hrel,hsieve⟩

/-- The second coordinate must be nonzero for the sign to be recoverable.
Since the triangle already orders the magnitudes, a positive lower endpoint
for the second coordinate is sufficient. -/
theorem mem_image (p : Piece) (W : Dir) (hs : 0 < r.start) {c : Code} :
    c ∈ r.box.image (p.signedCode W) ↔
      c.2.2 = W ∧ (if p.neg then c.2.1 < 0 else 0 < c.2.1) ∧
      r.lo ≤ c.1 ∧ c.1 ≤ r.hi ∧ r.start ≤ c.2.1.natAbs ∧ c.2.1.natAbs ≤ r.stop ∧
      c.2.1.natAbs ≤ c.1 ∧ Nat.Coprime c.1 c.2.1.natAbs := by
  rw [Finset.mem_image]
  constructor
  · rintro ⟨i,hi,rfl⟩
    obtain ⟨h,hp⟩ := r.mem_box.mp hi
    unfold inside at h
    unfold primitive at hp
    dsimp only [Piece.signedCode]
    by_cases hh : p.neg = true
    · rw [if_pos hh,if_pos hh,Int.natAbs_neg]
      exact ⟨rfl,by omega,by omega,by omega,by omega,by omega,by omega,hp⟩
    · rw [if_neg hh,if_neg hh]
      exact ⟨rfl,by omega,by omega,by omega,by omega,by omega,by omega,hp⟩
  · rintro ⟨hW,hsg,hl,hu,ha,hb,ht,hg⟩
    refine ⟨(c.1,c.2.1.natAbs),r.mem_box.mpr ⟨?_,?_⟩,?_⟩
    · simp only [inside]
      omega
    · simpa only [primitive, Int.natAbs_natCast] using hg
    · refine Prod.ext (Int.natAbs_natCast _) (Prod.ext ?_ hW.symm)
      simp only [Piece.signedCode]
      split
      · rename_i hh
        rw [if_pos hh] at hsg
        omega
      · rename_i hh
        rw [if_neg hh] at hsg
        omega

end Rect
end NTL157.Shift

#print axioms NTL157.Shift.Rect.mem_box
#print axioms NTL157.Shift.Rect.domain
#print axioms NTL157.Shift.Rect.fits
#print axioms NTL157.Shift.Rect.mem_image
