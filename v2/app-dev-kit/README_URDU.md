# Setup guide (Roman Urdu)

Ye kit naye project ka shuruaati folder hai. Is mein Copilot ke liye saare rules aur plan hain. Aap ko niche ke qadam ek baar karne hain.

## Qadam 1: Folder tayyar karein
1. Is zip ko extract karein aur folder ko `app-dev-kit` ya apni pasand ke naam se rakhein.
2. Terminal mein us folder ke andar `git init` chalayen.

## Qadam 2: Designs rakhein
1. Stitch ke har screen ka **screenshot** `design/screenshots/` mein rakhein. Naam: `01_home.png`, `02_customers.png`, ...
2. Har screen ka **HTML/CSS code** `design/html/` mein rakhein. Naam wahi: `01_home.html`, `02_customers.html`, ...
3. Screenshot aur HTML ka number aur naam bilkul ek jaisa hona chahiye.
4. Agar apne icons (SVG) banwaye hain to `design/icons/` mein rakhein.

## Qadam 3: Supabase ki config (sirf ek baar)
1. `env.example.json` ki copy bana kar uska naam `env.json` rakhein.
2. Is mein Supabase project ka URL aur anon key likhein (Supabase dashboard, Project Settings, API se). Agent ko ye baar baar dene ki zaroorat nahi, wo `env.json` se khud parhega.
3. `env.json` git mein nahi jayegi (`.gitignore` mein hai).
4. Service role key kabhi bhi is mein ya agent ko na dein.

## Qadam 4: VS Code mein Copilot
1. Folder ko VS Code mein kholen.
2. Copilot Chat kholen aur **Agent mode** chunein. Sab se taqatwar model chunein jo aap ke plan mein ho.
3. VS Code Settings mein "auto approve" search karein aur tools ki auto-approve option on karein, taake Copilot baar baar permission na maange. Naam VS Code ke version ke hisaab se alag ho sakta hai.
4. `docs/06_PROMPTS_FOR_COPILOT.md` mein se **Prompt 2** chalayen (screenshots chat mein attach karein) taake `design/DESIGN_INDEX.md` bhar jaye.
5. Phir **Prompt 1** chalayen. Ye Phase 0 aur Phase 1 khud karega.

## Qadam 5: Har phase ke baad
1. Copilot jab report de, phone ya emulator par app chala kar dekhein.
2. Jo ghalat ho uska screenshot lein aur **Prompt 4** (visual problem) ya **Prompt 5** (bug) use karein.
3. Theek ho to **Prompt 3** se agla phase shuru karwayen.

## Zaroori baatein
- Agent phone par khud app nahi chala sakta jab tak emulator ya device connect na ho. Emulator Android Studio se chala kar rakhein, phir agent screenshot le kar design se mila sakta hai.
- Agar agent phir bhi sawal poochta rahe to **Prompt 6** use karein.
- App ka naam abhi final nahi, kit mein `kAppName` naam ka ek constant hai. Jab naam final ho jaye to sirf wahi ek jagah badalni hogi.
- Rates (ret 300, int 20 wagaira) purane V1 ke hain. Live istemal se pehle walid se confirm kar lein.
- 30 screens ek saath nahi, phase wise banwayen. Is se galtiyan kam hongi.
