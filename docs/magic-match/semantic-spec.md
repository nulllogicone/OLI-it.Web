# Wortraum and Magic Match semantics

Status: draft for architect review · Specification version 1 · 2026-11-28

Scope: source behavior at the revisions pinned in the [source map](source-map.md). [Issue #63](https://github.com/nulllogicone/OLI-it.Web/issues/63) tracks discovery. The [persistence contract](persistence-contract.md) describes how the editors produce the inputs. The [questions](open-questions.md) track decisions that need architect input.

## Documented intent

The historical marking guide describes a Code as an annotation of a PostIt using semantic coordinates and an Angler as the receiving filter. It describes two values per coordinate: a verb controlling the role of the marking and an attribute controlling the other side's acceptable marking. Wortraum navigation exposes more specific or further areas. The logic guide presents strict, loose, indifferent and negative markings and describes single versus multiple choices within a group. These are design statements, with differences from SQL listed below. Sources [L1–L2](source-map.md#legacy).

## Implemented coordinates and weights

A Knoten belongs to a Netz. A Zweig belongs to a Baum. A Knoten or Zweig can link onward to a Netz or Baum. These links form a navigable graph with potentially reused subgraphs. The saved coordinates contain the immediate Knoten and its Netz, and optionally the selected Zweig and its owning Baum. Branch-to-branch navigation retains the last Knoten, including across further Bäume. A transition to another Netz lets the next Knoten establish a new anchor. The full route from the root is absent from the row. Sources [L3–L6](source-map.md#legacy).

A Code has Ringe with `OLIs/Get`. An Angler has Löcher with `ILOs/Fit`. A new marking copies the appropriate Knoten defaults even for a Zweig. This is default inheritance at insertion. The read, update and SQL matching paths consume stored integers. Changes to vocabulary defaults do not recalculate existing marking values through these paths. A node-only row has SQL NULL in both branch fields. Absence of a row and an attribute value of zero have different effects. The dropdown offers `33`, `32`, `22`, `20`, `10`. RDF import maps verb 1 to Nicht, 2 to Sollte, 3 to Muss on both sides. Its attribute map also includes 0 for Egal. The matching SQL names the Angler-side strict and loose gates `bin` and `wäre`. Sources [L2–L6](source-map.md#legacy).

## Implemented pair predicate · Bison / `oli.beissen`

The procedure takes a Code GUID and an Angler GUID, reads their marking rows, and returns SQL integer **0** on success or **−1** at the first failing gate. The return code carries no score or explanation. It makes no writes. No direct lookup of the hierarchy, owner, PostIt metadata, scan flag or status occurs. The gates below are ordered as in the [versioned definitions](source-map.md#sql-versions).

| Gate | Outer rows that can fail | Failure condition |
|---|---|---|
| Presence | Pair | Either side has zero rows for the supplied GUID. |
| Code strict | Ring with `OLIs = 3` | No Loch at the same Knoten with `ILOs >= Ring.Get` and, if the Ring has a Zweig, the same Zweig. |
| Angler strict | Loch with `ILOs = 3` | No Ring at the same Knoten with `OLIs >= Loch.Fit` and, if the Loch has a Zweig, the same Zweig. |
| Code loose, branch | Ring with `OLIs = 2`, `Get >= 2`, Baum present | Ring's Baum is absent from the qualifying Loch Baum projection described below. |
| Angler loose, branch | Loch with `ILOs = 2`, `Fit >= 2`, Baum present | Loch's Baum is absent from the qualifying Ring Baum projection, with sides reversed. |
| Code loose, node | Ring with `OLIs = 2`, `Get >= 2`, Baum absent | Ring's Netz is absent from the qualifying Loch Netz projection described below. |
| Angler loose, node | Loch with `ILOs = 2`, `Fit >= 2`, Baum absent | Loch's Netz is absent from the qualifying Ring Netz projection, with sides reversed. |

The loose projections are separate from the outer row under test. For the Code branch gate, a candidate Loch projects its own Baum if there exists **any** Ring for the same Code with verb 2, equal Knoten and Zweig, and `Ring.Get <= Loch.ILOs`. The node gate projects the candidate's Netz and uses equality on Knoten alone. The Angler projections use any verb-2 Loch, `Loch.Fit <= Ring.OLIs`, and the corresponding equality tests. The inner verb-2 rows have no minimum attribute filter or Baum-presence filter. A `20` row can therefore supply evidence for a `22` row in the same projected group. The branch projection does not compare the inner supporting row's Baum with the candidate's Baum. Preserve SQL `NOT IN` semantics: a NULL candidate Baum can make absence UNKNOWN and suppress rejection. The mandatory Knoten and loose Netz projections use non-null columns in the inspected DDL.

The strict condition treats a NULL Zweig on the **requiring side** as unrestricted for that Knoten. A branch-specific requirement can fail against a node-only offering even though the reverse requirement would succeed. A descendant with a different Knoten does not satisfy a strict ancestor. Separate branch levels under the same Knoten still require identical Zweig when the requiring row has one. Neither branch nor node gates walk onward links or compute transitive inheritance. The loose node check can admit a different Knoten through shared qualifying Netz evidence, a grouping effect visible without any topological traversal.

Verb 1 never creates an explicit negative gate. An opposite verb of 1 can satisfy a threshold of 0 and cannot satisfy 2 or 3. Verb 2 with attribute below 2 imposes no loose requirement, even when no coordinate matches. Two populated sides with only `20` or `10` can match with disjoint coordinates. SQL uses equality for gating at verb 2/3 and integer comparison for the opposite threshold. It has neither an aggregate score nor an exclusivity test for `33`. SQL NULL is relevant to optional GUIDs. Weights themselves are non-null in this DDL.

## Implemented catch reconciliation · Fission / `oli.fischen`

Each optional GUID defaults to all-zero. An all-zero dimension selects every row of its parent table. A nonzero GUID selects only that row, and NULL or an unknown nonzero GUID selects no row for that side. Nested cursors evaluate the selected Code × Angler pairs inside a transaction. `beissen` receives actual row GUIDs. For return 0, insert the pair into Spiegel if absent, or leave the existing row untouched. For any other return, delete an existing pair. Untested pairs are untouched. The insert specifies the two GUIDs and lets the schema supply the timestamp. The procedure emits no match result set. The equivalent SQL consumer is the materialized Spiegel relation. The legacy UI invokes recomputation explicitly on the Code or Angler, and its wrapper can run it synchronously or dispatch to a queue. Sources [L7–L9](source-map.md#legacy).

## Differences requiring confirmation

| Historical guide | Observed implementation |
|---|---|
| Negative marking excludes the opposite marking, with a documented exception | No dedicated negative or exception branch in the selected SQL. |
| Loose needs at least one successful marking | The SQL requires coverage for each demanded projected Netz/Baum and can pool support across distinct markings in a group. The guide does not define this SQL grouping key. |
| Strong marking distinguishes a single choice from multiple choices | SQL checks thresholds and existence. The traced editor and marking schema permit multiple distinct choices in one group. |
| Navigation exposes increasingly specific concepts | Matching checks stored IDs. Navigation and database grouping have different effects; branch wildcard behavior is local to a Knoten. |

## Worked examples

Symbols represent synthetic IDs. See [fixture data](fixtures.v1.json) and its [replay contract](source-map.md#fixture-replay).

| Example | Code | Angler | Expected SQL result |
|---|---|---|---|
| Strict threshold passes | K1/Z1 `32` | K1/Z1 `20` | 0. Equal branch, 2 meets Get=2. |
| Strict threshold fails | K1/Z1 `33` | K1/Z1 `20` | −1. Equal branch, 2 is below Get=3. |
| Ancestor requirement | K1 `32` | K1/Z1 `20` | 0. K1 equality with no required branch. |
| Descendant requirement | K1/Z1 `32` | K1 `20` | −1. A required Z1 needs Z1 on the other side. |
| Loose group pooling | K1 `22`, K2 `20`, both N1 | K2 `20` | 0. K2 supports N1 for the unmet K1 outer row. |
| Missing markings | Empty | K1 `20` | −1. Presence gate. |
| Stored negative verb | K1 `10` | K1 `20` | 0. Presence passes and no gate demands support. |

Fixture expectations describe the inspected SQL. Owner intent, deployed SQL parity, and the formal correctness proof in [#67](https://github.com/nulllogicone/OLI-it.Web/issues/67) remain open.
