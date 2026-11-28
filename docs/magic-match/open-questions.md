# Questions for the original architect

Status: open · Specification version 1 · 2026-11-28

The [semantic specification](semantic-spec.md) records observed behavior. Issue [#63](https://github.com/nulllogicone/OLI-it.Web/issues/63) tracks confirmation with the architect.

| ID | Question | Evidence and why it matters |
|---|---|---|
| Q1 | Is `10` intended to exclude an opposite marking? What exactly triggers the documented `1–1` exception, and on which coordinate scope? | The historical guide describes negation and an exception. The inspected SQL implements lower-bound comparisons without a negative gate. The answer changes acceptance outcomes. |
| Q2 | For `22`, should one success cover a Netz/Baum group, each required group, or the entire set? Can a `20` at a different Knoten/Zweig supply the evidence? | The SQL projects groups using any supported verb-2 marking, including `20`. The historical prose only says at least one. |
| Q3 | Does `33` express exact opposite weight, exclusivity within a group, or both? What defines a group when a Baum is reused? | SQL uses the caller's threshold and existence, with no cardinality rule or full path. |
| Q4 | Is a node marking meant to cover only its local Zweige or also onward Netz/Baum descendants? Is inheritance expected in either direction? | Strict SQL wildcards only an omitted Zweig of the requiring row and always requires the same Knoten. Loose grouping is a separate behavior. |
| Q5 | Is opening a Knoten or Zweig intended to save a marking? Should navigating via a Zweig save an intermediate branch, and why should opening a Knoten that links to a Baum behave differently? | Legacy MakeWeiter methods combine navigation and writes with different timing and link precedence. |
| Q6 | Are defaults a snapshot of the anchor Knoten, even for a reused Baum, or should copied defaults ever track a vocabulary change or deeper branch? | The editor copies the current Knoten ints once. No weight propagation occurs during matching. |
| Q7 | Are both branch and node-only marks valid under the same Knoten? When clearing K, do you expect it to remove every branch under K? What is the duplicate-coordinate rule for imports and presets? | The schema allows coexistence and duplicates. Node lookup/edit matches K alone and clear removes all rows sharing K. |
| Q8 | Should an empty Code or Angler always fail? Should populated but disjoint `20` marks succeed? | The SQL presence gates require rows on both sides. Disjoint optional rows need no witness. |
| Q9 | When should a changed marking become visible through Spiegel? Should recomputation preserve read/status metadata when a catch disappears and later reappears? | Legacy edits persist before explicit Fischen. A failed pair is deleted and a later passing pair is reinserted with default metadata. |
| Q10 | Are inconsistent branch GUID pairs or orphan coordinates a supported import state, a migration artifact, or invalid input? Should NULL in a projected Baum ever count as support? | The DDL permits these tuples. SQL three-valued logic can allow an unmatched required group to pass. |
| Q11 | Which revision or environment should define production parity if its routine behavior differs from the archived scripts or LocalDB? Are Fission/Bison labels intended to denote these exact procedures? | The discovery pins source artifacts. Deployed SQL and configuration were outside scope. |

These questions do not block documenting the observed contract. Resolving them is needed before treating it as a statement of intended behavior for downstream implementation or proving correctness.
