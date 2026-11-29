# Lower bound for circuits with an essential NOT

A circuit for this graph depends on all eight input bits. For each vertex, choose
an incident edge and turn on its other endpoint alone. Turning on the chosen
vertex changes the output from false to true.

Consider the dependency graph of the output after trimming unreachable gates.
Count distinct dependencies and omit constant inputs. A NOT gate with a constant
input is replaceable, so any residual circuit contains an active NOT of
indegree one. The other gates have indegree at most two. If there are (s)
reachable gates, connectivity gives at least (8+s-1) dependency edges and
fan-in gives at most (2s-1). Thus (s) is at least eight.

If (s=8), the underlying graph is a tree. In particular, every input has a
unique directed path to the output. The NOT has at least one input vertex
upstream: equality in the edge count makes every reachable AND/OR binary
with two distinct nonconstant predecessors, and NOT has a nonconstant
predecessor. Each input upstream of NOT is antitone at the output. Along its
unique path, AND/OR preserve the direction of monotonicity and NOT reverses
it once. The target is monotone and depends essentially on that input, a
contradiction. This leaves sizes 9 through 15 for the residual search.

This graph argument still needs to be formalized in the project's Lean model.
An independent SAT run with all 256 rows and the current residual encoder
returned UNSAT at sizes seven and eight.
