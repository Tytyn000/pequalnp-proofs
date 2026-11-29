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


theorem falseReplacementIffAtMinimal [WellFoundedLT α]
    (eval : ∀ x, f x = g x (!h x))
    (increasingControl : ∀ x, Monotone (g x))
    (increasingInputs : Monotone (fun x => g x false)) :
    (∀ x, f x = g x false) ↔
      ∀ x, Minimal (fun y => f y = true) x → g x false = true := by
  constructor
  · intro equal x hx
    exact (equal x).symm.trans hx.1
  · intro boundary x
    have lower : g x false ≤ f x := by
      rw [eval x]
      apply increasingControl x
      cases h x <;> decide
    apply le_antisymm _ lower
    cases fx : f x with
    | false => cases g x false <;> decide
    | true =>
      obtain ⟨y, le, minimal⟩ :=
        exists_minimal_le_of_wellFoundedLT (fun y => f y = true) x fx
      have upper := increasingInputs le
      change g y false ≤ g x false at upper
      simpa [boundary y minimal] using upper

theorem trueReplacementIffAtMaximal [WellFoundedGT α]
    (eval : ∀ x, f x = g x (!h x))
    (increasingControl : ∀ x, Monotone (g x))
    (increasingInputs : Monotone (fun x => g x true)) :
    (∀ x, f x = g x true) ↔
      ∀ x, Maximal (fun y => f y = false) x → g x true = false := by
  constructor
  · intro equal x hx
    exact (equal x).symm.trans hx.1
  · intro boundary x
    have upper : f x ≤ g x true := by
      rw [eval x]
      apply increasingControl x
      cases h x <;> decide
    apply le_antisymm upper
    cases fx : f x with
    | true => cases g x true <;> decide
    | false =>
      obtain ⟨y, le, maximal⟩ :=
        exists_maximal_ge_of_wellFoundedGT (fun y => f y = false) x fx
      have lower := increasingInputs le
      change g x true ≤ g y true at lower
      simpa [boundary y maximal] using lower

def edgeInput {n : Nat} (edge : Fin n × Fin n) (i : Fin n) : Bool :=
  decide (i = edge.1 ∨ i = edge.2)

theorem minimalEdgeInput {n : Nat} (edges : Finset (Fin n × Fin n))
    (x : Fin n → Bool)
    (minimal : Minimal (fun y : Fin n → Bool =>
      ∃ e ∈ edges, y e.1 = true ∧ y e.2 = true) x) :
    ∃ e ∈ edges, x = edgeInput e := by
  obtain ⟨e, mem, left, right⟩ := minimal.1
  have le : edgeInput e ≤ x := by
    intro i
    change edgeInput e i ≤ x i
    by_cases hit : i = e.1 ∨ i = e.2
    · obtain rfl | rfl := hit
      · simp [edgeInput, left]
      · simp [edgeInput, right]
    · simp only [edgeInput, decide_eq_false hit]
      cases x i <;> decide
  have pos : ∃ p ∈ edges, edgeInput e p.1 = true ∧ edgeInput e p.2 = true :=
    ⟨e, mem, by simp [edgeInput], by simp [edgeInput]⟩
  exact ⟨e, mem, le_antisymm (minimal.2 pos le) le⟩


def graphEdges : List (Fin 8 × Fin 8) :=
  [(0,3), (1,4), (2,4), (0,5), (1,5), (3,5), (0,6), (2,6),
    (3,6), (5,6), (0,7), (1,7), (3,7), (4,7), (5,7), (6,7)]

def graphTarget (x : Fin 8 → Bool) : Bool :=
  decide (∃ i : Fin 16,
    let edge := graphEdges.getD i.val (0, 0)
    x edge.1 = true ∧ x edge.2 = true)

def independentInput (i : Fin 9) (j : Fin 8) : Bool :=
  (([7, 14, 17, 24, 36, 48, 66, 80, 132] : List Nat).getD i.val 0).testBit j.val

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem independentCover :
    ∀ x : Fin 8 → Bool, graphTarget x = false →
      ∃ i : Fin 9, (∀ j : Fin 8, x j ≤ independentInput i j) ∧
        graphTarget (independentInput i) = false := by
  decide +kernel

def edgeRow (i : Fin 16) : Fin 8 → Bool :=
  edgeInput (graphEdges.getD i.val (0, 0))

