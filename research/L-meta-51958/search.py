"""Search for a circuit on the eight inputs of L-meta-51958."""
import argparse
from itertools import combinations

from pysat.formula import IDPool
from pysat.solvers import Solver


EDGES = [(0,3),(1,4),(2,4),(0,5),(1,5),(3,5),(0,6),(2,6),
         (3,6),(5,6),(0,7),(1,7),(3,7),(4,7),(5,7),(6,7)]
TARGET = [any(mask >> a & 1 and mask >> b & 1 for a,b in EDGES)
          for mask in range(256)]


def search(size, all_rows, budget, engine):
    pool = IDPool()
    solver = Solver(name=engine)
    add = lambda *lits: solver.add_clause(list(lits))

    def one(n):
        options = [pool.id() for _ in range(n)]
        add(*options)
        for a,b in combinations(options, 2):
            add(-a,-b)
        return options

    gates = [(one(10+j), one(10+j), one(3)) for j in range(size)]
    for j,(left,right,ops) in enumerate(gates):
        for i,literal in enumerate(left):
            for other in right[:i]:
                add(-literal,-other)
        add(-ops[2],left[0])
        for prev_left,prev_right,prev_ops in gates[:j]:
            add(-prev_ops[2],-ops[2])
        if j:
            for i,literal in enumerate(gates[j-1][1]):
                for other in right[:i]:
                    add(-literal,-other)

    # Remove gates outside the output cone, then pad with gates of the form u OR u.
    for wire in range(2, 9+size):
        add(*(selectors[wire] for left,right,_ in gates
              for selectors in (left,right) if len(selectors)>wire))

    truth = pool.id()
    add(truth)

    def sample(mask):
        wires = [-truth,truth]+[truth if mask>>i&1 else -truth for i in range(8)]
        for left,right,(and_op,or_op,not_op) in gates:
            l,r,out = (pool.id() for _ in range(3))
            for selectors,read in ((left,l),(right,r)):
                for select,w in zip(selectors,wires):
                    add(-select,-read,w)
                    add(-select,read,-w)
            add(-and_op,l,-out)
            add(-and_op,r,-out)
            add(-and_op,-l,-r,out)
            add(-or_op,-l,out)
            add(-or_op,-r,out)
            add(-or_op,l,r,-out)
            add(-not_op,r,out)
            add(-not_op,-r,-out)
            wires.append(out)
        add(wires[-1] if TARGET[mask] else -wires[-1])

    checked = {mask for mask in range(256)
               if all(TARGET[mask ^ (1<<i)] != TARGET[mask]
                      for i in range(8) if bool(mask>>i&1) == TARGET[mask])}
    if all_rows:
        checked = set(range(256))
    for mask in sorted(checked):
        sample(mask)

    while True:
        solver.conf_budget(budget)
        verdict = solver.solve_limited()
        print(f'rows={len(checked)} result={verdict}', flush=True)
        if not verdict:
            return
        model = set(solver.get_model())
        circuit = [[next(i for i,var in enumerate(choice) if var in model)
                    for choice in (ops,left,right)] for left,right,ops in gates]
        failures = []
        for mask,expected in enumerate(TARGET):
            wires = [False,True]+[bool(mask>>i&1) for i in range(8)]
            for op,l,r in circuit:
                wires.append((wires[l] and wires[r]) if op==0 else
                             (wires[l] or wires[r]) if op==1 else not wires[r])
            if wires[-1] != expected:
                failures.append(mask)
        if not failures:
            print(circuit)
            return
        assert not checked.intersection(failures)
        for mask in failures:
            sample(mask)
        checked.update(failures)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('size', type=int)
    parser.add_argument('--all', action='store_true')
    parser.add_argument('--budget', type=int, default=1000000)
    parser.add_argument('--engine', default='g4')
    args = parser.parse_args()
    search(args.size, args.all, args.budget, args.engine)
