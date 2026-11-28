# Magic Match source map and verification

Status: reviewed against source and synthetic SQL fixtures · Specification version 1 · 2026-11-28

Discovery for [#63](https://github.com/nulllogicone/OLI-it.Web/issues/63), part of [#62](https://github.com/nulllogicone/OLI-it.Web/issues/62).

## Revision pins

| Source | Revision | Scope |
|---|---|---|
| Legacy Azure DevOps OLI-it | `21ea705f72a7b7f5080c27dd02b5ac3590e18d18` | Tracked OliWeb, OliEngine, KatWeb default entry, historical domain documents, SQL snapshots and the queue consumer. Read sources at this revision. Local changes in two legacy environment configuration files were outside the trace. |
| Modern GitHub OLI-it.Web | [`9a27ccb1a88a152fc300d8c1083dd6eb50c71d46`](https://github.com/nulllogicone/OLI-it.Web/tree/9a27ccb1a88a152fc300d8c1083dd6eb50c71d46) | Base of `63-match-spec` from `origin/main`. The base includes individual procedure definitions and EF mappings. |

Paths and line ranges below are relative to the indicated checkout. For legacy sources, run `git show <revision>:<path>` from the legacy checkout with the pinned revision. Search by symbol for nearby context. The legacy inventory refers to local source paths and summarizes their behavior.

## Legacy

| Ref | Trace locations |
|---|---|
| L1 · Intent and terminology | `NKBZ.md:1–5` and `SAPCT.md:3–13` are top-level outlines. `Unternehmung/Dokumentation/OliDoc/Markierung/markierung.htm:14–30` describes Code coordinates and verb/attribute. `Semantik.htm:14–20,34–41` in the same directory describes navigation and points to `Unternehmung/Webanwendungen/DocOli/wortraum.htm`, which gives the sender, content, receiver and feedback vocabulary. `zweikampf.htm:15–16` points to the historical comparison illustration. `Unternehmung/Referenz/OliRef/OliWeb/wortraum.htm:24–36` lists the Wortraum controls. |
| L2 · Logic and defaults | `Unternehmung/Dokumentation/OliDoc/Markierung/logik.htm:14–55` gives five marks and elaborates strict, loose, indifferent and negative intent. `Anwendung/KatWeb/Controls/Wortraum/KnotenControl.ascx.cs:315–324` supplies the blank-edit defaults. |
| L3 · Browser and AJAX | Under `Anwendung/OLIWeb/Controls/AjaxWortraum/`, `AjaxWortraumControl.ascx:18–120` and `AjaxWortraumControlFlip.ascx:18–120` implement open, clear and update. `AjaxWortraumControl.ascx.cs:59–119,150–185,196–268,296–386,402–481,501–574,608–775` covers registration, session values, options, rendering and handler dispatch. The parallel `AjaxWortraumControlFlip.ascx.cs:59–116,147–181,621–788` implements the Angler path. `Entwicklung/OliEngine/OliMiddleTier/OLIx/Netz.cs:49–68` locates the root. |
| L4 · Host pages | `Anwendung/OLIWeb/Controls/Koerper/CodeKoerper.ascx:4–20` embeds the Code editor. Its code-behind at lines 38–60 binds the marker and editability, and lines 135–182 and 220–245 cover explicit preset copy and Fischen. `Anwendung/OLIWeb/Sites/AnglerLoecherSite.aspx:5–28` embeds the Flip editor. Its code-behind at lines 24–42 and 63–70 binds the marker and invokes Angler-wide Fischen. |
| L5 · Mutations | `Entwicklung/OliEngine/OliMiddleTier/OLIs/Code.cs:111–278` and `Angler.cs:398–536` in the same directory contain display lookup, create, update and clear. Both branch mutation paths read an unguarded nullable property. `Entwicklung/OliEngine/DataSetTypes/CodeDataSet.Designer.cs:1107–1118` and `AnglerDataSet.Designer.cs:1111–1122` show the generated getter raising `StrongTypingException` on database NULL. |
| L6 · SQL adapters and RDF | `Entwicklung/OliEngine/OliDataAccess/Code.cs:21–76,148–230` and `Angler.cs:23–90,178–260` in the same directory show per-parent SELECT, generated writes, RDF coordinate extraction and weight mapping. |
| L7 · Match call sites | `Anwendung/OLIWeb/Controls/Wortraum/ZweiKampf.aspx.cs:190–231` contains pair and scoped commands. `Entwicklung/OliEngine/OliDataAccess/Functions/Fischer.cs:28–69,78–139` reads the `beissen` return value and dispatches Fischen. `AzureStorage.cs:28–52` in the same directory constructs the queue payload. `Azure/FunctionAppFischen/FunctionAppFischen/Fischen.cs:21–77,108–119` consumes it and calls the procedure. Source paths establish possible call paths. Deployment configuration and queue processing were outside scope. |
| L8 · Preset copies | `Entwicklung/OliEngine/OliMiddleTier/OLIs/Stamm.cs:505–533` maps `Strings` to Ringe. `PostIt.cs:470–487,552–573` in the same directory invokes it for automatic ShortCuts. |
| L9 · DDL and consumers | `Daten/SQL-Scripte/null/create null db from netdiscounter _ original.sql` defines Angler at 25–37, Baum at 45–59, Code at 67–79, Knoten at 183–203, Löcher at 211–224, Netz at 253–268, Ringe at 401–414, Spiegel at 460–471, and Zweig at 641–655. `AnglerPostIt` at 1006–1011 joins Spiegel to Code and PostIt metadata. Coordinate inspection views are at 1067–1092 and relevant FK clauses at 1195–1205, 1225–1234, 1260–1282 and 1323–1326. |

## Modern

The line references below use the modern base revision above.

| Ref | Trace locations |
|---|---|
| M1 · EF schema | `OLI-it.Web/Data/OliItDbContext.cs:135–154,181–200,244–264,497–548,583–605,909–924,976–1003,1428–1455` maps the core tables. See corresponding entities under `OLI-it.Web/Models/`. |
| M2 · Vocabulary read | `OLI-it.Web/Pages/Wortraum.cshtml:112–170,275–311` toggles and lazy-loads nodes. `Wortraum.cshtml.cs:15–121,131–290` loads cache entities and expands onward links. `OLI-it.Web/Services/WortraumCacheService.cs:45–100` supplies dictionary reads. |
| M3 · Marking writes and profile metadata | `OLI-it.Web/Pages/PostIt/Create.cshtml.cs:22–50` calls `OLI-it.Web/Services/PostItCreationService.cs:18–57,60–84`. `OLI-it.Web/Pages/Angler/Create.cshtml.cs:22–46` and `Edit.cshtml.cs:27–47` in the same directory create or edit profile metadata. |
| M4 · Catch reads | `OLI-it.Web/Pages/Angler/Index.cshtml.cs:32–63` and `OLI-it.Web/Pages/PostIt/Index.cshtml.cs:68–105` consume Spiegel. Search application C# for `Ringes`, `Löchers`, `Spiegels`, `fischen` and `beissen` to reproduce the modern coverage check. Candidate SQL in `OLI-it.Web.Tests/TestData/StoredProcedures/` is a separate comparison implementation. |
| M5 · Prior summary | `docs/065-magic-match-logic.md` provides project context. The procedure text controls the exact baseline in this specification. |

## SQL versions

| Snapshot | `beissen` | `fischen` |
|---|---|---|
| Legacy `Daten/SQL-Scripte/OLIs/3 Functions & Procedures/CreateStoredProcedures.sql` | 28–261 | 293–447 |
| Legacy `Daten/SQL-Scripte/null/create null db from netdiscounter _ original.sql` | 1335–1562 | 1570–1713 |
| Modern procedure scripts | [`docs/sql/beissen.sql`](../sql/beissen.sql), 10–235 | [`docs/sql/fischen.sql`](../sql/fischen.sql), 10–153 |

Both legacy bodies match their corresponding modern checked-in definitions after removing comments and whitespace and excluding the procedure declaration up to its name. The comparison included parameter defaults. Reproduce by extracting from each matching `CREATE/ALTER PROCEDURE` declaration through the next standalone `GO` or EOF and applying the same normalization. The source symbols are `fischen` and `beissen`. The issue's English names Fission and Bison are used as working labels. The dedicated LocalDB `schema.sql` export is absent from the pinned main base. This trace uses archived DDL, modern EF mappings and versioned procedure definitions.

## Fixture replay

[fixtures.v1.json](fixtures.v1.json) uses symbolic GUIDs. The coordinate order and both weight orders are declared beside the data. A marking is `[coordinateKey, verb, attribute]`. Lists describe markings for one pair in `pairCases` and per owner in `reconciliationCases`. In reconciliation arguments, `*` represents the all-zero GUID and `null` is SQL NULL. The topology supplies context for the examples. The matcher fixtures operate on the flattened coordinate rows.

From the modern worktree, run `pwsh -NoProfile -File docs/magic-match/replay-fixtures.ps1` with `sqlcmd` and local SQL Server LocalDB available. The script loads the versioned SQL, remaps the procedure and table names to session-local temporary objects, and asserts both the pair return codes and exact Spiegel membership and retained metadata. The application database and production systems are outside the replay. The five `persistenceCases` describe expected application behavior derived from the source trace and need UI/adapter round-trip execution under #66.

2026-11-28 replay result: **19 pair cases and 4 reconciliation cases passed** on LocalDB. This verifies the recorded cases for the archived SQL body in isolation. It does not measure coverage of all data states, establish production parity, or constitute a proof.

## Downstream readiness

| Issue | Evidence available | Remaining acceptance work |
|---|---|---|
| [#64](https://github.com/nulllogicone/OLI-it.Web/issues/64) · Human UX | Editor operations, persisted coordinates and five source-traced interaction examples | Compare worktrees and preview UX. Confirm the navigation/marking coupling and clear rules with the architect. |
| [#65](https://github.com/nulllogicone/OLI-it.Web/issues/65) · AI marking | Coordinate and weight shape, grouping behavior, defaults and boundary cases | Establish intended validation for weights, mismatched coordinates and duplicate rows before settling an external write contract. |
| [#66](https://github.com/nulllogicone/OLI-it.Web/issues/66) · Persistence | Exact SQL tables, constraints and adapter/EF paths | Capture generated statement behavior, exercise UI and database round trips, and verify transactional behavior against isolated supported schema. |
| [#67](https://github.com/nulllogicone/OLI-it.Web/issues/67) · Verification | Version comparison, six directional gate descriptions, SQL replay and counterexamples | Confirm intended semantics, implement independent reference behavior, run bounded and differential tests, and discharge proof obligations. |