set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem edgeCover :
    ∀ x : Fin 8 → Bool, graphTarget x = true →
      ∃ i : Fin 16, (∀ j : Fin 8, edgeRow i j ≤ x j) ∧
        graphTarget (edgeRow i) = true := by
  decide +kernel


set_option maxRecDepth 100000 in
set_option maxHeartbeats 0 in
theorem graphTargetMatchesStatement : ∀ x : Fin 8 → Bool,
    graphTarget x = decide (∃ i < ([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).length / 2, (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i) 0) false = true ∧ (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i + 1) 0) false = true) := by
  decide +kernel

open PEqualNP.CircuitLowerBounds

def bankLE (a b : List Bool) : Prop :=
  a.length = b.length ∧ ∀ i, a.getD i false ≤ b.getD i false

private theorem appendValue {a b : List Bool} {u v : Bool}
    (hab : bankLE a b) (huv : u ≤ v) : bankLE (a ++ [u]) (b ++ [v]) := by
  refine ⟨by simpa using hab.1, ?_⟩
  intro i
  rw [List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD]
  by_cases hi : i < a.length
  · have hi' : i < b.length := hab.1 ▸ hi
    rw [List.getElem?_append_left hi, List.getElem?_append_left hi']
    simpa only [List.getD_eq_getElem?_getD] using hab.2 i
  · rw [List.getElem?_append_right (Nat.le_of_not_gt hi),
      List.getElem?_append_right (by rw [← hab.1]; omega), ← hab.1]
    by_cases he : i = a.length
    · simpa [he] using huv
    · have hn : i - a.length ≠ 0 := by omega
      simp [hn]

private theorem andValues {a b : List Bool} (hab : bankLE a b) (inputs : List Nat) :
    (inputs.map fun i => a.getD i false).all id ≤
      (inputs.map fun i => b.getD i false).all id := by
  induction inputs with
  | nil => exact le_rfl
  | cons i rest ih =>
    have h := hab.2 i
    simp only [List.map_cons, List.all_cons, id_eq]
    exact (by decide : ∀ a b u v : Bool, a ≤ b → u ≤ v → (a && u) ≤ (b && v))
      _ _ _ _ h ih

private theorem orValues {a b : List Bool} (hab : bankLE a b) (inputs : List Nat) :
    (inputs.map fun i => a.getD i false).any id ≤
      (inputs.map fun i => b.getD i false).any id := by
  induction inputs with
  | nil => exact le_rfl
  | cons i rest ih =>
    have h := hab.2 i
    simp only [List.map_cons, List.any_cons, id_eq]
    exact (by decide : ∀ a b u v : Bool, a ≤ b → u ≤ v → (a || u) ≤ (b || v))
      _ _ _ _ h ih

private def step (wires : List Bool) (gate : Gate) : List Bool :=
  wires ++ [gate.op.eval (gate.inputs.map fun i => wires.getD i false)]

theorem monotoneGateFold (gates : List Gate)
    (ops : ∀ g ∈ gates, g.op = .and ∨ g.op = .or)
    {a b : List Bool} (hab : bankLE a b) :
    bankLE (gates.foldl step a) (gates.foldl step b) := by
  induction gates generalizing a b with
  | nil => exact hab
  | cons g rest ih =>
    simp only [List.foldl_cons]
    apply ih (fun gate hm => ops gate (List.mem_cons_of_mem g hm))
    unfold step
    apply appendValue hab
    rcases ops g (by simp) with he | he
    · simpa only [he, GateOp.eval] using andValues hab g.inputs
    · simpa only [he, GateOp.eval] using orValues hab g.inputs

theorem monotoneCircuit {n : Nat} (circuit : Circuit)
    (ops : ∀ g ∈ circuit.gates, g.op = .and ∨ g.op = .or) :
    Monotone (fun x : Fin n → Bool => circuit.eval (List.ofFn x)) := by
  intro x y hxy
  have start : bankLE (List.ofFn x) (List.ofFn y) := by
    refine ⟨by simp, ?_⟩
    intro i
    simp only [List.getD_eq_getElem?_getD, List.getElem?_ofFn]
    split
    · simpa using hxy ⟨i, ‹i < n›⟩
    · decide
  exact (monotoneGateFold circuit.gates ops start).2 circuit.output


def cutOutput {n : Nat} (before after : List Gate) (output : Nat)
    (x : Fin n → Bool) (z : Bool) : Bool :=
  (after.foldl step (before.foldl step (List.ofFn x) ++ [z])).getD output false

theorem cutOutputMonotoneControl {n : Nat} (before after : List Gate) (output : Nat)
    (opsAfter : ∀ g ∈ after, g.op = .and ∨ g.op = .or)
    (x : Fin n → Bool) :
    Monotone (cutOutput before after output x) := by
  intro u v uv
  let bank := before.foldl step (List.ofFn x)
  have same : bankLE bank bank := ⟨rfl, fun _ => le_rfl⟩
  exact (monotoneGateFold after opsAfter (appendValue same uv)).2 output

theorem cutOutputMonotoneInputs {n : Nat} (before after : List Gate) (output : Nat)
    (opsBefore : ∀ g ∈ before, g.op = .and ∨ g.op = .or)
    (opsAfter : ∀ g ∈ after, g.op = .and ∨ g.op = .or)
    (z : Bool) :
    Monotone (fun x : Fin n → Bool => cutOutput before after output x z) := by
  intro x y hxy
  have start : bankLE (List.ofFn x) (List.ofFn y) := by
    refine ⟨by simp, ?_⟩
    intro i
    simp only [List.getD_eq_getElem?_getD, List.getElem?_ofFn]
    split
    · simpa using hxy ⟨i, ‹i < n›⟩
    · decide
  have prefixOrder := monotoneGateFold before opsBefore start
  exact (monotoneGateFold after opsAfter (appendValue prefixOrder le_rfl)).2 output

def notInput {n : Nat} (before : List Gate) (inputs : List Nat)
    (x : Fin n → Bool) : Bool :=
  ((inputs.map fun i => (before.foldl step (List.ofFn x)).getD i false)).headD false

theorem circuitEqualsCut {n : Nat} (before after : List Gate) (inputs : List Nat)
    (output : Nat) (x : Fin n → Bool) :
    (⟨before ++ ⟨.not, inputs⟩ :: after, output⟩ : Circuit).eval (List.ofFn x) =
      cutOutput before after output x (!notInput before inputs x) := by
  change ((before ++ ⟨.not, inputs⟩ :: after).foldl step (List.ofFn x)).getD output false = _
  rw [List.foldl_append]
  rfl

def constantGate (z : Bool) : Gate :=
  if z then ⟨.and, []⟩ else ⟨.or, []⟩

theorem constantCircuitEqualsCut {n : Nat} (before after : List Gate)
    (output : Nat) (x : Fin n → Bool) (z : Bool) :
    (⟨before ++ constantGate z :: after, output⟩ : Circuit).eval (List.ofFn x) =
      cutOutput before after output x z := by
  change ((before ++ constantGate z :: after).foldl step (List.ofFn x)).getD output false = _
  rw [List.foldl_append]
  cases z <;> rfl

theorem constantCircuitSize (before after : List Gate) (inputs : List Nat)
    (output : Nat) (z : Bool) :
    (⟨before ++ constantGate z :: after, output⟩ : Circuit).size =
      (⟨before ++ ⟨.not, inputs⟩ :: after, output⟩ : Circuit).size := by
  simp [Circuit.size]

theorem graphReplaceNot
    (before after : List Gate) (inputs : List Nat) (output : Nat)
    (opsBefore : ∀ g ∈ before, g.op = .and ∨ g.op = .or)
    (opsAfter : ∀ g ∈ after, g.op = .and ∨ g.op = .or)
    (exactCircuit : ∀ x : Fin 8 → Bool,
      (⟨before ++ ⟨.not, inputs⟩ :: after, output⟩ : Circuit).eval (List.ofFn x) =
        graphTarget x)
    (test :
      (∀ i : Fin 16, cutOutput before after output (edgeRow i) false = true) ∨
      (∀ i : Fin 9, cutOutput before after output (independentInput i) true = false)) :
    ∃ z : Bool, ∀ x : Fin 8 → Bool,
      (⟨before ++ constantGate z :: after, output⟩ : Circuit).eval (List.ofFn x) =
        graphTarget x := by
  have eval x : graphTarget x =
      cutOutput before after output x (!notInput before inputs x) :=
    (exactCircuit x).symm.trans (circuitEqualsCut before after inputs output x)
  have control := cutOutputMonotoneControl (n := 8) before after output opsAfter
  have mono := cutOutputMonotoneInputs (n := 8) before after output opsBefore opsAfter
  rcases test with low | high
  · refine ⟨false, ?_⟩
    intro x
    rw [constantCircuitEqualsCut]
    symm
    apply (falseReplacementIffAtMinimal eval control (mono false)).2 _ x
    intro m minimal
    obtain ⟨i, le, atEdge⟩ := edgeCover m minimal.1
    have same : edgeRow i = m := le_antisymm le (minimal.2 atEdge le)
    simpa [same] using low i
  · refine ⟨true, ?_⟩
    intro x
    rw [constantCircuitEqualsCut]
    symm
    apply (trueReplacementIffAtMaximal eval control (mono true)).2 _ x
    intro m maximal
    obtain ⟨i, le, independent⟩ := independentCover m maximal.1
    have same : independentInput i = m := le_antisymm (maximal.2 independent le) le
    simpa [same] using high i


theorem splitUniqueNot (gates : List Gate)
    (basis : ∀ g ∈ gates, g.op = .and ∨ g.op = .or ∨ g.op = .not)
    (unique : ∀ i j : Fin gates.length,
      (gates.get i).op = .not → (gates.get j).op = .not → i = j) :
    (∀ g ∈ gates, g.op = .and ∨ g.op = .or) ∨
      ∃ before inputs after, gates = before ++ ⟨.not, inputs⟩ :: after ∧
        (∀ g ∈ before, g.op = .and ∨ g.op = .or) ∧
        (∀ g ∈ after, g.op = .and ∨ g.op = .or) := by
  induction gates with
  | nil => exact Or.inl (by simp)
  | cons g rest ih =>
    have basisRest k hk := basis k (List.mem_cons_of_mem g hk)
    have nextCase (head : g.op = .and ∨ g.op = .or) :
        (∀ k ∈ g :: rest, k.op = .and ∨ k.op = .or) ∨
          ∃ before inputs after, g :: rest = before ++ ⟨.not, inputs⟩ :: after ∧
            (∀ k ∈ before, k.op = .and ∨ k.op = .or) ∧
            (∀ k ∈ after, k.op = .and ∨ k.op = .or) := by
      have uniqueRest (i j : Fin rest.length)
          (hi : (rest.get i).op = .not) (hj : (rest.get j).op = .not) : i = j := by
        have eq := unique i.succ j.succ
          (by simpa only [List.get_cons_succ'] using hi)
          (by simpa only [List.get_cons_succ'] using hj)
        exact Fin.succ_inj.mp eq
      rcases ih basisRest uniqueRest with all | ⟨before, inputs, after, eq, hb, ha⟩
      · exact Or.inl (by simpa only [List.forall_mem_cons] using And.intro head all)
      · exact Or.inr ⟨g :: before, inputs, after, congrArg (g :: ·) eq,
          by simpa only [List.forall_mem_cons] using And.intro head hb, ha⟩
    rcases basis g (by simp) with ha | ho | hn
    · exact nextCase (Or.inl ha)
    · exact nextCase (Or.inr ho)
    · right
      refine ⟨[], g.inputs, rest, ?_, by simp, ?_⟩
      · cases g
        simp_all
      · intro k hk
        rcases basisRest k hk with ha | ho | hnot
        · exact Or.inl ha
        · exact Or.inr ho
        · obtain ⟨i, rfl⟩ := List.mem_iff_get.mp hk
          have eq := unique 0 i.succ
            (by simpa only [List.get_cons_zero] using hn)
            (by simpa only [List.get_cons_succ'] using hnot)
          have absurd : (0 : Nat) = i.val + 1 := congrArg Fin.val eq
          omega

theorem graphConstantReplacement
    (before after : List Gate) (inputs : List Nat) (output : Nat)
    (opsBefore : ∀ g ∈ before, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2)
    (opsAfter : ∀ g ∈ after, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2)
    (exactCircuit : ∀ x : Fin 8 → Bool,
      (⟨before ++ ⟨.not, inputs⟩ :: after, output⟩ : Circuit).eval (List.ofFn x) =
        graphTarget x)
    (test :
      (∀ i : Fin 16, cutOutput before after output (edgeRow i) false = true) ∨
      (∀ i : Fin 9, cutOutput before after output (independentInput i) true = false)) :
    ∃ gates' : List Gate,
      (∀ g ∈ gates', (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
      gates'.length = (before ++ ⟨.not, inputs⟩ :: after).length ∧
      ∀ x : Fin 8 → Bool, (⟨gates', output⟩ : Circuit).eval (List.ofFn x) = graphTarget x := by
  obtain ⟨z, eq⟩ := graphReplaceNot before after inputs output
    (fun g hm => (opsBefore g hm).1) (fun g hm => (opsAfter g hm).1) exactCircuit test
  refine ⟨before ++ constantGate z :: after, ?_, by simp, eq⟩
  intro g hg
  simp only [List.mem_append, List.mem_cons] at hg
  rcases hg with hb | rfl | ha
  · exact opsBefore g hb
  · cases z <;> simp [constantGate]
  · exact opsAfter g ha


def hasSmallResidualCircuit : Prop :=
  ∃ (before after : List Gate) (inputs : List Nat) (output : Nat),
    (∀ g ∈ before, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
    (∀ g ∈ after, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
    inputs.length ≤ 2 ∧
    (before ++ ⟨.not, inputs⟩ :: after).length < 16 ∧
    (∀ x : Fin 8 → Bool,
      (⟨before ++ ⟨.not, inputs⟩ :: after, output⟩ : Circuit).eval (List.ofFn x) =
        graphTarget x) ∧
    (∃ i : Fin 16, cutOutput before after output (edgeRow i) false = false) ∧
    (∃ i : Fin 9, cutOutput before after output (independentInput i) true = true)

theorem graphReduction
    (sufficient : ∃ (gates : List Gate) (output : Nat),
      (∀ g ∈ gates, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
      gates.length = 16 ∧
      (∀ x : Fin 8 → Bool, (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x))
    (exclude : ¬ hasSmallResidualCircuit)
    (gates : List Gate) (output : Nat)
    (basis : ∀ g ∈ gates, (g.op = .and ∨ g.op = .or ∨ g.op = .not) ∧ g.inputs.length ≤ 2)
    (unique : ∀ i j : Fin gates.length,
      (gates.get i).op = .not → (gates.get j).op = .not → i = j)
    (exactCircuit : ∀ x : Fin 8 → Bool,
      (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x) :
    ∃ (gates' : List Gate) (output' : Nat),
      (∀ g ∈ gates', (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
      gates'.length ≤ gates.length ∧
      ∀ x : Fin 8 → Bool, (⟨gates', output'⟩ : Circuit).eval (List.ofFn x) = graphTarget x := by
  classical
  by_cases enough : 16 ≤ gates.length
  · obtain ⟨gates', output', ops, size, eval⟩ := sufficient
    exact ⟨gates', output', ops, size ▸ enough, eval⟩
  rcases splitUniqueNot gates (fun g hg => (basis g hg).1) unique with
    all | ⟨before, inputs, after, split, hb, ha⟩
  · exact ⟨gates, output, fun g hg => ⟨all g hg, (basis g hg).2⟩, le_rfl, exactCircuit⟩
  · subst gates
    have beforeOK g hg := And.intro (hb g hg) (basis g (List.mem_append_left _ hg)).2
    have afterOK g hg := And.intro (ha g hg)
      (basis g (List.mem_append_right _ (List.mem_cons_of_mem _ hg))).2
    by_cases test :
        (∀ i : Fin 16, cutOutput before after output (edgeRow i) false = true) ∨
        (∀ i : Fin 9, cutOutput before after output (independentInput i) true = false)
    · obtain ⟨wins, ops, size, eval⟩ :=
        graphConstantReplacement before after inputs output beforeOK afterOK exactCircuit test
      exact ⟨wins, output, ops, Nat.le_of_eq size, eval⟩
    · exfalso
      push Not at test
      obtain ⟨⟨i, low⟩, ⟨j, high⟩⟩ := test
      have hin := (basis ⟨.not, inputs⟩ (by simp)).2
      refine exclude ⟨before, after, inputs, output, beforeOK, afterOK, hin, by omega,
        exactCircuit, ⟨i, ?_⟩, ⟨j, ?_⟩⟩
      · cases e : cutOutput before after output (edgeRow i) false <;> simp_all
      · cases e : cutOutput before after output (independentInput j) true <;> simp_all


end PEqualNP.Outside.L_meta_51958

namespace PEqualNP.Outside.L_meta_51958

open PEqualNP.CircuitLowerBounds

private def witness : List Gate :=
  [⟨.or, [1, 2]⟩,
    ⟨.or, [0, 3]⟩,
    ⟨.or, [1, 9]⟩,
    ⟨.or, [2, 9]⟩,
    ⟨.or, [4, 5]⟩,
    ⟨.or, [6, 10]⟩,
    ⟨.or, [12, 13]⟩,
    ⟨.and, [3, 0]⟩,
    ⟨.and, [4, 8]⟩,
    ⟨.and, [5, 13]⟩,
    ⟨.and, [6, 11]⟩,
    ⟨.and, [7, 14]⟩,
    ⟨.or, [15, 16]⟩,
    ⟨.or, [17, 18]⟩,
    ⟨.or, [20, 21]⟩,
    ⟨.or, [19, 22]⟩]

end PEqualNP.Outside.L_meta_51958

theorem PEqualNP.Outside.L_meta_51958.upperBound16 : ∃ (gates' : List PEqualNP.CircuitLowerBounds.Gate) (o' : ℕ), (∀ g ∈ gates', (g.op = PEqualNP.CircuitLowerBounds.GateOp.and ∨ g.op = PEqualNP.CircuitLowerBounds.GateOp.or) ∧ g.inputs.length ≤ 2) ∧ gates'.length = 16 ∧ ∀ x : Fin 8 → Bool, PEqualNP.CircuitLowerBounds.Circuit.eval ⟨gates', o'⟩ (List.ofFn x) = decide (∃ i < ([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).length / 2, (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i) 0) false = true ∧ (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i + 1) 0) false = true) := by
  refine ⟨PEqualNP.Outside.L_meta_51958.witness, 23, ?_, by decide, ?_⟩
  · intro g hg
    simp only [PEqualNP.Outside.L_meta_51958.witness, List.mem_cons, List.not_mem_nil, or_false] at hg
    rcases hg with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp
  · decide +kernel

namespace PEqualNP.Outside.L_meta_51958

open PEqualNP.CircuitLowerBounds

def postedTarget (x : Fin 8 → Bool) : Bool :=
  decide (∃ i < ([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).length / 2, (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i) 0) false = true ∧ (List.ofFn x).getD (([0, 3, 1, 4, 2, 4, 0, 5, 1, 5, 3, 5, 0, 6, 2, 6, 3, 6, 5, 6, 0, 7, 1, 7, 3, 7, 4, 7, 5, 7, 6, 7] : List ℕ).getD (2 * i + 1) 0) false = true)

theorem postedStatementOfNoSmallResidual (exclude : ¬ hasSmallResidualCircuit) :
    ∀ (gates : List Gate) (output : Nat),
      (∀ g ∈ gates, (g.op = .and ∨ g.op = .or ∨ g.op = .not) ∧ g.inputs.length ≤ 2) →
      (∀ i j : Fin gates.length, (gates.get i).op = .not →
        (gates.get j).op = .not → i = j) →
      (∀ x : Fin 8 → Bool, (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = postedTarget x) →
      ∃ (gates' : List Gate) (output' : Nat),
        (∀ g ∈ gates', (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
        gates'.length ≤ gates.length ∧
        ∀ x : Fin 8 → Bool, (⟨gates', output'⟩ : Circuit).eval (List.ofFn x) = postedTarget x := by
  have sufficient : ∃ (gates : List Gate) (output : Nat),
      (∀ g ∈ gates, (g.op = .and ∨ g.op = .or) ∧ g.inputs.length ≤ 2) ∧
      gates.length = 16 ∧
      (∀ x : Fin 8 → Bool, (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x) := by
    obtain ⟨gates, output, ops, size, eval⟩ := upperBound16
    exact ⟨gates, output, ops, size, fun x => (eval x).trans (graphTargetMatchesStatement x).symm⟩
  intro gates output ops unique exactCircuit
  obtain ⟨gates', output', ops', size, eval⟩ :=
    graphReduction sufficient exclude gates output ops unique
      (fun x => (exactCircuit x).trans (graphTargetMatchesStatement x).symm)
  exact ⟨gates', output', ops', size, fun x => (eval x).trans (graphTargetMatchesStatement x)⟩


private theorem foldSuffix (gates : List Gate) (bank : List Bool) :
    ∃ suffix, gates.foldl step bank = bank ++ suffix := by
  induction gates generalizing bank with
  | nil => exact ⟨[], by simp⟩
  | cons g gates ih =>
    obtain ⟨suffix, eq⟩ := ih (step bank g)
    refine ⟨g.op.eval (g.inputs.map fun i => bank.getD i false) :: suffix, ?_⟩
    simpa [step, List.append_assoc] using eq

private theorem foldLength (gates : List Gate) (bank : List Bool) :
    (gates.foldl step bank).length = bank.length + gates.length := by
  induction gates generalizing bank with
  | nil => simp
  | cons g gates ih =>
    simp only [List.foldl_cons, ih, step, List.length_append, List.length_nil,
      List.length_cons]
    omega

theorem evalTakeGates (gates : List Gate) (output k : Nat) (bank : List Bool)
    (hk : k ≤ gates.length) (hi : output < bank.length + k) :
    (⟨gates.take k, output⟩ : Circuit).eval bank =
      (⟨gates, output⟩ : Circuit).eval bank := by
  let prefixBank := (gates.take k).foldl step bank
  have len : prefixBank.length = bank.length + k := by
    simp [prefixBank, foldLength, Nat.min_eq_left hk]
  obtain ⟨suffix, eq⟩ := foldSuffix (gates.drop k) prefixBank
  have all : gates.foldl step bank = prefixBank ++ suffix := by
    rw [← List.take_append_drop k gates, List.foldl_append]
    exact eq
  change prefixBank.getD output false = (gates.foldl step bank).getD output false
  rw [all, List.getD_eq_getElem?_getD, List.getD_eq_getElem?_getD]
  rw [List.getElem?_append_left (len ▸ hi)]

theorem graphOutputIsGate (gates : List Gate) (output : Nat)
    (ok : ∀ x : Fin 8 → Bool, (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x) :
    8 ≤ output ∧ output < 8 + gates.length := by
  constructor
  · by_contra h
    have lt : output < 8 := by omega
    let idx : Fin 8 := ⟨output, lt⟩
    let single (j : Fin 8) : Bool := decide (j = idx)
    have independent : ∀ i : Fin 8, graphTarget (fun j => decide (j = i)) = false := by
      decide +kernel
    have yes : (⟨gates, output⟩ : Circuit).eval (List.ofFn single) = true := by
      have e := evalTakeGates gates output 0 (List.ofFn single) (Nat.zero_le _) (by simpa using lt)
      have base : (⟨[], output⟩ : Circuit).eval (List.ofFn single) = true := by
        change (List.ofFn single).getD output false = true
        rw [List.getD_eq_getElem?_getD, List.getElem?_ofFn]
        simp only [dite_eq_left lt, Option.getD_some, single, idx, decide_true]
      exact e.symm.trans (by simpa using base)
    have no := (ok single).trans (independent idx)
    rw [yes] at no
    contradiction
  · by_contra h
    let x := edgeRow 0
    have yes : graphTarget x = true := by decide +kernel
    have no := ok x
    change (gates.foldl step (List.ofFn x)).getD output false = graphTarget x at no
    have len : (gates.foldl step (List.ofFn x)).length = 8 + gates.length := by simp [foldLength]
    have outside : ¬ output < (gates.foldl step (List.ofFn x)).length := by
      rw [len]
      exact h
    rw [List.getD_eq_getElem?_getD, List.getElem?_eq_none (Nat.le_of_not_gt outside)] at no
    rw [yes] at no
    contradiction

theorem graphTrimOutput (gates : List Gate) (output : Nat)
    (ok : ∀ x : Fin 8 → Bool, (⟨gates, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x) :
    ∃ k ≤ gates.length, 0 < k ∧ output = 8 + (gates.take k).length - 1 ∧
      ∀ x : Fin 8 → Bool, (⟨gates.take k, output⟩ : Circuit).eval (List.ofFn x) = graphTarget x := by
  obtain ⟨lo, hi⟩ := graphOutputIsGate gates output ok
  let k := output + 1 - 8
  have hk : k ≤ gates.length := by dsimp [k]; omega
  have size : (gates.take k).length = k := by simp [Nat.min_eq_left hk]
  refine ⟨k, hk, by dsimp [k]; omega, ?_, ?_⟩
  · rw [size]
    dsimp [k]
    omega
  · intro x
    have ev := evalTakeGates gates output k (List.ofFn x) hk
    apply (ev ?_).trans (ok x)
    simp only [List.length_ofFn]
    dsimp [k]
    omega

end PEqualNP.Outside.L_meta_51958
