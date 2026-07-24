# Deploiement Express - FB Barbershop

## 1) Deployer le backend sur Render

1. Pousser le projet sur GitHub.
2. Sur Render:
   - New + -> Blueprint
   - Selectionner le repo
   - Render detecte `render.yaml`
   - Lancer le deploy
3. Dans les variables Render, definir:
   - `BACKEND_PUBLIC_URL=https://<ton-backend>.onrender.com`
   - `BARBER_EMAIL=<email_du_coiffeur>`
   - `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_FROM`
   - `APPOINTMENT_ACTION_SECRET=<chaine_longue_aleatoire>`
4. Quand le backend est pret, tester:
   - `https://<ton-backend>.onrender.com/docs`

## 2) Deployer le frontend Flutter Web sur Vercel

### Option rapide locale (recommandee pour aujourd'hui)

Depuis le dossier du projet:

```powershell
cd frontend
flutter pub get
flutter build web --release --dart-define=API_BASE_URL=https://<ton-backend>.onrender.com
npx vercel deploy .\build\web --prod --yes
```

Vercel te renvoie une URL publique que tu peux envoyer sur WhatsApp.

## 3) Partage

- Envoie au coiffeur:
  - URL frontend Vercel
  - URL admin: `<url-vercel>/#/admin` si tu utilises hash routing, sinon `<url-vercel>/admin`

## 4) Notes importantes

- Si `CORS_ALLOW_ALL=true`, tout domaine est autorise temporairement.
- En production stricte:
  - mettre `CORS_ALLOW_ALL=false`
  - remplir `FRONTEND_URLS=https://<ton-frontend>.vercel.app`
- SQLite est monte sur disque Render via `render.yaml`.
