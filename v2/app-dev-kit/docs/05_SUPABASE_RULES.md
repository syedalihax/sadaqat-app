# Supabase Rules

- Supabase CLI and Supabase MCP are installed and authenticated on this laptop. Use them. Never ask for keys; see `.github/copilot-instructions.md`.
- Inspect the current schema first (MCP/CLI) before writing migrations. The project may already contain old V1 tables. Do not drop or alter existing data without owner approval; prefer new additive migrations. If the old tables conflict with the new design, report it and ask ONE question.
- All schema changes live in `supabase/migrations/<timestamp>_<name>.sql`. Never edit an applied migration.
- Every table: RLS enabled, policies for authenticated users only, anonymous denied, `id uuid default gen_random_uuid()`, `created_at`, `updated_at`, `created_by default auth.uid()`, soft-delete columns (`deleted_at`, `deleted_by`) where deletion is allowed.
- Money columns: `numeric(14,2)` (rates may need more decimals); CHECK constraints (amount > 0, etc.).
- Calculated totals (delivery total, customer balance, cash balances, reports) come from database views/functions, not from Flutter.
- Operations that touch several tables (payment + custody, transfers) use one Postgres function (RPC) so they are atomic.
- Auth: email/password, public signup disabled. Users are created by the owner in the Supabase dashboard/CLI.
- Never put the service_role key in the app or in git. The app uses only the public anon key via `env.json`.
- After each migration: apply to the linked project, run a quick SQL check, and write the schema summary in `docs/DATABASE.md`.
- Seed data: only reference data (cash accounts: Business/Owner and Syed Ahmed; legacy rate-list prefill values, clearly editable; vehicles: Tractor 1, Tractor 2, Dumper). Never seed fake customers or fake transactions in the real project.
