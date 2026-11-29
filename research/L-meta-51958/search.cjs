const fs = require('node:fs');

const edges = [[0,3],[1,4],[2,4],[0,5],[1,5],[3,5],[0,6],[2,6],
  [3,6],[5,6],[0,7],[1,7],[3,7],[4,7],[5,7],[6,7]];
const size = Number(process.argv[2]);
const allowNot = process.argv[3] === 'one-not';
const file = process.argv[4];
const bit = (mask, i) => Boolean(mask & (1 << i));
const target = mask => edges.some(([a,b]) => bit(mask,a) && bit(mask,b));
const all = Array.from({length:256}, (_,i) => i);
const allInputs = Array.from({length:8}, (_,i) => i);
const boundary = all.filter(mask => target(mask)
  ? !allInputs.some(i => bit(mask,i) && target(mask ^ (1 << i)))
  : !allInputs.some(i => !bit(mask,i) && !target(mask | (1 << i))));

let count = 0;
const clauses = [];
const fresh = () => ++count;
const add = (...lits) => clauses.push(lits.join(' ') + ' 0');
const vector = n => Array.from({length:n}, fresh);
function exactlyOne(lits) {
  add(...lits);
  for (let i=0; i<lits.length; i++)
    for (let j=i+1; j<lits.length; j++) add(-lits[i], -lits[j]);
}
const truth = fresh();
add(truth);
const gates = Array.from({length:size}, (_,i) => ({
  left: vector(10+i), right: vector(10+i), ops: vector(allowNot ? 3 : 2)
}));
const strong = process.argv.includes('--strong');
const essentialNot = process.argv.includes('--essential-not');
if (essentialNot && !allowNot) throw new Error('--essential-not requires one-not');
function selectedFailure(flag, positive) {
  const arg = process.argv.find(value=>value.startsWith(flag+'='));
  if (!arg) return undefined;
  const mask = Number(arg.slice(flag.length+1));
  if (!essentialNot || !boundary.includes(mask) || target(mask)!==positive)
    throw new Error(flag+' requires a boundary mask of the appropriate polarity');
  return mask;
}
const failEdge = selectedFailure('--fail-edge',true);
const failIndependent = selectedFailure('--fail-independent',false);
const notAt = process.argv.find(arg=>arg.startsWith('--not-at='));
if (notAt) {
  const index = Number(notAt.slice('--not-at='.length));
  if (!essentialNot || !Number.isInteger(index) || index<0 || index>=size)
    throw new Error('--not-at requires a valid position and --essential-not');
  add(gates[index].ops[2]);
}
const notTrueOnEdge = [];
const notFalseOnIndependent = [];
const edgeFailures = [];
const independentFailures = [];
if (essentialNot) add(...gates.map(gate=>gate.ops[2]));
const padding = essentialNot && strong ? vector(size) : null;
for (let i=0; i<size; i++) {
  const {left,right,ops} = gates[i];
  exactlyOne(left);
  exactlyOne(right);
  exactlyOne(ops);
  // AND and OR commute. NOT reads its right operand and fixes the ignored left operand to false.
  for (let l=0; l<left.length; l++)
    for (let r=0; r<l; r++) add(-left[l], -right[r]);
  if (allowNot) {
    add(-ops[2], left[0]);
    for (let j=0; j<i; j++) add(-ops[2], -gates[j].ops[2]);
  }
  if (essentialNot) {
    // Fixed to true at the bottom and false at the top, an essential NOT
    // needs at least two later non-padding gates to yield a monotone output.
    if (i+2>=size) add(-ops[2]);
    else if (padding) add(-ops[2],-padding[i+2]);
  }
  if (padding) {
    const pad = padding[i];
    if (i === 0) add(-pad);
    else add(-padding[i-1],pad);
    add(-pad,ops[1]);
    add(-pad,left.at(-1));
    add(-pad,right.at(-1));
    add(-ops[0],-left[0]);
    add(-ops[1],-left[0]);
    add(-left[1]);
    add(-right[0]);
    add(-right[1]);
    for (let wire=2; wire<left.length; wire++)
      add(pad,-left[wire],-right[wire]);
  }
  if (strong && i > 0) {
    // In a canonical topological ordering the maximum operand index is nondecreasing.
    const previous = gates[i-1];
    for (let r=0; r<gates[i-1].right.length; r++)
      for (let earlier=0; earlier<r; earlier++)
        add(-previous.right[r], -right[earlier]);
    // The same maximum means the two gates are independent, so break ties
    // by the smaller operand and then by the operation.
    for (let r=0; r<previous.right.length; r++) {
      for (let a=0; a<=r; a++) {
        for (let b=0; b<a; b++)
          add(-previous.right[r],-right[r],-previous.left[a],-left[b]);
        for (let op=0; op<ops.length; op++)
          for (let earlier=0; earlier<op; earlier++)
            add(-previous.right[r],-right[r],-previous.left[a],-left[a],
              -previous.ops[op],-ops[earlier]);
      }
    }
  }
}
if (strong) {
  // Trim unused gates, then pad to the requested size with identity gates.
  for (let wire=2; wire<10+size-1; wire++) {
    const readers = gates.flatMap(({left,right}) =>
      wire < left.length ? [left[wire],right[wire]] : []);
    add(...readers);
  }
}
if (process.argv.includes('--positive-paths')) {
  if (!strong) throw new Error('--positive-paths requires --strong');
  // Every essential input of a monotone function needs a path avoiding NOT.
  // Otherwise increasing that input can only decrease the output.
  const reaches = Array(10+size).fill(-truth);
  reaches[10+size-1] = truth;
  for (let wire=10+size-2;wire>=2;wire--) {
    const paths = [];
    for (let j=Math.max(0,wire-9);j<size;j++) {
      const {left,right,ops} = gates[j];
      const path = fresh();
      add(-path,left[wire],right[wire]);
      if (allowNot) add(-path,-ops[2]);
      add(-path,reaches[10+j]);
      paths.push(path);
    }
    reaches[wire] = fresh();
    add(-reaches[wire],...paths);
    if (wire<10) add(reaches[wire]);
  }
}
if (process.argv.includes('--four-block-cuts') || process.argv.includes('--block-width-cuts')) {
  if (!strong) throw new Error('--four-block-cuts requires the output at the end');
  const inputBlocks = [];
  const general = process.argv.includes('--block-width-cuts');
  for (let mask=1;mask<255;mask++) {
    const inputs = allInputs.filter(i=>bit(mask,i)).map(i=>i+2);
    if (!general && inputs.length!==4) continue;
    const inside = all.filter(x=>(x&mask)===x);
    const outside = all.filter(y=>(y&mask)===0);
    const rows = new Set(inside.map(x=>outside.map(y=>Number(target(x|y))).join('')));
    const width = Math.ceil(Math.log2(rows.size));
    if (width>=2) inputBlocks.push({inputs,width});
  }
  const byInput = allInputs.map(input => {
    const wires = [-truth,-truth,...allInputs.map(i=>i===input ? truth : -truth)];
    for (const {left,right} of gates) {
      const a = read(left,wires), b = read(right,wires), out = fresh();
      add(-a,out);
      add(-b,out);
      add(a,b,-out);
      wires.push(out);
    }
    return wires.slice(10);
  });
  function unionDependency(indices, gate) {
    const literals = indices.map(i=>byInput[i][gate]);
    if (literals.length===1) return literals[0];
    const out = fresh();
    for (const literal of literals) add(-literal,out);
    add(-out,...literals);
    return out;
  }
  const dependencies = inputBlocks.map(({inputs,width}) => {
    const indices = allInputs.filter(i=>inputs.includes(i+2));
    const others = allInputs.filter(i=>!inputs.includes(i+2));
    const prefix = gates.slice(0,-1);
    return {inputs,width,
      inside:prefix.map((_,i)=>unionDependency(indices,i)),
      outside:prefix.map((_,i)=>unionDependency(others,i))};
  });
  for (let cut=1;cut<size;cut++) {
    const later = gates.slice(cut);
    const live = Array.from({length:10+cut},(_,wire)=>{
      const readers = later.flatMap(({left,right})=>[left[wire],right[wire]]);
      const bit = fresh();
      for (const reader of readers) add(-reader,bit);
      add(-bit,...readers);
      return bit;
    });
    for (const {inputs,width,inside,outside} of dependencies) {
      const escapes = [];
      const blockSignals = live.slice(10).map((active,i)=>{
        const crosses = fresh(), mixed = fresh();
        add(-crosses,active);
        add(-crosses,inside[i]);
        add(-active,-inside[i],crosses);
        add(-mixed,crosses);
        add(-mixed,outside[i]);
        add(-crosses,-outside[i],mixed);
        escapes.push(mixed);
        return crosses;
      });
      blockSignals.push(...inputs.map(i=>live[i]));
      // Outside-only signals carry no information about the block.
      // A mixed signal invalidates the one-way separation argument.
      // A true counter literal certifies that at least k signals cross.
      let previous = [truth, ...Array(width).fill(-truth)];
      for (const signal of blockSignals) {
        const next = [truth];
        for (let k=1;k<=width;k++) {
          const atLeast = fresh();
          add(-atLeast,previous[k],signal);
          add(-atLeast,previous[k],previous[k-1]);
          next.push(atLeast);
        }
        previous = next;
      }
      add(...escapes,previous[width]);
    }
  }
}
if (essentialNot) {
  for (let n=0; n<size; n++) {
    const not = gates[n].ops[2];
    for (let j=n+1; j<size; j++) {
      const {left,right} = gates[j];
      // Forbid a direct edge from NOT to the actual output gate.
      const guard = j+1===size ? [] : padding ? [-padding[j+1]] : null;
      if (guard) {
        add(-not,-left[10+n],...guard);
        add(-not,-right[10+n],...guard);
      }
    }
  }
}
if (process.argv.includes('--control')) {
  const known = [[1,1,2],[0,0,3],[1,0,3],[1,4,5],[0,4,8],[1,1,10],[1,2,10],[1,9,12],[1,6,13],[0,6,14],[0,5,16],[1,11,16],[1,17,18],[0,7,19],[1,15,20],[1,21,22]];
  if (size!==known.length || essentialNot)
    throw new Error('--control requires 16 gates and permits the monotone witness');
  known.forEach(([op,a,b],i) => {
    add(gates[i].ops[op]);
    add(gates[i].left[Math.min(a,b)+2]);
    add(gates[i].right[Math.max(a,b)+2]);
  });
}
function read(selectors, values) {
  const out = fresh();
  selectors.forEach((s,i) => {
    add(-s,-out,values[i]);
    add(-s,out,-values[i]);
  });
  return out;
}
const nearBoundary = new Set(boundary.flatMap(mask =>
  [mask, ...allInputs.map(i=>mask^(1<<i))]));
