import PEqualNP.Defs

namespace PEqualNP.Outside.L_meta_51958

open PEqualNP.CircuitLowerBounds

private def witness : List Gate :=
  [⟨.or, [0, 6]⟩,
    ⟨.and, [3, 8]⟩,
    ⟨.or, [1, 2]⟩,
    ⟨.or, [7, 10]⟩,
    ⟨.and, [4, 11]⟩,
    ⟨.or, [9, 12]⟩,
    ⟨.or, [0, 1]⟩,
    ⟨.or, [3, 14]⟩,
    ⟨.or, [6, 15]⟩,
    ⟨.or, [7, 16]⟩,
    ⟨.and, [5, 17]⟩,
    ⟨.or, [13, 18]⟩,
    ⟨.or, [0, 2]⟩,
    ⟨.and, [6, 20]⟩,
    ⟨.or, [19, 21]⟩,
    ⟨.and, [7, 16]⟩,
    ⟨.or, [22, 23]⟩]

end PEqualNP.Outside.L_meta_51958

theorem PEqualNP.Outside.L_meta_51958.upperBound17 : ∃ (gates' : List PEqualNP.CircuitLowerBounds.Gate) (o' : ℕ), (∀ g ∈ gates', (g.op = PEqualNP.CircuitLowerBounds.GateOp.and ∨ g.op = PEqualNP.CircuitLowerBounds.GateOp.or) ∧ g.inputs.length ≤ 2) ∧ gates'.length = 17 ∧ ∀ x : Fin 8 → Bool, PEqualNP.CircuitLowerBounds.Circuit.eval ⟨gates', o'⟩ (List.ofFn x) = decide (∃ i < ([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).length / 2, (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i) 0) false = true ∧ (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i + 1) 0) false = true) := by
  refine ⟨PEqualNP.Outside.L_meta_51958.witness, 24, ?_, by decide, ?_⟩
  · intro g hg
    simp only [PEqualNP.Outside.L_meta_51958.witness, List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel