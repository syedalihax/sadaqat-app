# AGENTS.md: Rules for all AI agents (Copilot, Antigravity, AI Studio, any other)

This file is the shared rulebook. Read it, then PRD.md, ARCHITECTURE.md, DATABASE.md and TASKS.md before doing any work.
Also read `VERSIONING.md`: all work through the existing APK release is Work Version 1. Assign each new task the next sequential work version, update the version history, and prefix its commit message with `Version N:`.

## Project in one paragraph
Android app (Flutter + Supabase) for a family construction-material supply business. It replaces paper notebooks and registers: record each delivery once, then show the customer account, totals, balance and bill automatically. Users (father and uncle) are not tech-savvy. The app handles real money, so correctness matters more than speed.

## Talking to the owner
- The owner does not understand English well. Explain things to him in simple Roman Urdu: short sentences, no jargon.
- Code, comments, commit messages and these docs stay in English.

## 1. Scope (most important)
- Do ONLY the task you were given. Do not touch, refactor, rename, reformat or "improve" anything else.
- If you notice another problem, report it in your reply. Do not fix it unless asked.
- Do not add libraries, services or features that are not in ARCHITECTURE.md or the task.
- For any task bigger than a small fix: write a short plan first and wait for the owner's approval.

## 2. Never delete
- NEVER delete files, folders, tables, columns, rows or data on your own. Wait until the owner explicitly says so.
- Never run destructive commands (`rm -rf`, `git reset --hard`, `git clean`, `supabase db reset`, dropping tables).
- Never run `supabase db push` or change the remote database without the owner's approval.
- In the app, "delete" is a soft delete (`deleted_at`).

## 3. Definition of done (no buggy project)
A feature is done only when it WORKS, not when it compiles. Passing build or lint is not enough.
1. `flutter analyze` has no errors or warnings.
2. `flutter test` passes.
3. Run the app (emulator or device) and USE the feature like a real user: normal flow, empty data, very large numbers, wrong input, no internet.
4. If you find a bug, fix it and test again. Repeat until the feature is bug-free.
5. Report honestly what you tested and how. Never claim you tested something you did not run. If you could not run the app, say so clearly.
6. Money logic (totals, balances, bills) must have unit tests.

## 4. Money
- Never use `double` for money. Use the `decimal` package.
- Do not calculate `total` or balances in the app. They come from the database (`deliveries.total`, view `customer_balances`).

## 5. Security
- Never put `service_role` key, database password, access tokens or any secret in code, docs or git.
- Only the public `anon` key is allowed in the app. Keys come from `--dart-define` or a `.env` file that is in `.gitignore`.
- Every new table needs Row Level Security.

## 6. Git and teamwork (several agents work on this repo)
- Before starting: run `git status`. If there are uncommitted changes you did not make, stop and tell the owner.
- Commit before and after each task with a clear message so changes can be reverted.
- Work on one task at a time. Pick it from TASKS.md.
- After finishing, update TASKS.md (what was done, what is next, known bugs).
- Never overwrite or undo another agent's work.
- Database changes only through new migration files in `supabase/migrations/`. Never edit an applied migration. Update DATABASE.md.

## 7. Code style
- Follow the folder structure in ARCHITECTURE.md.
- Keep it simple and readable. Small widgets, small functions.
- Every network call must handle errors and show a simple message. Show loading states.
- Big buttons, big text, minimum typing.
