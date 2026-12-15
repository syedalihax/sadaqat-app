# V2 APK download page

This static page is based on the V1 download page and deploys through the
existing `sadaqat-app-download` Vercel project. The Android package ID is
different from V1, so testers can install both apps side by side.

Build the V2 release APK from `v2/app-dev-kit` with its local `env.json`, copy
the result to this folder as `app.apk`, then deploy from this folder:

```powershell
vercel --prod
```

`app.apk` is intentionally ignored by Git but included in Vercel deployments
through `.vercelignore`. Never copy local environment files into this folder.
