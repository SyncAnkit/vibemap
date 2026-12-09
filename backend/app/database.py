from datetime import datetime, timedelta, timezone
import os
from typing import Optional
from sqlalchemy import create_engine, text
from sqlalchemy.orm import sessionmaker

DATABASE_URL = os.getenv("DATABASE_URL")
if DATABASE_URL and DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = DATABASE_URL.replace("postgres://", "postgresql://", 1)

engine = create_engine(DATABASE_URL, pool_pre_ping=True) if DATABASE_URL else None
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine) if engine else None

# In-memory caches / fallbacks used by routers and services
LANDMARKS_CACHE: dict[tuple[str, str] | str, dict] = {
    "red-fort-delhi": {
        "place_id": "red-fort-delhi",
        "name": "Red Fort (Lal Qila)",
        "lat": 28.6562,
        "lng": 77.2410,
        "fact": "17th-century Mughal fortress built by Emperor Shah Jahan.",
        "vibe": "Heritage",
    },
    "jama-masjid-delhi": {
        "place_id": "jama-masjid-delhi",
        "name": "Jama Masjid",
        "lat": 28.6507,
        "lng": 77.2334,
        "fact": "One of India's largest mosques with panoramic minaret views.",
        "vibe": "Architecture",
    },
}

LIVE_ALERTS: list[dict] = []
CONTENT_REPORTS: list[dict] = []
AUDIO_CACHE: dict[str, dict] = {}
MODERATION_QUEUE: list[dict] = []


def check_db_connection() -> bool:
    """Verify the database connection is alive."""
    if not engine:
        return False
    with engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    return True


def get_cached_audio_story(place_id: str) -> Optional[dict]:
    """Return a cached audio story from Supabase, or fallback to memory."""
    if not engine:
        return AUDIO_CACHE.get(place_id)
    try:
        query = text("""
            SELECT place_id, landmark_name, vibe_tag, story_text
            FROM audio_stories
            WHERE place_id = :place_id
            LIMIT 1
        """)
        with engine.connect() as conn:
            row = conn.execute(query, {"place_id": place_id}).mappings().first()
            return dict(row) if row else AUDIO_CACHE.get(place_id)
    except Exception as e:
        print(f"[DB Warning] get_cached_audio_story failed: {e}", flush=True)
        return AUDIO_CACHE.get(place_id)


def save_audio_story(
    place_id: str,
    landmark_name: str,
    vibe_tag: str,
    story_text: str,
    lat: float,
    lng: float,
) -> None:
    """Cache an AI-generated audio story in Supabase, with memory fallback."""
    AUDIO_CACHE[place_id] = {
        "place_id": place_id,
        "landmark_name": landmark_name,
        "vibe_tag": vibe_tag,
        "story_text": story_text,
    }
    if not engine:
        return
    try:
        query = text("""
            INSERT INTO audio_stories (place_id, landmark_name, vibe_tag, story_text, location)
            VALUES (
                :place_id,
                :landmark_name,
                :vibe_tag,
                :story_text,
                ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography
            )
            ON CONFLICT (place_id) DO UPDATE
            SET story_text = EXCLUDED.story_text,
                vibe_tag = EXCLUDED.vibe_tag
        """)
        with engine.begin() as conn:
            conn.execute(
                query,
                {
                    "place_id": place_id,
                    "landmark_name": landmark_name,
                    "vibe_tag": vibe_tag,
                    "story_text": story_text,
                    "lat": lat,
                    "lng": lng,
                },
            )
            print(f"[DB Info] Saved audio_story place_id={place_id} to Supabase.", flush=True)
    except Exception as e:
        print(f"[DB Warning] save_audio_story failed: {e}", flush=True)


def _normalize_alert_row(row) -> dict:
    item = dict(row)
    item["id"] = str(item["id"])
    exp = item.get("expires_at")
    if isinstance