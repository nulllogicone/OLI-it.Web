# 1 · Understanding

Written before designing. Sources: the [semantic specification](../../semantic-spec.md), the [persistence contract](../../persistence-contract.md), the [source map](../../source-map.md), the [open questions](../../open-questions.md), [fixtures.v1.json](../../fixtures.v1.json), the EF model in `OLI-it.Web/Models/` and a read-only profile of the committed test backup `data/null.bak`, restored into a private LocalDB database.

## The model in one paragraph

A **Code** describes a PostIt. An **Angler** is a Stamm's receiving filter. Both are described by *markings* on coordinates of the shared vocabulary, the **Wortraum**. A coordinate is either a **Knoten** (node, which belongs to a **Netz**) or a **Zweig** (branch, which belongs to a **Baum**) *reached from an anchor Knoten*. Knoten and Zweige can link onward to another Netz or Baum, so the vocabulary is a graph, and a Baum can be reached from many places. A Code marking lives in `oli.Ringe` with `OLIs/Get`; an Angler marking lives in `oli.Löcher` with `ILOs/Fit`. The first number (verb) says what role the marking plays for its own side; the second number (attribute) is the threshold it demands from the opposite side at that coordinate.

## What the stored row really is

- A row stores Netz + Knoten, and optionally Baum + Zweig. A Zweig is stored together with its **anchor Knoten** (the last Knoten on the navigation path), not with its full route. The same Zweig under two different anchor Knoten is two different coordinates for matching, because the strict gate always demands equal Knoten.
- Node-only rows have SQL NULL in both branch fields. A row's *absence* differs from a row with attribute 0.
- New markings copy the anchor Knoten's `Vgb*` defaults once, even for a Zweig. Later vocabulary changes do not alter stored weights.

## What matching actually does (observed SQL, not intent)

`oli.beissen` succeeds when both sides have rows and every strict (verb 3) row finds an equal coordinate on the other side whose verb reaches the threshold, and every loose (verb 2, attribute ≥ 2) row finds support in its Netz (node row) or Baum (branch row) group. Verb 1 imposes nothing; a `10` row only fails to satisfy thresholds of 2 or 3. Strict branch requirements are not satisfied by node-only offerings, but node-only requirements accept any branch under the same Knoten. Nothing walks onward links. `oli.fischen` reconciles Spiegel for a scope; editors never call it.

## What this means for a user interface

1. **The coordinate needs its context.** A Zweig label alone ("Deutsch") is ambiguous. Every displayed marking needs Netz › Knoten and, for branches, Baum › Zweig, and the UI must make clear which anchor Knoten a branch belongs to.
2. **Two weights, one choice.** Only five pairs are offered: `33`, `32`, `22`, `20`, `10`. They are best presented as one choice with a plain-language meaning per side, while still showing both numbers.
3. **Meaning differs per side.** For a Code, `Get` is what the Angler must offer; for an Angler, `Fit` is what the Code must offer. Labels must be side-aware.
4. **`10` is honest only with a caveat.** The guide calls it negative; SQL does not exclude anything (Q1). The UI should say so instead of promising exclusion.
5. **Navigation must not write.** Legacy opened-and-marked in one gesture (Q5). An explicit "Mark" action is needed for public read-only browsing to be safe and meaningful.
6. **Saved changes do not change catches.** Spiegel only changes after Fischen. The UI should say so.

## Real data profile (test backup, read-only)

| Measure | Value |
|---|---|
| Ringe / Löcher | 9,542 / 2,905 |
| Netz / Knoten / Baum / Zweig | 105 / 500 / 269 / 1,725 |
| Rows per Code / Angler | max 66 / 38, average about 6 |
| Ring weights in use | `22` 5,245 · `20` 2,298 · `32` 1,604 · `33` 374 · `00` 16 · `10` 4 · `-1-1` 1 |
| Loch weights in use | `22` 1,618 · `20` 640 · `32` 589 · `33` 57 · `10` 1 |
| Knoten default pairs | `20`/`20` most common; all defaults are among the five offered values |
| Node-only vs branch Ringe | 6,579 vs 2,963; no half-NULL branch pairs |
| Duplicate exact coordinates | 67 Code groups, 1 Angler group |
| Node and branch rows under the same Knoten | 280 Code groups, 67 Angler groups |
| Orphan or mismatched coordinates | 1 Ring Knoten, 1 Ring Zweig/Baum, 4 Loch Knoten, 4 Loch Zweig/Baum |
| Löcher without Angler | 4 (never shown on any Angler page) |
| Most reused Baum | "1er", reached from 50 Knoten/Zweige; 60+ Bäume reached from 2 or more places |

**Consequences:** a profile is short enough to list completely (no pagination needed). Unusual values (`00`, `-1-1`), duplicates, coexisting node and branch rows and orphans really exist and must be shown, not hidden or normalized. Reuse is the normal case, so anchor context matters in every view.
