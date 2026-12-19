# SkillUp Android

Wrapper Android de SkillUp (https://skillup-tawny.vercel.app/).

C'est une Trusted Web Activity : l'application ouvre le site reel en plein ecran,
sans barre d'adresse, et se met a jour toute seule a chaque deploiement du site.
Le code du site reste dans le depot `skillup` ; ici il n'y a que l'enveloppe.

- package : `app.skillup.marketplace`
- URL : https://skillup-tawny.vercel.app/
- verification du domaine : `https://skillup-tawny.vercel.app/.well-known/assetlinks.json`
- signature : cle `skillup` conservee dans les secrets Actions du depot
  (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`).
  Ne pas la remplacer : une autre cle empecherait les mises a jour par-dessus.

Build : GitHub Actions, workflow `build-apk`, a chaque push sur `main`.
Sortie : APK + AAB dans les artefacts et dans une release.
