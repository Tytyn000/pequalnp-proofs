import PEqualNP.Defs

/- Verified upper bounds for three Atlas tables. Minimality remains open in this file. -/

namespace PEqualNP.Outside.Research78726

open PEqualNP.CircuitLowerBounds PEqualNP.MetaComplexity

def witness : Circuit := ⟨[⟨.or, [2, 0]⟩,
    ⟨.and, [5, 6]⟩,
    ⟨.and, [3, 7]⟩,
    ⟨.and, [1, 8]⟩,
    ⟨.and, [3, 5]⟩,
    ⟨.or, [3, 1]⟩,
    ⟨.and, [0, 11]⟩,
    ⟨.or, [12, 5]⟩,
    ⟨.and, [2, 13]⟩,
    ⟨.or, [10, 14]⟩,
    ⟨.and, [4, 15]⟩,
    ⟨.or, [9, 16]⟩,
    ⟨.not, [17]⟩], 18⟩

set_option maxRecDepth 10000 in
set_option maxHeartbeats 0 in
theorem upperBound :
    HasCircuitSize 6 (fun x => (4283694609072127 : Nat).testBit (tableIndex x)) 13 := by
  refine ⟨witness, ?_, by decide, ?_⟩
  · unfold FanInTwo
    intro g hg
    simp only [witness, List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel

end PEqualNP.Outside.Research78726

open PEqualNP.CircuitLowerBounds PEqualNP.MetaComplexity

namespace PEqualNP.Outside.Research78793

def witness : Circuit :=
  ⟨[⟨.and, [2, 3]⟩,
    ⟨.and, [2, 5]⟩,
    ⟨.or, [4, 6]⟩,
    ⟨.and, [1, 8]⟩,
    ⟨.and, [3, 8]⟩,
    ⟨.or, [7, 10]⟩,
    ⟨.or, [1, 11]⟩,
    ⟨.or, [2, 5]⟩,
    ⟨.and, [9, 13]⟩,
    ⟨.or, [0, 14]⟩,
    ⟨.or, [2, 3]⟩,
    ⟨.and, [15, 16]⟩,
    ⟨.and, [12, 17]⟩], 18⟩

set_option maxRecDepth 10000 in
set_option maxHeartbeats 0 in
theorem upperBound :
    HasCircuitSize 6 (fun x => (17213013553640958080 : Nat).testBit (tableIndex x)) 13 := by
  refine ⟨witness, ?_, by decide, ?_⟩
  · unfold FanInTwo
    intro g hg
    simp only [witness, List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel

end PEqualNP.Outside.Research78793

open PEqualNP.CircuitLowerBounds PEqualNP.MetaComplexity

namespace PEqualNP.Outside.Research79372

def witness : Circuit :=
  ⟨[⟨.or, [1, 5]⟩,
    ⟨.and, [4, 6]⟩,
    ⟨.or, [3, 7]⟩,
    ⟨.and, [5, 7]⟩,
    ⟨.or, [0, 9]⟩,
    ⟨.or, [2, 5]⟩,
    ⟨.and, [3, 10]⟩,
    ⟨.or, [2, 12]⟩,
    ⟨.and, [6, 8]⟩,
    ⟨.and, [10, 11]⟩,
    ⟨.and, [1, 15]⟩,
    ⟨.and, [13, 14]⟩,
    ⟨.or, [16, 17]⟩,
    ⟨.not, [18]⟩], 19⟩

set_option maxRecDepth 10000 in
set_option maxHeartbeats 0 in
theorem upperBound :
    HasCircuitSize 6 (fun x => (850434516268927 : Nat).testBit (tableIndex x)) 14 := by
  refine ⟨witness, ?_, by decide, ?_⟩
  · unfold FanInTwo
    intro g hg
    simp only [witness, List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel

end PEqualNP.Outside.Research79372
