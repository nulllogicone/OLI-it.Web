# Magic Match persistence contract

Status: draft · Specification version 1 · 2026-11-28

This contract describes observed application and SQL behavior. The [source map](source-map.md) provides revision-pinned references. The [semantic specification](semantic-spec.md) describes the downstream pair predicate.

## Legacy editor request to database

1. The Code view binds its regular control to the current PostIt's Code. It sets editability from signed-in status and PostIt ownership. The Angler page binds the Flip control to its current Angler and sets editability from signed-in status at the page; the AJAX endpoints use the session-bound marker and editability. The marker ID does not travel in each marking call. This is a source trace, with no authorization audit or browser capture. [L3–L4](source-map.md#legacy)
2. JavaScript toggles a child container keyed by Knoten, or by concatenated Knoten and Zweig. Opening a markable item calls `MakeWeiterKnoten(k, "False")` or `MakeWeiterZweig(k, z, "False")` on the AjaxPro proxy, then refreshes the clicked row using `MakeKnoten` or `MakeZweig`. In read-only mode the proxy loads child HTML when needed. Closing the container is a browser-only action. These are logical RPC arguments obtained from the markup. [L3](source-map.md#legacy)
3. For a Knoten with `weiterBaumGuid`, the server returns that Baum with the Knoten as anchor before reaching the marking code. Otherwise it marks the Knoten if editable, then follows `weiterNetzGuid` if present. For a Zweig it marks the selected branch if editable and then prefers onward Netz over onward Baum. The latter retains the same Knoten anchor. A leaf can create a marking even when it returns no child markup. [L3](source-map.md#legacy)
4. Change of weights sends `UpdateKnoten(k, og)` or `UpdateZweig(k, z, og)`; `og` is the selected two-character value. The control uses the GUIDs embedded in the row's edit element ID. Clear sends `ClearKnoten(k)` or `ClearZweig(k, z)` and refreshes the row. The server parses the GUIDs, checks markability, then dispatches to the Code or Angler instance. [L3](source-map.md#legacy)
5. Both domain classes use the rules below. Their typed DataSets are filled by parent GUID from `oli.Ringe` or `oli.Löcher`. A `SqlCommandBuilder` attached to the adapter generates the insert, update and delete commands from the single-table SELECT. The domain changes the DataRow and calls the adapter's `Update`. None of these edits invokes the matcher. Generated SQL text and affected-row behavior were traced through source, without collecting a runtime SQL trace. [L5–L7](source-map.md#legacy)

| Operation | Selection and persisted values |
|---|---|
| Open/mark Knoten | If no row for this owner has Knoten K, add a new GUID key, owner GUID, K's Netz and K GUID. Leave Baum/Zweig SQL NULL. Set Code weights from `VgbOLIs/VgbGet` or Angler weights from `VgbILOs/VgbFit`. |
| Open/mark Zweig | If no row has both K and non-null Z, add a row with a new key, owner GUID, K's Netz and K GUID, and Z's owning Baum and Z GUID. Copy weights from K. The domain method receives K and Z separately. The supplied pair's reachability is not checked in this method. |
| Change Knoten weights | Modify first loaded row with K, including a branch row when it is first. Store the two parsed digits in `OLIs/Get` or `ILOs/Fit`. Missing selection causes no insert. The parser uses the first two characters and has no explicit enum validation at this boundary. |
| Change Zweig weights | Modify first row with K and Z. The code reads the typed `ZweigGuid` property directly in this path. Where a node-only row sharing K is encountered first, the generated getter raises `StrongTypingException` on database NULL before any update can reach that branch row. |
| Clear Knoten | Mark all rows sharing K for deletion, including branch rows. |
| Clear Zweig | Delete rows sharing K and Z. This path also reads the typed branch property directly. |

Knoten lookup for display and insertion suppression uses K alone. Branch lookup checks K, non-null Z and equality on Z. Coordinates and the displayed first row can therefore diverge when node-only, branch or duplicate rows coexist. The SELECT has no explicit ordering. See the questions about supported coexistence and deletion scope. [L5–L6](source-map.md#legacy)

## SQL objects and integrity

Every table below is in `oli`. GUID columns use `uniqueidentifier`; weights and Knoten defaults use non-null `int`. The keyed GUID columns on the individual tables below have `newid()` defaults. The marking editor supplies its own row IDs. Sources [SQL versions](source-map.md#sql-versions) and [M1](source-map.md#modern).

| Table | Key and relationship |
|---|---|
| Netz | PK `NetzGuid`. |
| Knoten | PK `KnotenGuid`; non-null `NetzGuid` references Netz. Nullable `weiterBaumGuid/weiterNetzGuid` are logical onward links. Stores four non-null `Vgb*` default values for editor insertion. |
| Baum | PK `BaumGuid`. |
| Zweig | PK `ZweigGuid`; non-null `BaumGuid` references Baum. Nullable onward links as on Knoten. |
| Code | PK `CodeGuid`; non-null `PostItGuid` references PostIt with cascade delete. `StammGuid` is non-null; the inspected DDL has no Code→Stamm FK. |
| Angler | PK `AnglerGuid`; non-null `StammGuid` references Stamm with cascade delete. |
| Ringe | PK `RingGuid`; non-null `CodeGuid` references Code with cascade delete. Non-null Netz/Knoten, nullable Baum/Zweig, non-null `OLIs/Get`. |
| Löcher | PK `LochGuid`; nullable `AnglerGuid` references Angler with cascade delete. Non-null Netz/Knoten, nullable Baum/Zweig, non-null `ILOs/Fit`. An unowned row does not enter a supplied Angler's comparison. |
| Spiegel | PK `(CodeGuid, AnglerGuid)`, two non-null cascading FKs. Nullable `status`, `zeit` (default `getdate()`), `gelesen`. Reconciliation inserts only the pair. |

The DDL uses `WITH NOCHECK ADD` then enables the owner FKs above. Knoten→Netz and Zweig→Baum use `WITH CHECK`. Ringe and Löcher have no vocabulary FKs, coordinate uniqueness, paired-NULL constraint, or weight range checks in this script. Nullable and mismatched branch fields are technically representable. The `check_Ringe` and `check_Löcher` views are diagnostic projections with left joins over branch rows. They do not enforce integrity. The KatWeb editor's blank input fallback is `20` for both sides and differs from an SQL column default. [L2, L9](source-map.md#legacy)

## Presets, recomputation and the modern app

- Legacy auto ShortCuts and explicit preset copy can supply Ringe independently of the expanding tree. Each copied string provides Netz/Knoten, adds the branch fields only when both exist, and maps `Verb/Attrib` to `OLIs/Get`. Rows are newly keyed. Explicit Code-wide or Angler-wide Fischen is separate from marking persistence. The queue wrapper submits the pair of dimensions, and the Azure Function calls `oli.fischen`. [L4, L7–L8](source-map.md#legacy)
- The modern Wortraum display reads cached vocabulary and renders an expanding browser. Its lazy request sends `type`, `guid` and `indentLevel` to `OnGetLoadNodeAsync`. It loads vocabulary without the legacy side effect of marking the item. Its initial traversal uses depth and path-local visited sets. [M2](source-map.md#modern)
- Modern PostIt creation routes through `PostItCreationService`. It copies the author's auto ShortCuts into `Code.Ringes` using the same paired branch rule and `Verb/Attrib` mapping, then saves the aggregate. Modern Angler Create/Edit persist profile metadata. The Angler page reads Spiegel for catches. Source search at the pinned modern base found no equivalent interactive Ringe/Löcher write handler or application call to `oli.fischen` or `oli.beissen`. This establishes the checkout scope only. [M3–M4](source-map.md#modern)
