# Biznify V2 — GitHub Copilot Handoff

## Purpose
Upgrade the existing stable Android application (V1) into Biznify V2. This is an evolution of the current project, not a greenfield rewrite.

**Read these files in order before changing code:**
1. `01_PRODUCT_CONTEXT.md`
2. `02_V1_BASELINE_AND_AUDIT.md`
3. `03_BUSINESS_WORKFLOWS.md`
4. `04_ACCOUNTING_AND_CASH_RULES.md`
5. `05_V2_FEATURE_REQUIREMENTS.md`
6. `06_DATA_MODEL_PROPOSAL.md`
7. `07_UI_IMPLEMENTATION_HANDOFF.md`
8. `08_ACCEPTANCE_TESTS.md`
9. `09_IMPLEMENTATION_SEQUENCE.md`

Then inspect the actual repository, especially `AGENTS.md`, `ARCHITECTURE.md`, `DATABASE.md`, `PRD.md`, `PRICING.md`, `TASKS.md`, `VERSIONING.md`, all Dart files and all Supabase migrations.


## Current source of truth
Read `BIZNIFY_V2_MASTER_SPEC.md` first. It consolidates the current V1 baseline, confirmed business rules, pending decisions, exclusions and implementation gates. The other numbered documents are supporting detail and historical planning; if they conflict with the master specification, use the master specification and ask the owner when a business decision is still pending.

## Non-negotiable instruction
Do not start implementation immediately. First audit the actual V1 codebase and produce:
- current feature inventory,
- current schema and applied migrations,
- existing navigation/screens,
- current tests and known defects,
- exact V2 gaps,
- additive migration plan,
- risk list and implementation sequence.

Show the audit and wait for Syed Ali's approval before making broad changes.

## UI source of truth
The Google Stitch ZIP is expected to contain the approved screen designs. Once the owner supplies/approves Stitch output, implement those screens faithfully. Do not invent a new generic dashboard or replace the approved layout with a generic AI-generated design. If a design cannot be implemented as shown, explain the exact limitation and propose the smallest alternative.

## Project facts
- App: Biznify / Hisaab Kitab (working product naming; confirm existing visible app branding before changing).
- Existing stack in V1 docs: Flutter/Dart, Android, Supabase Auth, PostgreSQL, `supabase_flutter`, Riverpod, GoRouter.
- Existing baseline release documented: Android `1.0.1+2`; Work Version 1.
- Business owner: Syed Muhammed.
- Equal-access users: Syed Muhammed, Syed Ahmed (driver/uncle), Syed Ali.
- Target: 3–10 authenticated users, all with the same business-data permissions.
- Currency: PKR, display `Rs.`. Dates: `DD/MM/YYYY`.
- User-facing guidance to owner: simple Roman Urdu. Source code, comments, docs and commits: English.
- The owner reports that Supabase CLI is installed and configured on their laptop. Use the CLI for Supabase-related work and the existing local configuration; do not ask the owner for the anon key. If CLI authentication or configuration is unavailable, report the exact issue without requesting the key.
