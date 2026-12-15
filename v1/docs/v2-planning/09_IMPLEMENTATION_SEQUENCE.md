# V2 Implementation Sequence

## Phase 0 — Audit and approval (mandatory)
- Run `git status`.
- Inspect full source and all migrations.
- Create `V1_AUDIT_REPORT.md`.
- Compare actual implementation with these requirements.
- Identify unresolved details and propose additive migrations.
- Wait for owner approval.

## Phase 1 — Foundation and access
- Confirm 3–10 user support.
- Give all authenticated business users equal business permissions.
- Keep per-user login, `created_by`, RLS and logged-out denial.
- Regression test all V1 features.

## Phase 2 — Customer payment allocation
- Design allocation model.
- Add transactional database function/constraints.
- Implement oldest-outstanding default.
- Implement manual delivery selection.
- Add tests for partial/split/unallocated payments.
- Keep combined customer balance authoritative.

## Phase 3 — Cash custody
- Use exactly two confirmed custody accounts: Business/Owner and Syed Ahmed. Do not add Syed Ali or Syed Muhammed as separate cash custodians.
- Implement customer cash receipt link.
- Implement cash advances, handovers and expense payouts.
- Add reconciliation reports and tests.

## Phase 4 — Purchases and expenses
- Material purchases with immediate payment.
- Diesel bulk purchases and optional savings calculation.
- Expense categories/custom description.
- No supplier payable, stock count or fuel consumption module.

## Phase 5 — Projects and services
- Project/deal management.
- Contract/per-load/hourly deal types.
- Income and direct costs linked without duplication.
- Combined demolition & excavation category.
- Land leveling hours and manual amount.

## Phase 6 — UI from approved Stitch designs
- Implement approved screens one at a time.
- Preserve existing app navigation where it makes sense.
- No generic redesign without approval.
- Compare screenshots against approved Stitch output.

## Phase 7 — Reports, backup and real-device QA
- Customer outstanding, cash custody, purchases/expenses, project P&L, vehicle/driver reports.
- CSV export includes all new tables and sensitive-data warning.
- Verify restore/recovery and offline sync.
- Family real-user testing on actual Android devices.

## Work versioning
V1 docs say Work Version 1 ends at commit `1059a2a`; next task is Work Version 2. Follow actual `VERSIONING.md` in repository and update it after each task. Do not assume app semantic version must jump to 2.0.0 without owner approval.
