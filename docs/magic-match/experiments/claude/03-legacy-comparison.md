# 3 · Legacy comparison

Written after the [concepts](02-concepts.md) were recorded.

## What I inspected

| Source | Status |
|---|---|
| Legacy Azure DevOps checkout at the pinned revision `21ea705f72a7b7f5080c27dd02b5ac3590e18d18` | Available locally. Read with `git show <rev>:<path>`. |
| `Anwendung/OLIWeb/Controls/AjaxWortraum/AjaxWortraumControl.ascx` (client script) | Read: `ToggleKnoten`, `ToggleZweig`, `ClearKnoten`, `ClearZweig`, `Edit`, `KnotenUpdate`, `ZweigUpdate`. |
| `AjaxWortraumControl.ascx.cs` | Read: option lists, `makeNetz`, `makeKnoten`, the Zweig rendering, `MakeWeiterKnoten`, `MakeWeiterZweig`, `Update*`, `Clear*`, `IsMarkierbar`, `OnPreRender`. |
| `Controls/Koerper/CodeKoerper.ascx.cs` lines 38–60 | Read: Code editability = signed in and own PostIt; ShortCuts mode replaces the tree. |
| Flip control (Angler), `AnglerLoecherSite`, domain `Code.cs`/`Angler.cs` | Not re-read; relied on the [persistence contract](../../persistence-contract.md) trace. |
| Running legacy site, browser capture | Not inspected. I did not see the rendered legacy UI, only its source. |
| Original Script and Dentler thesis (via oli-it.com links) | Not read in this experiment. My semantic understanding rests on the repository specification, which cites them. |

## How the legacy editor works

- **One expanding tree** rendered from the root Netz (`Netz.GetRoot()`), with server-generated HTML per level and AjaxPro calls on every click. A read-only viewer gets a grey panel and the same tree.
- **Navigation writes.** `MakeWeiterKnoten` marks the Knoten (if editable) and then returns its onward Netz. `MakeWeiterZweig` marks the Zweig with the last Knoten as anchor, then returns the onward Netz, else the onward Baum. Opening equals marking for the owner.
- **A Knoten that opens a Baum is never marked by itself.** `MakeWeiterKnoten` returns the Baum before reaching the marking code, and `makeKnoten` hides the marking dots for such Knoten.
- **Weights** are coloured dot images (`images/punkte/OLIs/<n>.gif`, `ILOs/<n>.gif`); clicking them opens a 5-row listbox with `3-3, 3-2, 2-2, 2-0, 1-0`. A click on an option saves immediately.
- **Clear** is a small "x" image. `ClearKnoten` removes every row sharing the Knoten, including branch rows.
- **Defaults** can be shown as four tiny dots next to each Knoten (`ShowVgb`).
- **Marked paths open automatically** on load: if a Knoten or Zweig is marked, its children are pre-rendered and expanded, so the saved profile is visible inside the tree.
- **Accessibility:** `javascript:` links, image-only weight indicators without text alternatives, an absolutely positioned listbox, `white-space:nowrap` rows and 20 px indentation per level. Not keyboard or screen-reader friendly by today's standards; no mobile consideration.

## Comparison

| Aspect | Legacy | Concept A (ledger + search) | Concept B (explorer) | Concept C (matrix) | Prototype |
|---|---|---|---|---|---|
| Read the saved profile | Inside the tree; auto-expanded marked paths | Complete grouped list | Scattered in tree | By role | Complete grouped list (A) |
| Navigation and saving | Coupled; opening saves | Decoupled | Decoupled | Decoupled | Decoupled; explicit Mark |
| Discover coordinates | Tree | Search only | Tree | Weak | Search and lazy tree (A + B) |
| Reused Baum / anchors | Implicit in the path you clicked | One search hit per anchor | Anchor is the path | Hidden | Search hit per anchor; tree carries anchor; ledger groups by anchor Knoten |
| Both weights | Two colour dots; listbox `3-3` etc. | Badge + meaning | Chip | Axes | Badge with both numbers, verb word and side-aware sentence (A + C) |
| Defaults | Copied on open; optional dots | Copied on Mark | Copied on Mark | n/a | Copied on Mark, stated in the status message |
| Edit weight | Click dot, click option (immediate) | Select + Save | Select + Save | Move between cells | Select + Save |
| Clear | `x` removes all rows of a Knoten | Per row | Per row | Per row | Per row, with confirmation |
| Unusual rows | Shown only if they match the lookup; first row wins | Shown with notes | Partially | Fall outside grid | Every row shown with notes; nothing normalized |
| Read-only visitors | Grey tree | Same list | Tree | Matrix | Same list + read-only explorer with counts |
| Accessibility / mobile | Poor | Good | Needs work | Good | Native controls, disclosure buttons with `aria-expanded`, one column on phones |

## Choice and justification

I kept my initial hybrid preference. The legacy tree carries real expressive power that must not be lost: it is the only way to see which Zweige are reachable from which anchor and to discover vocabulary you cannot name. The prototype keeps that as a read-only explorer that also overlays saved markings and counts. What it drops is accidental complexity: saving by navigation, image-only weights, clear-all-by-Knoten and first-row-wins lookups. The saved profile becomes a first-class list everyone can read without expanding anything, which also makes the public view meaningful.

Concept C's matrix is not built as a separate view. Its strongest idea, the meaning of the two numbers, is carried into every row and into the weight picker.
