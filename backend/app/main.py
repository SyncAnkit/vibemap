from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.config import settings
from app.routers import ar_scanner, audio_guide, commute, itinerary, moderation
from sqlalchemy import text
from app.database import check_db_connection, engine

app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    description="Unified Secure API Gateway for Itinerary, Commute, Geofenced Audio Guide & AR.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(itinerary.router)
app.include_router(commute.router)
app.include_router(audio_guide.router)
app.include_router(ar_scanner.router)
app.include_router(moderation.router)


@app.get("/health")
async def health_check():
    return {
        "status": "ok",
        "app": settings.app_name,
        "modules": ["itinerary", "commute", "audio_guide", "ar_scanner", "moderation"],
    }
 
@app.get("/health/db")
def health_db():
    if not engine:
        return {
            "status": "not_configured",
            "detail": "DATABASE_URL is not set in environment variables.",
        }
    try:
        check_db_connection()
        with engine.connect() as conn:
            postgis_version = conn.execute(text("SELECT PostGIS_Version();")).scalar()
        return {
            "status": "ok",
            "database": "connected",
            "postgis_version": postgis_version,
        }
    except Exception as e:
        return {
            "status": "error",
            "detail": str(e),
        }