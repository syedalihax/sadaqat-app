# Decisions Log

Agents append here: `- YYYY-MM-DD: decision / assumption / conflict (reason)`.

## Progress
- [ ] R0-R1 Audit and gap report (existing app)
- [ ] Phase 0 Setup
- [ ] Phase 1 Foundation (Urdu RTL, theme, shell)
- [ ] Phase 2 Auth (email + Google)
- [ ] Phase 3 Database baseline
- [ ] Phase 4 Home and books
- [ ] Phase 5 Sales entries
- [ ] Phase 6 Customers, payments, bills
- [ ] Phase 7 Cash custody
- [ ] Phase 8 Purchases, diesel, expenses
- [ ] Phase 9 Rates, projects, settings, reports
- [ ] Phase 10 Polish and release

## Decisions and assumptions (pre-filled by the kit author)
- Stack: Flutter (Android), Supabase direct, Riverpod, go_router, Decimal, Phosphor icons, Urdu RTL.
- Receiver سید احمد -> driver cash account; سید محمد and سید علی -> owner cash account (assumption).
- General Book cash sales -> owner cash account (assumption).
- Syed Muhammed and Syed Ali have owner-level access; Syed Ahmed is driver-level (assumption from screen 25).
- Entry point for Projects & Deals (24) not drawn: add a row in More (screen 20) styled like the others.
- Report "income" shows billed totals until the owner defines it.
- Tank stock litres (screen 21): see business rules PENDING.

## Needs owner confirmation (agents add items here)
