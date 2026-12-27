import Mathlib.Tactic.FinCases
import NTL157.AnglePlan

/-! The four bands of the interpolated threshold field, in unscaled
integer ticks. Nonconstant threshold loci may be erased as proper lines.
A constant piece at a threshold belongs to the higher band instead. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune Angle GridLine.Design

def bh (fs : List Face) (z : ℝ × ℝ) :=
  ∀ f ∈ fs, evalKey f.key z < f.bound ∨
    (evalKey f.key z = f.bound ∧ f.strict = false)

def cut (j : Fin 3) : ℝ :=
  if j.val = 0 then 978000000000 else if j.val = 1 then 1052000000000 else 1120000000000

private def flat (f : AffineKey) := f.X = 0 ∧ f.Y = 0

open scoped Classical

def cutWall (f : AffineKey) (j : Fin 3) : Wall :=
  if h : flat f then ⟨1,0,0,Or.inl one_ne_zero⟩
  else ⟨f.X,f.Y,cut j - f.Z,by unfold flat at h; tauto⟩

private def upperFace (f : AffineKey) (j : Fin 3) : Face := ⟨f,cut j,true⟩

private def lowerFace (f : AffineKey) (j : Fin 3) : Face :=
  ⟨⟨-f.X,-f.Y,-f.Z⟩,-cut j,if flat f then false else true⟩

def bandFaces (f : AffineKey) (i : Fin 4) : List Face :=
  if i.val = 0 then [upperFace f 0]
  else if i.val = 1 then [lowerFace f 0,upperFace f 1]
  else if i.val = 2 then [lowerFace f 1,upperFace f 2]
  else [lowerFace f 2]

private def lower (f : AffineKey) (j : Fin 3) (z : ℝ × ℝ) :=
  cut j < evalKey f z ∨ (evalKey f z = cut j ∧ flat f)

private theorem lower_le {f : AffineKey} {j : Fin 3} {z : ℝ × ℝ}
    (h : lower f j z) : cut j ≤ evalKey f z :=
  h.elim le_of_lt (fun e => e.1.ge)

private theorem bh_upper (f : AffineKey) (j : Fin 3) (z : ℝ × ℝ) :
    bh [upperFace f j] z ↔ evalKey f z < cut j := by
  simp [bh,upperFace]

private theorem bh_lower (f : AffineKey) (j : Fin 3) (fs : List Face) (z : ℝ × ℝ) :
    bh (lowerFace f j :: fs) z ↔ lower f j z ∧ bh fs z := by
  have he : evalKey ⟨-f.X,-f.Y,-f.Z⟩ z = -evalKey f z := by
    simp only [evalKey]
    ring
  by_cases h : flat f <;> simp [bh,lowerFace,he,lower,h]

private theorem band0 (f : AffineKey) (z : ℝ × ℝ) :
    bh (bandFaces f 0) z ↔ evalKey f z < cut 0 :=
  bh_upper f 0 z

private theorem band1 (f : AffineKey) (z : ℝ × ℝ) :
    bh (bandFaces f 1) z ↔ lower f 0 z ∧ evalKey f z < cut 1 :=
  (bh_lower f 0 [upperFace f 1] z).trans (and_congr_right fun _ => bh_upper f 1 z)

private theorem band2 (f : AffineKey) (z : ℝ × ℝ) :
    bh (bandFaces f 2) z ↔ lower f 1 z ∧ evalKey f z < cut 2 :=
  (bh_lower f 1 [upperFace f 2] z).trans (and_congr_right fun _ => bh_upper f 2 z)

private theorem band3 (f : AffineKey) (z : ℝ × ℝ) :
    bh (bandFaces f 3) z ↔ lower f 2 z := by
  change bh [lowerFace f 2] z ↔ _
  rw [bh_lower]
  simp [bh]

private def bandIndex (t : ℝ) : Fin 4 :=
  if t < cut 0 then 0 else if t < cut 1 then 1 else if t < cut 2 then 2 else 3

private theorem band_id (f : AffineKey) (i : Fin 4) (z : ℝ × ℝ)
    (h : bh (bandFaces f i) z) : bandIndex (evalKey f z) = i := by
  have h₀ : cut 0 ≤ cut 1 := by norm_num [cut]
  have h₁ : cut 1 ≤ cut 2 := by norm_num [cut]
  unfold bandIndex
  fin_cases i
  · exact if_pos ((band0 f z).mp h)
  · obtain ⟨ha,hb⟩ := (band1 f z).mp h
    rw [if_neg (lower_le ha).not_gt,if_pos hb]
    rfl
  · obtain ⟨ha,hb⟩ := (band2 f z).mp h
    have hs := lower_le ha
    rw [if_neg (h₀.trans hs).not_gt,if_neg hs.not_gt,if_pos hb]
    rfl
  · have hs := lower_le ((band3 f z).mp h)
    rw [if_neg (h₀.trans (h₁.trans hs)).not_gt,if_neg (h₁.trans hs).not_gt,if_neg hs.not_gt]
    rfl

theorem band_unique (f : AffineKey) (i j : Fin 4) (z : ℝ × ℝ)
    (h : bh (bandFaces f i) z) (g : bh (bandFaces f j) z) : i = j :=
  (band_id f i z h).symm.trans (band_id f j z g)

theorem band_cover (f : AffineKey) (z : ℝ × ℝ) :
    (∃ i, bh (bandFaces f i) z) ∨
    ∃ j, (cutWall f j).X*z.1 + (cutWall f j).Y*z.2 = (cutWall f j).Z := by
  by_cases he : ∃ j, evalKey f z = cut j ∧ ¬flat f
  · obtain ⟨j,hj,hf⟩ := he
    right
    refine ⟨j,?_⟩
    rw [cutWall,dif_neg hf]
    exact eq_sub_iff_add_eq.mpr hj
  left
  have step (j : Fin 3) (h : ¬evalKey f z < cut j) : lower f j z := by
    rcases (not_lt.mp h).eq_or_lt with h'|h'
    · exact Or.inr ⟨h'.symm,Classical.byContradiction fun hf => he ⟨j,h'.symm,hf⟩⟩
    · exact Or.inl h'
  by_cases h₀ : evalKey f z < cut 0
  · exact ⟨0,(band0 f z).mpr h₀⟩
  by_cases h₁ : evalKey f z < cut 1
  · exact ⟨1,(band1 f z).mpr ⟨step 0 h₀,h₁⟩⟩
  by_cases h₂ : evalKey f z < cut 2
  · exact ⟨2,(band2 f z).mpr ⟨step 1 h₁,h₂⟩⟩
  exact ⟨3,(band3 f z).mpr (step 2 h₂)⟩

theorem band_early (f : AffineKey) (j : Fin 4) (z : ℝ × ℝ) (h : bh (bandFaces f j) z) :
    j.val = 0 ↔ evalKey f z < cut 0 := by
  constructor
  · intro hj
    have he : j = 0 := Fin.ext hj
    subst j
    exact (band0 f z).mp h
  · intro hl
    exact congrArg Fin.val (band_unique f j 0 z h ((band0 f z).mpr hl))

end NTL157.Knot

#print axioms NTL157.Knot.band_unique
#print axioms NTL157.Knot.band_cover
#print axioms NTL157.Knot.band_early