const rising = process.argv.includes('--rising-paths');
if (rising && !process.argv.includes('--all')) throw new Error('--rising-paths requires --all');
const evaluations = new Map();
const samples = process.argv.includes('--all') ? all :
  process.argv.includes('--near-boundary') ? all.filter(mask=>nearBoundary.has(mask)) : boundary;
for (const mask of samples) {
  const values = [-truth,truth,...allInputs.map(i => bit(mask,i) ? truth : -truth)];
  const counterfactual = essentialNot && boundary.includes(mask) ? values.slice() : null;
  for (const {left,right,ops} of gates) {
    const l = read(left,values), r = read(right,values), out = fresh();
    const [and,or,not] = ops;
    add(-and,-l,-r,out);
    add(-and,l,-out);
    add(-and,r,-out);
    add(-or,l,r,-out);
    add(-or,-l,out);
    add(-or,-r,out);
    if (allowNot) {
      add(-not,r,out);
      add(-not,-r,-out);
      if (essentialNot && boundary.includes(mask)) {
        const signed = target(mask) ? out : -out;
        const witness = fresh();
        add(-witness,not);
        add(-witness,signed);
        add(-not,-signed,witness);
        (target(mask) ? notTrueOnEdge : notFalseOnIndependent).push(witness);
        const a = read(left,counterfactual), b = read(right,counterfactual), c = fresh();
        add(-and,-a,-b,c);
        add(-and,a,-c);
        add(-and,b,-c);
        add(-or,a,b,-c);
        add(-or,-a,c);
        add(-or,-b,c);
        // Fix NOT to false on edges and true on maximal independent sets.
        add(-not,target(mask) ? -c : c);
        counterfactual.push(c);
      }
    }
    values.push(out);
  }
  if (rising) evaluations.set(mask,values);
  add(target(mask) ? values.at(-1) : -values.at(-1));
  if (counterfactual) {
    const failures = target(mask) ? edgeFailures : independentFailures;
    const failure = target(mask) ? -counterfactual.at(-1) : counterfactual.at(-1);
    failures.push(failure);
    if (mask===failEdge || mask===failIndependent) add(failure);
  }
}
if (essentialNot) {
  add(...notTrueOnEdge);
  add(...notFalseOnIndependent);
  add(...edgeFailures);
  add(...independentFailures);
}
if (rising) {
  for (const edge of boundary.filter(target)) {
    for (const input of allInputs.filter(i=>bit(edge,i))) {
      const low = evaluations.get(edge^(1<<input));
      const high = evaluations.get(edge);
      const path = allInputs.map(i=>i===input ? truth : -truth);
      path.unshift(-truth,-truth);
      for (const {left,right,ops} of gates) {
        const a = read(left,path), b = read(right,path), out = fresh();
        const wire = path.length;
        add(-out,a,b);
        if (allowNot) add(-out,-ops[2]);
        add(-out,-low[wire]);
        add(-out,high[wire]);
        path.push(out);
      }
      add(path.at(-1));
    }
  }
}
fs.writeFileSync(file, `p cnf ${count} ${clauses.length}\n${clauses.join('\n')}\n`);
fs.writeFileSync(file + '.json', JSON.stringify({gates,samples}));
console.log(JSON.stringify({count,clauses:clauses.length,samples:samples.length}));
