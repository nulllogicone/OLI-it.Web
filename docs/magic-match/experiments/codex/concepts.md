# Independent concepts

Status: initial proposal, 2026-11-29

Baseline `a8fe22c3c23225cee27ab73abbfb0784bb85330d`. Recorded before inspecting legacy UI source.

## Saved markings and a vocabulary picker

    Wortraum markings
    Netz / Knoten / Baum / Zweig     OLIs 3   Get 2
                                     [Save weights] [Remove]
    Add a marking
    [Netz] [Knoten] [Branch, optional] [Weights] [Add]

A visitor starts with saved coordinates and both numbers. An owner selects a Netz, an anchor Knoten and optionally a reachable Zweig, then reviews the inherited weights before adding. Standard labels and selects support keyboard navigation. On mobile the controls stack. Loading choices by parent bounds the vocabulary rendered on one page.

## Browse the vocabulary in place

    Netz > Knoten > Baum
    [Open branch]     [Mark]
    Saved here        ILOs 2   Fit 0

A visitor follows links from the saved coordinates to explore neighboring vocabulary. An owner opens successive groups and marks a selected item explicitly. A breadcrumb and ordinary links preserve focus order and fit narrow screens when wrapped. Fetch one group per step and retain the anchor across reused Bäume.

## Search for a concept, then disambiguate

    Search [river          ]
    River · Netz A / Knoten X       [Select]
    River · Netz B / Knoten Y       [Select]
    Confirm anchor and both weights [Add]

An owner searches a term and confirms the coordinate and weights before saving. Visitors can search saved markings by label. Result summaries carry the full stored coordinate for reused trees. A labeled search box and paged results work on keyboards and on small screens. Index vocabulary labels, paginate results and expose each valid anchor as its own selection. Natural-language suggestions could point to these same candidates if ambiguity remains visible.

## Semantics to preserve

Code markings describe a PostIt. Angler markings describe the receiving profile. Each row stores a Netz and anchor Knoten, plus an optional owning Baum and Zweig. Linked Bäume retain the anchor. Linked Netze introduce new Knoten anchors. Matching checks stored identities and both directions of the weight requirements. A saved threshold of zero differs from an absent row. The SQL has presence, strict threshold, and loose group gates. Weight pair 10 carries the historical negative verb but the archived SQL has no explicit veto gate.
