import NTL157.RunSlice

/-! D5. Recover a populated coefficient tile from every long code.
Both roles come from the run reader at actual grid points. The run
search is used once at each signed offset. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Runs
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}
    {r : a.Runs x u} {g : Cuts a.q} {c : Code}

/-- An actual code in a slice certifies that the corresponding rectangle
survives the empty-tile filter. Only the sign of the piece is used here. -/
theorem slice_nonempty {W : Dir} {y : Slot u} (hd : 0 < g.D)
    (hs : r.slice g W y c) : (r.rect g W y).box.Nonempty := by
  let p := (r.rect g W y).piece 0 0 0 0 0 0 y.1 0
  obtain ⟨i,hi,_⟩ := mem_image.mp ((r.member g hd W y p rfl).mpr hs)
  exact ⟨i,hi⟩

theorem Exact.locate (h : r.Exact) (hg : g.Good n) (hc : c ∈ a.codes x)
    (hl : g.long (a.group x) n c) :
    ∃ i : r.Tiles g, r.slice g i.val.1 i.val.2 c := by
  obtain ⟨b,i,W⟩ := c
  have hb : 1 < b := (show 1 < 8 by decide).trans
    ((hg.first _).trans_lt hl.1)
  obtain ⟨hw,hn,hf,hi,hle,hcop⟩ := (a.ray_codes hb).mp hc
  have hb' : 0 < b := Nat.zero_lt_of_lt hb
  have hi' := Int.natAbs_pos.mpr hi
  let s := decide (i < 0)
  have he : signed s i.natAbs = i := by
    simp only [signed,s,decide_eq_true_eq]
    split <;> omega
  have hs : if s then i < 0 else 0 < i := by
    simp only [s,decide_eq_true_eq]
    split <;> omega
  obtain ⟨j,hj⟩ := h.find W hw s i.natAbs hi' (by rw [he]; exact hn)
  obtain ⟨k,hk⟩ := h.find W hw false b hb' hf
  let y : Slot u := (s,j,k)
  have hnear := (h.read W hw s j i.natAbs hi' hj).2.1
  rw [he] at hnear
  have hfar := (h.read W hw false k b hb' hk).2.1
  have hrole : a.group x (b,i,W) = r.roles W y := Prod.ext hnear hfar
  have hlong : g.long (fun _ => r.roles W y) n (b,i,W) := by
    unfold Cuts.long at hl
    rw [hrole] at hl
    exact hl
  have hpos : 0 < ht W := by
    have hw' := (a.ray_bounds hw).1
    by_contra! hz
    unfold ht at hz
    exact hw' (Prod.ext (by change W.1 = 0; omega) (by change W.2 = 0; omega))
  have hlen : b ≤ n / ht W := by
    have hh := length hf.1
    rw [Int.natAbs_natCast] at hh
    exact (Nat.le_div_iff_mul_le hpos).mpr hh.le
  have ht : r.slice g W y (b,i,W) := ⟨rfl,hs,hj,hk,hlong,hlen,hle,hcop⟩
  have hd : 0 < g.D := by
    have hgt : (0:ℝ) < g.D := (by norm_num : (0:ℝ)<10^46).trans_le hg.thin
    exact Nat.cast_pos.mp hgt
  exact ⟨⟨(⟨W,hw⟩,y),slice_nonempty hd ht⟩,ht⟩

end NTL157.GridLine.Design.Runs

#print axioms NTL157.GridLine.Design.Runs.slice_nonempty
#print axioms NTL157.GridLine.Design.Runs.Exact.locate
