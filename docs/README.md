# OLI-it.Web — Documentation Index

Last updated: 2026-05-20

## How to use these docs

- Each file has a `Status` header: **draft → reviewed → final**.
- IDs cross-link files: `UC-001`, `ENT-User`, `ADR-0001`.
- Refine incrementally; record every decision in `070-decisions/`.
- Park unresolved items in `990-open-questions.md`.
- **German→English mapping:** See [020-data-model.md](020-data-model.md) for database entity names.
- **Delivery note:** broad page-content localization rollout is currently deferred until core feature parity progresses further.

## Infrastructure Deployment Notes

- Infra template: `infra/main.bicep`
- Test parameters: `infra/main.test.bicepparam`
- Production parameters: `infra/main.prod.bicepparam`
- The legacy `infra/main.bicepparam` file is no longer used.
- CI workflow `.github/workflows/infra-main-bicep.yml` has split jobs:
	- test deployment job (`environment: test` or `push` to `main`)
	- production deployment job (`environment: production`) with GitHub Environment approval gate.
- First deployment to an empty resource group can be run as test first; production-specific settings are applied only by production deployment.

## Files

Live application exploration: [Live experience journey](live-experience/README.md) records side-by-side test-slot walkthroughs, evidence and research references. Initial access baseline: 2026-10-03; feature parity remains unverified.

Cross-repository context: [Semantic API consistency review (2026-10-19)](review/2026-10-19-semantic-api-consistency.md) places nulllogicone.net in the legacy modernization journey and distinguishes entity routes from Ontop coverage. The [three-repository landscape review (2026-11-24)](review/2026-11-24-three-repo-landscape.md) assesses legacy OLI-it, OLI-it.Web and nulllogicone.net together: shared-schema risks, cut-over and order of work.

| File | Purpose | Status |
|------|---------|--------|

| [000-motivation.md](000-motivation.md) | Why OLI-it.Web is being built, core drivers | draft |
| [001-vision.md](001-vision.md) | Product intent, goals, success criteria | draft |
| [010-domain-entities.md](010-domain-entities.md) | Business entities, relationships, rules (with German mapping) | draft |
| [020-data-model.md](020-data-model.md) | Existing database schema and German→English entity mapping | draft |
| [030-use-cases.md](030-use-cases.md) | User stories and acceptance criteria | draft |
| [040-ui-ia.md](040-ui-ia.md) | Information architecture, screens, navigation | draft |
| [050-ui-wireframes.md](050-ui-wireframes.md) | Low-fidelity wireframes and interaction notes | stub |
| [060-architecture.md](060-architecture.md) | Technical architecture, Database-First approach | draft |
| [065-magic-match-logic.md](065-magic-match-logic.md) | SQL matchmaking behavior (`fischen`/`beissen`) | draft |
| [magic-match/semantic-spec.md](magic-match/semantic-spec.md) | Revision-pinned Wortraum semantics, marking persistence and synthetic replay ([#63](https://github.com/nulllogicone/OLI-it.Web/issues/63)) | draft |
| [070-decisions/](070-decisions/) | Architecture Decision Records (ADRs) | draft |
| [080-backlog.md](080-backlog.md) | Prioritized MVP slices | stub |
| [990-open-questions.md](990-open-questions.md) | Unresolved items parking lot | draft |
| [review/](review/) | Point-in-time reviews; [2026-10-10 Claude fresh look](review/2026-10-10-claude-fresh-look.md) covers code, docs vs implementation, legacy parity and agent collaboration | draft |


