import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from database import Base, engine
from routers.appointments import router as appointments_router

Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="FB Barbershop API",
    description="API de gestion des rendez-vous de FB Barbershop",
    version="1.0.0",
)

# En production, mettez CORS_ALLOW_ALL=false et FRONTEND_URLS avec vos domaines.
cors_allow_all = os.getenv("CORS_ALLOW_ALL", "true").lower() == "true"
frontend_urls = os.getenv("FRONTEND_URLS", "")
allowed_origins = [
    "http://localhost",
    "http://127.0.0.1",
]
if frontend_urls.strip():
    allowed_origins.extend(
        [origin.strip() for origin in frontend_urls.split(",") if origin.strip()]
    )

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"] if cors_allow_all else allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(appointments_router)


@app.get("/")
def read_root() -> dict[str, str]:
    return {"message": "Bienvenue sur l'API de FB Barbershop"}
