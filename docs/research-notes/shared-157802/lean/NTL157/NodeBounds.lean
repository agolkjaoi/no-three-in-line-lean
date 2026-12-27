import NTL157.NodeWindow

/-! The transverse range test needs only the three pivot vertices,
the two ends of the main pixel slab and the two slope cuts. Any point
of a shared source region hit by the ray survives this finite test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

private theorem ends (f : ℝ → ℝ) (m : ℝ) (hf : ∀ x y, f x - f y = m*(x-y))
    {l t r : ℝ} (hl : l < t) (hr : t < r) :
    (∃ e : Bool, f (if e then r else l) ≤ f t) ∧
    (∃ e : Bool, f t ≤ f (if e then r else l)) := by
  rcases le_total 0 m with hm|hm
  · refine ⟨⟨false,?_⟩,⟨true,?_⟩⟩
    · exact sub_nonneg.mp ((hf t l).symm ▸ mul_nonneg hm (sub_nonneg.mpr hl.le) :
        0 ≤ f t - f l)
    · exact sub_nonneg.mp ((hf r t).symm ▸ mul_nonneg hm (sub_nonneg.mpr hr.le) :
        0 ≤ f r - f t)
  · refine ⟨⟨true,?_⟩,⟨false,?_⟩⟩
    · exact sub_nonpos.mp ((hf r t).symm ▸ mul_nonpos_of_nonpos_of_nonneg hm
        (sub_nonneg.mpr hr.le) : f r - f t ≤ 0)
    · exact sub_nonpos.mp ((hf t l).symm ▸ mul_nonpos_of_nonpos_of_nonneg hm
        (sub_nonneg.mpr hl.le) : f t - f l ≤ 0)

theorem window_bounds (D : Shape) (c : Chart) (i : Grid 160) (a : Fin 3)
    {l t r x : ℝ} (hl : l < t) (hr : t < r)
    (hx : slabEdge (majorIndex c i) false < x ∧ x < slabEdge (majorIndex c i) true) :
    (∃ e d, windowValue D c l r i a e d ≤ transverse c (D.vertex a) t x) ∧
    (∃ e d, transverse c (D.vertex a) t x ≤ windowValue D c l r i a e d) := by
  let m : ℝ := if c.2 then -1 else 1
  let z := D.vertex a
  have edge (u : ℝ) := ends (transverse c z u) (m*u)
    (by intro b d; unfold transverse m; ring) hx.1 hx.2
  obtain ⟨⟨e,he⟩,⟨e',he'⟩⟩ := ends (fun u => transverse c z u x) (m*(x-major c z))
    (by intro b d; unfold transverse m; ring) hl hr
  obtain ⟨d,hd⟩ := (edge (if e then r else l)).1
  obtain ⟨d',hd'⟩ := (edge (if e' then r else l)).2
  have eq (s : Bool) :
      (if s then slabEdge (majorIndex c i) true else slabEdge (majorIndex c i) false)
        = slabEdge (majorIndex c i) s := by cases s <;> rfl
  rw [eq] at hd hd'
  exact ⟨⟨e,d,hd.trans he⟩,⟨e',d',he'.trans hd'⟩⟩

theorem shared_hit {D : Shape} {v : Table.Role} {w : Wts} {z : ℝ × ℝ} {q : Tri}
    {c : Chart} {l t r s : ℝ} (hp : Fold.Pivot D v w z) (hl : l < t) (hr : t < r)
    (hx : rayAt z c t s ∈ sharedZone v q z) : Hit D c l r q.1 := by
  obtain ⟨hm,hlo,hhi⟩ := shared_edges c hx
  rw [← transverse_ray,transverse_blend hp.simple hp.point] at hlo hhi
  have pair (a : Fin 3) := window_bounds D c q.1 a hl hr hm
  constructor
  · by_contra h
    apply (not_le.mpr hhi)
    calc
      _ = ∑ i, w i * slabEdge (minorIndex c q.1) true := by rw [← sum_mul,hp.simple.2,one_mul]
      _ ≤ _ := by
        refine sum_le_sum fun i _ => mul_le_mul_of_nonneg_left ?_ (hp.simple.1 i)
        obtain ⟨e,d,hb⟩ := (pair i).1
        exact le_of_not_gt fun ht => h ⟨i,e,d,hb.trans_lt ht⟩
  · by_contra h
    apply (not_le.mpr hlo)
    calc
      _ ≤ ∑ i, w i * slabEdge (minorIndex c q.1) false := by
        refine sum_le_sum fun i _ => mul_le_mul_of_nonneg_left ?_ (hp.simple.1 i)
        obtain ⟨e,d,hb⟩ := (pair i).2
        exact le_of_not_gt fun ht => h ⟨i,e,d,ht.trans_le hb⟩
      _ = _ := by rw [← sum_mul,hp.simple.2,one_mul]

end NTL157.Node

#print axioms NTL157.Node.window_bounds
#print axioms NTL157.Node.shared_hit
