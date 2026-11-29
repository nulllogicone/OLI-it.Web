# 2 · Independent concepts

Recorded before inspecting the legacy JavaScript tree or any other agent's work. This file is preserved unchanged as the initial proposal; the comparison and decision follow in [03](03-legacy-comparison.md) and [04](04-prototype.md).

Shared assumptions for all concepts: markings are shown to everyone; only the owner sees controls; every write is an explicit action; weights are chosen from the five legacy pairs; catches are not recomputed by editing.

---

## Concept A · Profile ledger with coordinate search

The saved markings are the main object. They appear as a grouped list (Netz › Knoten, with branch rows indented under their anchor Knoten). Each row shows the full path, a weight badge with both numbers and a one-line meaning. The owner adds markings through a search box that finds Knoten and Zweige by name and lists every anchor through which a Zweig can be reached.

```
Markings · Code of "Bike for sale"                       5 markings
┌──────────────────────────────────────────────────────────────────┐
│ Nachricht › Typ                                                   │
│   ● Angebot                       [32] Muss · Angler needs ≥2     │
│ Persönliches › Sprache                                            │
│   └ Sprache › Deutsch             [22] Sollte · group support     │
│   └ Sprache › Englisch            [20] Sollte · no demand         │
│ Lokalität Person › Wohnort                                         │
│   ● (node)                        [33] Muss · Angler needs 3      │
├──────────────────────────────────────────────────────────────────┤
│ Owner only: [ Search vocabulary: "deut"            ] [Search]     │
│   Deutsch  · Baum Sprache  · via Persönliches › Sprache   [Mark]  │
│   Deutsch  · Baum Sprache  · via Arbeit › Fremdsprache    [Mark]  │
└──────────────────────────────────────────────────────────────────┘
```

- **Journey (owner):** open PostIt → Markings tab → search "deut" → pick the hit whose anchor is right → Mark → row appears with the anchor's defaults → change weight in the row's dropdown → Save.
- **Journey (visitor):** open Angler → Markings tab → read grouped list with plain meanings; no controls.
- **Accessibility:** native table/list semantics, labelled selects, buttons, no custom widgets needed. Works without JavaScript.
- **Mobile:** one column; path wraps above the badge.
- **Scalability:** profiles are at most about 70 rows in real data; search scales to 2,000+ vocabulary items; reused Bäume show as several hits, one per anchor.
- **Weights:** one badge per row (`32`) plus verb word and side-aware threshold sentence.
- **Weakness:** search assumes you know a word. Discovery of what exists is poor.

## Concept B · Wortraum explorer with marking overlay

The vocabulary tree is the main object, as in the existing /Wortraum page, starting at the root Netz. Saved markings are overlaid: marked items carry their weight chip, and collapsed ancestors show how many markings are inside ("3 marked"). Expanding never writes. Owners get a small "Mark" button on every Knoten and reachable Zweig.

```
▾ OLI-it (root)
  ▾ Persönliches                                      2 marked inside
    ▸ Alter
    ▾ Sprache  [Mark]
      ▾ Baum Sprache
          Deutsch   [22 Sollte]  [Edit] [Remove]
          Englisch  [20 Sollte]  [Edit] [Remove]
          Französisch            [Mark]
  ▸ Nachricht                                         1 marked inside
```

- **Journey (owner):** expand Persönliches → Sprache → Deutsch → Mark.
- **Journey (visitor):** follow "marked inside" counts to see where the profile lives in the vocabulary.
- **Accessibility:** needs a WAI-ARIA tree or disclosure buttons with `aria-expanded`; must be fully keyboard operable.
- **Mobile:** deep indentation degrades below about 360 px; requires capped indentation.
- **Scalability:** lazy loading is mandatory; a marked Zweig under a reused Baum must be shown only under its anchor, otherwise the overlay lies.
- **Weakness:** the saved profile is scattered across a tall tree; reading "what does this Code say" needs many expansions. Counts on ancestors require the anchor computation per row.

## Concept C · Requirement matrix with plain-language summary

Markings are presented by their *role* rather than by location: a 2-D grid with what this side offers (verb) on one axis and what it demands from the other side (attribute) on the other. Each cell lists coordinates. A generated sentence summary explains the profile ("This Code strictly requires the Angler to mark Wohnort with 3 …"). Editing moves a coordinate between cells.

```
                  demands of other side →
                  0 (nothing)      2 (at least Sollte)   3 (Muss)
offers Muss (3)   —                Typ › Angebot          Wohnort
offers Sollte (2) Sprache›Englisch Sprache›Deutsch        —
offers Nicht (1)  —                —                       —
```

- **Journey (visitor):** read the strict column first: these are the hard conditions for a match.
- **Accessibility:** a real data table with row/column headers; sentence summary for screen readers.
- **Mobile:** the 3×3 grid collapses to five stacked lists, one per offered pair.
- **Scalability:** fine for 70 rows; empty cells show which combinations are unused.
- **Weights:** both weights are axes, which makes their independence very visible.
- **Weakness:** location context is secondary; reused Bäume and anchors are harder to see; unusual stored values (`00`, `-1-1`) fall outside the grid. Moving between cells is an unusual editing metaphor.

## Optional assistance (considered, not proposed for this prototype)

Natural-language entry ("needs to speak German") mapped to coordinates would need ranking, disambiguation between anchors and confirmation before writing. It belongs to the AI marking track (#65) and should reuse the same validated write contract. Not part of this prototype.

## Initial preference

A hybrid: **Concept A's ledger as the primary, complete and readable view for everyone**, with **Concept B's explorer as a secondary way to discover coordinates** and **Concept C's plain-language weight meanings** inside each row. The ledger answers "what does this profile say", the explorer answers "what else could I say", and both share one explicit write path.
