# UI Implementation Handoff — Stitch Is the Design Source

## Workflow
1. Owner uses the separate Google Stitch handoff pack to generate screen designs.
2. Owner reviews and approves the designs.
3. Export/download Stitch design output and provide it to Copilot in the repository.
4. Copilot maps each approved screen to existing Flutter routes/widgets.
5. Implement the design without replacing its layout with generic AI-generated cards or default Material templates.
6. If design assets, fonts, dimensions or interactions are missing, ask before inventing.

## Required UI quality
- Consistent spacing and typography.
- Clear hierarchy, compact but readable financial tables.
- Strong contrast and large touch targets.
- No decorative gradients, excessive glassmorphism, random blobs, emoji icons or gratuitous charts.
- Avoid generic AI dashboard: no meaningless KPI tiles, fake charts, arbitrary sidebars, or repeated rounded cards.
- Use real business labels and real workflows.
- Do not show fake customer names, fake balances or sample financial values in production UI.
- Empty states should explain the next action.
- Error states must be recoverable and concise.
- Show loading state without blank/gray screen.
- Confirm destructive/financial corrections.
- Keep keyboard entry minimal with dropdowns, chips and sensible defaults.

## Screen set to design and implement
1. Login
2. Home/dashboard
3. Customers list/search
4. Customer detail / complete ledger
5. Add/edit customer
6. Add delivery (step-based)
7. Delivery detail/edit
8. Receive payment (default oldest allocation + manual delivery selection)
9. Cash custody overview
10. Cash transaction / handover
11. Purchases
12. Diesel bulk purchase
13. Expenses
14. Projects list
15. Project detail / income-expense breakdown
16. Reports
17. Rate list / measurement units
18. PDF bill preview/share
19. CSV backup/export
20. User/profile/settings

Do not implement all screens in one giant change. Follow `09_IMPLEMENTATION_SEQUENCE.md`.
