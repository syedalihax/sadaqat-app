# Ready-to-use prompts (owner copies these into Copilot Chat, Agent mode)

## Prompt 1: First start (once)
```
Read AGENTS.md, .github/copilot-instructions.md and everything in docs/. Then look at design/DESIGN_INDEX.md, design/screenshots and design/html.
Do Phase 0 from docs/03_BUILD_PLAN.md completely and automatically. Do not ask me for permissions or keys. When Phase 0 is done, continue directly to Phase 1 (design system). Report to me in Roman Urdu only when Phase 1 is complete.
```

## Prompt 2: Fill the design index
```
Open every screenshot in design/screenshots (I attach them) and the matching HTML in design/html. Fill design/DESIGN_INDEX.md: for each screen write the name, what it does, which phase of docs/03_BUILD_PLAN.md it belongs to, and which screens it navigates to. Do not change anything else.
```

## Prompt 3: Build the next phase
```
Continue with the next phase of docs/03_BUILD_PLAN.md. Follow docs/04_AUTONOMOUS_LOOP.md. Match the Stitch designs exactly. Do not ask me anything until the phase is complete.
```

## Prompt 4: Fix a visual problem
```
Screen: <name>. I attach a screenshot of my phone and the design screenshot. Compare both, list every difference, fix all of them exactly like the design, verify with analyze/build, commit. Do not touch other screens.
```

## Prompt 5: Fix a bug
```
Bug: <describe in simple words>. Find the root cause yourself (read logs, code, database), fix it, add a test if it is logic, run the checks from docs/04_AUTONOMOUS_LOOP.md, commit. Report in Roman Urdu.
```

## Prompt 6: Agent keeps asking questions
```
Re-read .github/copilot-instructions.md. You are allowed to continue without asking. Make the best decision according to docs/, log it in docs/DECISIONS_LOG.md and continue.
```

## Prompt 7: Build APK
```
Build a release APK as described in docs/04_AUTONOMOUS_LOOP.md and tell me the exact file path.
```
