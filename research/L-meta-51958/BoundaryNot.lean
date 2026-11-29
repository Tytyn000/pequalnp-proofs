import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_51958

variable {α : Type*} [Preorder α]
variable {f h : α → Bool} {g : α → Bool → Bool}

theorem replaceNotByFalse
    (eval : ∀ x, f x = g x (!h x))
    (increasingControl : ∀ x, Monotone (g x))
    (increasingInputs : Monotone (fun x => g x false))
    (positiveCover : ∀ x, f x = true →
      ∃ y, y ≤ x ∧ f y = true ∧ h y = true) :
    ∀ x, f x = g x false := by
  intro x
  have lower : g x false ≤ f x := by
    rw [eval x]
    apply increasingControl x
    cases h x <;> decide
  apply le_antisymm _ lower
  cases fx : f x with
  | false =>
    cases g x false <;> decide
  | true =>
    obtain ⟨y, le, fy, hy⟩ := positiveCover x fx
    have gy : g y false = true := by simpa [eval y, hy] using fy
    have upper := increasingInputs le
    change g y false ≤ g x false at upper
    simpa [gy] using upper

theorem replaceNotByTrue
    (eval : ∀ x, f x = g x (!h x))
    (increasingControl : ∀ x, Monotone (g x))
    (increasingInputs : Monotone (fun x => g x true))
    (negativeCover : ∀ x, f x = false →
      ∃ y, x ≤ y ∧ f y = false ∧ h y = false) :
    ∀ x, f x = g x true := by
  intro x
  have upper : f x ≤ g x true := by
    rw [eval x]
    apply increasingControl x
    cases h x <;> decide
  apply le_antisymm upper
  cases fx : f x with
  | true =>
    cases g x true <;> decide
  | false =>
    obtain ⟨y, le, fy, hy⟩ := negativeCover x fx
    have gy : g y true = false := by simpa [eval y, hy] using fy
    have lower := increasingInputs le
    change g x true ≤ g y true at lower
    simpa [gy] using lower

end PEqualNP.Outside.L_meta_51958
