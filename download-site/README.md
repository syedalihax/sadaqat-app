# APK download page

This static page deploys through the existing `sadaqat-app-download` Vercel
project.

Build the Android release APK from `app-dev-kit/` with its local `env.json`,
copy the result to this folder as `app.apk`, then deploy from this folder:

```powershell
vercel --prod
```

`app.apk` is intentionally ignored by Git but included in Vercel deployments
through `.vercelignore`. Never copy local environment files into this folder.
