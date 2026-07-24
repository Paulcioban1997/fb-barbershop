# FB Barbershop

Application de gestion des rendez-vous pour le salon FB Barbershop.

## Technologies

- Frontend: Flutter Web
- Backend: Python avec FastAPI
- Base de donnees: SQLite avec SQLAlchemy
- Configuration courriel: variables d'environnement (.env)

## Lancer le backend

```powershell
cd backend
.\venv\Scripts\Activate.ps1
uvicorn main:app --reload
```

Backend: http://127.0.0.1:8000
Documentation: http://127.0.0.1:8000/docs

## Lancer Flutter Web

```powershell
cd frontend
flutter run -d chrome
```

## Deploiement (Render + Vercel)

Backend Render:

1. Pousser ce projet sur GitHub.
2. Sur Render, creer un `Blueprint` depuis le repo (utilise `render.yaml`).
3. Renseigner les variables SMTP et `BACKEND_PUBLIC_URL`.

Frontend Vercel (depuis ta machine):

```powershell
cd frontend
./deploy_vercel.ps1 -ApiBaseUrl "https://<ton-backend>.onrender.com"
```

Guide detaille: `docs/DEPLOY_VERCEL_RENDER.md`
