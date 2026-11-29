import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_51958

theorem directNotAnd {n : Nat} {h q : (Fin n → Bool) → Bool}
    (mh : Monotone h)
    (atTop : (!h (fun _ => true) && q (fun _ => true)) = true) :
    (∀ x, h x = false) ∧ (∀ x, (!h x && q x) = q x) := by
  have htop : h (fun _ => true) = false := by
    cases e : h (fun _ => true) <;> simp_all
  have allFalse : ∀ x, h x = false := by
    intro x
    have le : x ≤ (fun _ => true) := by
      intro i
      change x i ≤ true
      cases x i <;> decide
    have bounded := mh le
    rw [htop] at bounded
    cases e : h x <;> simp_all
    exact (by decide : ¬ (true ≤ false)) bounded
  exact ⟨allFalse, fun x => by simp [allFalse x]⟩

theorem directNotOr {n : Nat} {h q : (Fin n → Bool) → Bool}
    (mh : Monotone h)
    (atBottom : (!h (fun _ => false) || q (fun _ => false)) = false) :
    (∀ x, h x = true) ∧ (∀ x, (!h x || q x) = q x) := by
  have hbottom : h (fun _ => false) = true := by
    cases e : h (fun _ => false) <;> simp_all
  have allTrue : ∀ x, h x = true := by
    intro x
    have le : (fun _ => false) ≤ x := by
      intro i
      change false ≤ x i
      cases x i <;> decide
    have bounded := mh le
    rw [hbottom] at bounded
    cases e : h x <;> simp_all
    exact (by decide : ¬ (true ≤ false)) bounded
  exact ⟨allTrue, fun x => by simp [allTrue x]⟩

end PEqualNP.Outside.L_meta_51958
