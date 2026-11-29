# The nine-gate case

This is a combinatorial argument. The link to the Lean circuit model remains
to be formalized. Use the dependency graph after trimming unreachable gates,
discarding constant references and counting each distinct wire dependency once.
All eight graph inputs are essential. An essential NOT has one predecessor.
The graph is connected with at most 2s−1 dependency edges on 8+s vertices
for s reachable gates. At s=9 it has at most one edge in excess of a tree.
In the tree case an input upstream of NOT has only a negative path to the
output, which contradicts monotonicity and essential dependence.

With one excess edge, exactly one vertex v below the output has two outgoing
edges, and all other non-output vertices have one. Every input upstream of
NOT needs some path to the output that avoids NOT. Otherwise the output would
be antitone in that input, by monotonicity of the AND/OR gates on either side
of NOT. Consequently every path from such an input to NOT passes through v,
including its endpoints. In particular v is upstream of NOT. Any variable
upstream of v can influence the output only through v.

Let S be the inputs upstream of v. The part upstream of v contains no NOT,
so the value of v is monotone in S. It is nonconstant since S is nonempty
and every input is essential. If S is all eight inputs, then the target is a
nonconstant monotone Boolean function of v alone, so it equals v. The unique
NOT would be replaceable by a constant: with all inputs zero or one the
original output is respectively zero or one, and the output is monotone in
the cut signal. In detail, fixing NOT to false gives the right output when
v=1, because the signal entering NOT must be a nonconstant monotone function
of v alone and hence equal v. When v=0, replacing NOT by false can only
decrease the output, which is already false.

Otherwise, connectedness of the target graph gives a crossing edge. Fix the
outside inputs to just its outside endpoint. The target as a function on S
is then nonconstant, monotone, and determined by v, so it equals v. The
same reasoning with all outside inputs false would make the internal edge
function equal v if S had an internal edge. This is impossible because
the singleton at the inside endpoint of the crossing edge makes v true
and the internal edge function false. Thus S is independent. For each
outside vertex adjacent to S, fixing only that vertex outside makes v the
OR of its neighbors in S. Essentiality forces every member of S to occur in
this OR, since all paths from S to the output go through v. Therefore all
members of S have identical neighbor sets. The graph has no distinct
nonadjacent vertices with identical neighbor sets, so S is a singleton.

Set this singleton to false. The remaining input variables now have at most
one path each to the output, since the only branching vertex became constant.
Unfolding gives a read-once Boolean formula, possibly with NOT and constants.
The graph with any vertex deleted contains a triangle: the triangles
{0,3,5} and {1,4,7} are disjoint. Set all inputs outside a surviving triangle
to false. The resulting function is majority on three variables. It cannot
be computed by a read-once AND/OR/NOT formula: propagate constants and push
NOT to literals by De Morgan. The root splits the three essential variables
into one and two. Fixing the singleton literal to the absorbing value of the
root gives a constant cofactor, whereas both cofactors of majority are
nonconstant. This excludes the one-excess-edge case.
