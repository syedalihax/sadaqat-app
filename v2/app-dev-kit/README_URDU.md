# Naya kit (v2): Roman Urdu guide

Pichli baar meri files ghalat thin: unhon ne English UI, ghalat navigation aur Google login ke baghair app banwa di. Ab ye kit aap ke **asli 25 Stitch designs** ko parh kar bana hai. Is mein designs pehle se sahi naam se rakhe hain (`design/html` aur `design/screenshots`), Urdu RTL ke rules, har screen ki tafseel, Google login, aur purani app ko theek karne ka plan hai.

## Qadam 1: Purani files hata kar nayi rakhein
Apne **maujooda project folder** mein:
1. Purana `docs/` folder, `AGENTS.md`, `.github/copilot-instructions.md` aur `design/` folder delete karein (ya kisi aur jagah backup kar lein).
2. Is zip ke andar ke ye sab naye files wahan copy karein: `.github/`, `docs/`, `design/`, `AGENTS.md`, `README_URDU.md`, `env.example.json`, `CHANGELOG.md`, `.vscode/`.
3. Apni `env.json` aur `.gitignore` ko mat chhedein (agar pehle se hain). Naye `env.example.json` mein `GOOGLE_WEB_CLIENT_ID` ka izafa hua hai.
4. Agar app ka source code (`lib/`, `android/`, `pubspec.yaml`) wahan pehle se hai to usay mat hatayen. Agent usay theek karega.

## Qadam 2: Copilot ko kaam dein
1. VS Code mein folder kholen, Copilot Chat mein **Agent mode** chunein.
2. `docs/09_PROMPTS_FOR_COPILOT.md` kholen aur **Prompt A** copy kar ke chalayen.
3. Agent pehle ek sawal poochega: "database mein asli data hai ya sirf testing?" Is ka jawab dein. Sirf testing ho to wo database naye sire se saaf bana sakta hai.
4. Phir wo khud audit karega (`docs/GAP_REPORT.md`) aur screen by screen theek karta jayega. Har phase ke baad report dega.

## Qadam 3: Google login (aap ko khud karna hai)
Ye kaam Google ki website par hota hai, agent nahi kar sakta. **Prompt G** chalayen, agent aap ko exact qadam Roman Urdu mein dega (package name aur SHA-1 wo khud nikalega). Mukhtasar:
1. Google Cloud mein project aur OAuth consent screen banayen.
2. Do OAuth clients banayen: **Web** aur **Android**.
3. Web client ID aur secret Supabase dashboard mein Authentication, Providers, Google mein daalein.
4. Web client ID `env.json` mein `GOOGLE_WEB_CLIENT_ID` ke saamne likhein.
Safety: sirf wohi log app mein aa sakenge jo aap ne `profiles` mein manzoor kiye hon. Koi bhi Google account khud se andar nahi ja sakta.

## Qadam 4: Dekhna aur feedback
- Phone ya emulator par app dekhein. Emulator Android Studio se chala kar rakhein, tab agent screenshot le kar design se khud milata hai.
- Jo ghalat ho uska screenshot lein aur **Prompt D** use karein. Bug ho to **Prompt E**.
- Agent sawal poochta rahe to **Prompt F**.

## Zaroori baatein
- Designs ke saath aap ne 2 ghalat screenshots (ek game ki) bheji thin. Maine unhein shamil nahi kiya.
- Designs mein jo naam aur raqam hain (حاجی اکبر, 92,500 wagaira) sirf namoona hain. Agent unhein asli data nahi banayega.
- Ye cheezein designs mein nahi thin, isliye agent unhein saada rakh kar `docs/DECISIONS_LOG.md` mein likhega: Projects wali screen ka button, customer add karne ka form, tank stock ka hisaab. Aap wahan dekh kar faisla de dein.
- Ret/bajri wagaira ke rates purane hain. Live istemal se pehle walid se confirm karein.
