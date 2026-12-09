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
    if isinstance(exp, datetime) and exp.tzinfo is None:
        item["expires_at"] = exp.replace(tzinfo=timezone.utc)
    return item


def insert_road_alert(
    alert_type: str,
    description: str,
    lat: float,
    lng: float,
) -> dict:
    """Insert a new crowd-sourced road alert with PostGIS geography point."""
    fallback_alert = {
        "id": str(len(LIVE_ALERTS) + 1),
        "lat": lat,
        "lng": lng,
        "alert_type": alert_type,
        "description": description,
        "upvotes": 1,
        "expires_at": datetime.now(timezone.utc) + timedelta(hours=3),
    }
    if not engine:
        print("[DB Warning] DATABASE_URL not set; using in-memory LIVE_ALERTS.", flush=True)
        LIVE_ALERTS.append(fallback_alert)
        return fallback_alert
    try:
        query = text("""
            INSERT INTO road_alerts (alert_type, description, upvotes, location, created_at)
            VALUES (
                :alert_type,
                :description,
                1,
                ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography,
                NOW()
            )
            RETURNING
                id::text AS id,
                ST_Y(location::geometry) AS lat,
                ST_X(location::geometry) AS lng,
                alert_type,
                description,
                upvotes,
                (created_at + INTERVAL '3 hours') AS expires_at
        """)
        with engine.begin() as conn:
            row = conn.execute(
                query,
                {
                    "alert_type": alert_type,
                    "description": description,
                    "lat": lat,
                    "lng": lng,
                },
            ).mappings().first()
            if row:
                print(f"[DB Info] Saved road_alert id={row['id']} to Supabase.", flush=True)
                return _normalize_alert_row(row)
            return fallback_alert
    except Exception as e:
        print(f"[DB Warning] insert_road_alert failed: {e}", flush=True)
        LIVE_ALERTS.append(fallback_alert)
        return fallback_alert


def get_nearby_road_alerts(
    lat: float,
    lng: float,
    radius_meters: int = 2000,
) -> list[dict]:
    """Fetch active road alerts within `radius_meters`, sorted nearest first."""
    if not engine:
        return LIVE_ALERTS
    try:
        query = text("""
            SELECT
                id::text AS id,
                ST_Y(location::geometry) AS lat,
                ST_X(location::geometry) AS lng,
                alert_type,
                description,
                upvotes,
                (created_at + INTERVAL '3 hours') AS expires_at,
                ROUND(
                    ST_Distance(
                        location,
                        ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography
                    )::numeric,
                    1
                ) AS distance_m
            FROM road_alerts
            WHERE ST_DWithin(
                location,
                ST_SetSRID(ST_MakePoint(:lng, :lat), 4326)::geography,
                :radius_meters
            )
            AND (created_at + INTERVAL '3 hours') > NOW()
            ORDER BY distance_m ASC
            LIMIT 20
        """)
        with engine.connect() as conn:
            rows = conn.execute(
                query,
                {"lat": lat, "lng": lng, "radius_meters": radius_meters},
            ).mappings().all()
            return [_normalize_alert_row(r) for r in rows]
    except Exception as e:
        print(f"[DB Warning] get_nearby_road_alerts failed: {e}", flush=True)
        return LIVE_ALERTS


def upvote_road_alert(alert_id: str) -> Optional[dict]:
    """Increment upvotes for a road alert in Supabase, with memory fallback."""
    if engine:
        try:
            query = text("""
                UPDATE road_alerts
                SET upvotes = upvotes + 1
                WHERE id::text = :alert_id
                RETURNING
                    id::text AS id,
                    ST_Y(location::geometry) AS lat,
                    ST_X(location::geometry) AS lng,
                    alert_type,
                    description,
                    upvotes,
                    (created_at + INTERVAL '3 hours') AS expires_at
            """)
            with engine.begin() as conn:
                row = conn.execute(query, {"alert_id": alert_id}).mappings().first()
                if row:
                    print(f"[DB Info] Upvoted road_alert id={alert_id} in Supabase.", flush=True)
                    return _normalize_alert_row(row)
        except Exception as e:
            print(f"[DB Warning] upvote_road_alert failed: {e}", flush=True)

    for alert in LIVE_ALERTS:
        if str(alert["id"]) == alert_id:
            alert["upvotes"] += 1
            return alert
    return None
