# 4 · Prototype

## Where it lives

| Page | What it shows |
|---|---|
| `/postit/{id}` → tab **Markings (n)** | Every Code of the PostIt with its complete marking profile. The author gets edit controls; changes are posted to the Code page and return to the PostIt tab. |
| `/code/{id}` → section **Wortraum markings** | The canonical Code editor: profile, search and explorer. All Code mutations are handled here. |
| `/angler/{id}` → tab **Markings (n)** | The Angler profile (oli.Löcher), with the same panel. The owning Stamm gets edit controls. |
| `GET /markings/wortraum` | Public, read-only JSON for the lazy explorer. Never writes. |

Existing tabs, cards and default tab order are unchanged. The new tab can be opened directly with `#markings`.

## Code map

| File | Role |
|---|---|
| `OLI-it.Web/Services/Markings/MarkingService.cs` | Reads profiles; adds, updates and removes rows; ownership checks. |
| `OLI-it.Web/Services/Markings/WortraumGraph.cs` | Vocabulary graph from the existing Wortraum cache: anchor reachability, reused-Baum anchors, search. |
| `OLI-it.Web/Services/Markings/MarkingWeights.cs` | The five options, parsing and side-aware meanings. |
| `OLI-it.Web/Pages/Shared/_MarkingPanel.cshtml`, `MarkingPanel.cs` | Shared panel and POST handling used by all three pages. |
| `OLI-it.Web/Endpoints/MarkingEndpoints.cs`, `wwwroot/js/markings.js` | Read-only explorer endpoint and its progressive-enhancement script. |

## Rules implemented

**Visibility and ownership**
- Markings are rendered for everyone, including anonymous visitors.
- Code markings: only the logged-in author of the Code's PostIt (`Wurzeln.StammZust = 1`) may change them. Angler markings: only the Stamm with `Angler.StammGuid` may change them.
- Every POST re-checks ownership in the database from the authentication cookie's Stamm ID. Client-supplied owner IDs are never trusted; the route ID only selects which profile to check. Rows are loaded with both their own ID and the owner ID, so a row of another profile cannot be reached.
- Non-owners, including anonymous users with a valid antiforgery token, get HTTP 403. Requests without an antiforgery token get HTTP 400 (Razor Pages validation).
- `returnUrl` is honoured only for local URLs.

**Persistence**
- Add: inserts one row with a new GUID, the Knoten's Netz, the Knoten, and for a branch the Zweig and its owning Baum. Weights are a snapshot of the anchor Knoten's defaults (`VgbOLIs/VgbGet` or `VgbILOs/VgbFit`), as in legacy.
- A Zweig is accepted only when its Baum is reachable from the given anchor Knoten by the legacy navigation rule (Knoten → onward Baum; Zweig → onward Baum only if it has no onward Netz). On the test backup this rule holds for 2,953 of 2,964 Ring branch rows and 1,123 of 1,134 Loch branch rows; the remainder include known orphan rows.
- A Knoten that opens a Baum cannot be marked by itself, as in legacy (`MakeWeiterKnoten` returns the Baum first). Existing rows of that kind (324 Ringe, 81 Löcher in the backup) are shown with a neutral note.
- An add is skipped when the **exact** coordinate (same Knoten and same Zweig or both NULL) already exists. A node-only row and branch rows under the same Knoten may coexist, since the schema and 280 real Code profiles do so.
- Update and remove address one row by its own ID. Weights must be one of `33, 32, 22, 20, 10`; anything else is rejected without a write.
- The add runs in a serializable transaction around the existence check and insert.
- No write ever calls `oli.fischen` or `oli.beissen`. The panel tells users that catches change only after the next Fischen run.

**Presentation**
- Grouped by Netz, then anchor Knoten; node row first, branch rows as `Baum › Zweig` under their anchor.
- Each row shows a badge with both numbers (`3-2`), the verb word (Muss/Sollte/Nicht) and one sentence describing what the current matching SQL does with it, worded for the side (Code vs Angler).
- Stored values are never normalized. Rows get notes for: non-standard weight, duplicate coordinate, unknown or mismatched Knoten/Netz or Zweig/Baum, a half-filled branch, and a Zweig no longer reachable from its anchor. A weight select on a non-standard row shows the stored value first and cannot be saved unchanged.
- Empty profiles say that matching needs at least one marking on each side (presence gate).

**Accessibility and mobile**
- Everything except the explorer works without JavaScript: plain forms, PRG redirects and a server-side search.
- The explorer uses real `<button>` elements with `aria-expanded`, text labels for weights (`aria-label`, not colour only), visually hidden context on Mark/Remove buttons, `role="status"` messages and a confirmation for removal.
- On phones the row grid collapses to one column; the panel was checked at 390 px with no horizontal page scroll.

## Departures from legacy, and why

| Legacy | Prototype | Reason |
|---|---|---|
| Opening a Knoten/Zweig saves a marking (Q5) | Opening never saves; explicit Mark | Public browsing must be safe; owners should not create rows by exploring. |
| `ClearKnoten` deletes every row sharing the Knoten (fixture `clear-knoten-includes-branches`) | Remove deletes exactly one row | Makes the effect visible and reversible per row; the intended scope is open (Q7). |
| Node lookup by Knoten alone; a branch row hides node insertion; first loaded row is edited | Exact-coordinate lookup; edit by row ID | Avoids the `StrongTypingException` path and first-row ambiguity with duplicates and mixed rows. |
| Weight parser takes the first two characters without validation | Strict five-value validation | Server-side validation requirement. |
| Zweig reachability not checked in the domain method | Checked against the vocabulary graph | Prevents orphan coordinates from new writes. |
| Weight as two coloured images | Text badge, verb word and sentence | Accessibility, both weights explicit. |

## Semantics stated honestly in the UI

- `10` is labelled "stored as negative; current matching applies no exclusion (Q1)".
- `22` is described as needing group support, not "at least one success" (Q2).
- `33` is described as an exact-threshold requirement, not exclusivity (Q3).
- Node rows are not described as covering descendants (Q4).

## Known limitations

- Search matches German names only (`Knoten`, `Zweig`); English names are not indexed.
- The explorer starts at the root Netz only; it has no "reveal this marking in the tree" link yet.
- Vocabulary reachability uses the shared one-hour Wortraum cache; a vocabulary change becomes visible after cache expiry or restart.
- Several Codes on one PostIt are each shown as a separate panel; modern PostIt creation produces one Code.
- PostIt edit rights elsewhere in the app use "any connected Stamm" (`Wurzeln`), while marking edits use the author only, as the prompt requires. This difference is intentional and reported, not changed.
