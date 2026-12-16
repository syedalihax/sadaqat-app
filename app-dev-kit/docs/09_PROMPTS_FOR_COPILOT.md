# Ready-to-use prompts (owner pastes into Copilot Chat, Agent mode)

## Prompt A: Fix the existing app (use this first)
```
Read AGENTS.md, .github/copilot-instructions.md and everything in docs/ and design/. The app in this folder was built from an older wrong brief. Follow docs/08_FIX_EXISTING_APP.md step by step: R0 (ask me only the one allowed question), R1 gap report, R2 foundation, then continue through docs/05_BUILD_PLAN.md. Match the Stitch designs exactly, Urdu RTL, Google login included. Do not ask me for permissions, keys or testing in the middle. Report to me in Roman Urdu after R1 and then after each phase.
```

## Prompt B: Fresh build (only if there is no app yet)
```
Read AGENTS.md, .github/copilot-instructions.md and everything in docs/ and design/. Do Phase 0 and Phase 1 of docs/05_BUILD_PLAN.md completely and automatically, then continue phase by phase. Match the designs exactly in Urdu RTL. Do not ask me for permissions or keys. Report in Roman Urdu after each phase.
```

## Prompt C: Next phase
```
Continue with the next phase of docs/05_BUILD_PLAN.md following docs/06_AUTONOMOUS_LOOP.md. Match the designs exactly. Do not ask me anything until the phase is complete.
```

## Prompt D: Visual problem on one screen
```
Screen: <number and name>. I attach my phone screenshot and the design screenshot. Compare both, list every difference (text, colors, spacing, radius, shadows, icons, order, RTL), fix all of them exactly like the design HTML, verify with analyze/build, commit. Do not touch other screens.
```

## Prompt E: Bug
```
Bug: <simple words>. Find the root cause yourself (logs, code, database), fix it, add a test if it is logic, run the checks from docs/06_AUTONOMOUS_LOOP.md, commit, report in Roman Urdu.
```

## Prompt F: Agent keeps asking questions
```
Re-read .github/copilot-instructions.md. You may continue without asking. Decide according to docs/, log it in docs/DECISIONS_LOG.md and continue.
```

## Prompt G: Google login help
```
Prepare the exact Google Cloud and Supabase steps for Google sign-in in Roman Urdu with my real package name and SHA-1 (run signingReport yourself). Implement everything in the app that does not need my console work, then tell me only what I must click.
```

## Prompt H: Release APK
```
Build a release APK as described in docs/06_AUTONOMOUS_LOOP.md and tell me the exact file path.
```
