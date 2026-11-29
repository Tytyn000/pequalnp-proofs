const edges = [9,18,20,33,34,40,65,68,72,96,129,130,136,144,160,192];
const inputs = Array.from({length:256}, (_,mask)=>mask);
const target = inputs.map(mask=>edges.some(edge=>(mask&edge)===edge));
const subsets = mask=>inputs.filter(x=>(x&mask)===x);
const partitions = [];
for (const block of inputs) {
  const inside = subsets(block);
  const outside = subsets(255^block);
  const rows = new Map();
  for (const x of inside) {
    const key = outside.map(y=>Number(target[x|y])).join('');
    if (!rows.has(key)) rows.set(key,x);
  }
  const witnesses = [...rows.values()].slice(0,5);
  const distinctions = [];
  for (let a=0;a<witnesses.length;a++) {
    for (let b=a+1;b<witnesses.length;b++) {
      const x=witnesses[a], z=witnesses[b];
      const y=outside.find(y=>target[x|y]!==target[z|y]);
      if (y===undefined) throw new Error('Identical rows');
      distinctions.push([x,z,y]);
    }
  }
  partitions.push({block, inputs:Math.log2(inside.length),
    rowCount:rows.size, witnesses, distinctions});
}
const summary = {};
for (const {inputs, rowCount} of partitions) {
  const row = summary[inputs] ??= {total:0, moreThanFourRows:0};
  row.total++;
  if (rowCount>4) row.moreThanFourRows++;
}
console.log(JSON.stringify(process.argv.includes('--certificates') ? partitions : summary));
