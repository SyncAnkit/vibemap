from app.config import settings
from app.database import (
    LANDMARKS_CACHE,
    get_cached_audio_story,
    save_audio_story,
)
from app.schemas import AudioStoryRequest, AudioStoryResponse
from app.services.ai_service import generate_landmark_story


def _build_audio_url(place_id: str, vibe_tag: str) -> str:
    return f"{settings.audio_cdn_base_url}/{place_id}_{vibe_tag.lower().replace(' ', '_')}.mp3"


async def get_or_generate_audio_story(req: AudioStoryRequest) -> AudioStoryResponse:
    """
    Cost-Saving Two-Tier Cache-First Strategy:
    1. Check L1 in-memory cache (place_id, vibe_tag).
    2. Check L2 Supabase PostGIS cache (persists across Render restarts).
    3. Cache Miss -> Call Gemini, save to both Supabase + memory, and return.
    """
    cache_key = (req.place_id, req.vibe_tag)

    # 1. L1 In-Memory Cache Hit
    cached = LANDMARKS_CACHE.get(cache_key)
    if cached:
        return AudioStoryResponse(
            place_id=cached["place_id"],
            landmark_name=cached["name"],
            vibe_tag=cached["vibe_tag"],
            story_text=cached["story_text"],
            audio_url=cached["audio_url"],
            cache_hit=True,
            ai_cost_usd=0.0,
        )

    # 2. L2 Supabase PostGIS Cache Hit
    db_cached = get_cached_audio_story(req.place_id)
    if db_cached and db_cached.get("vibe_tag") == req.vibe_tag:
        audio_url = _build_audio_url(req.place_id, req.vibe_tag)
        LANDMARKS_CACHE[cache_key] = {
            "place_id": db_cached["place_id"],
            "name": db_cached["landmark_name"],
            "lat": req.lat,
            "lng": req.lng,
            "geofence_radius": 100,
            "vibe_tag": db_cached["vibe_tag"],
            "story_text": db_cached["story_text"],
            "audio_url": audio_url,
            "historical_year": "Heritage Site",
            "archival_note": "Loaded from Supabase PostGIS cache.",
        }
        return AudioStoryResponse(
            place_id=db_cached["place_id"],
            landmark_name=db_cached["landmark_name"],
            vibe_tag=db_cached["vibe_tag"],
            story_text=db_cached["story_text"],
            audio_url=audio_url,
            cache_hit=True,
            ai_cost_usd=0.0,
        )

    # 3. Cache Miss -> Generate story and persist to Supabase + memory
    story_text = await generate_landmark_story(req.landmark_name, req.vibe_tag)
    audio_url = _build_audio_url(req.place_id, req.vibe_tag)

    save_audio_story(
        place_id=req.place_id,
        landmark_name=req.landmark_name,
        vibe_tag=req.vibe_tag,
        story_text=story_text,
        lat=req.lat,
        lng=req.lng,
    )

    LANDMARKS_CACHE[cache_key] = {
        "place_id": req.place_id,
        "name": req.landmark_name,
        "lat": req.lat,
        "lng": req.lng,
        "geofence_radius": 100,
        "vibe_tag": req.vibe_tag,
        "story_text": story_text,
        "audio_url": audio_url,
        "historical_year": "Heritage Site",
        "archival_note": "Generated on demand and cached for future visitors.",
    }

    return AudioStoryResponse(
        place_id=req.place_id,
        landmark_name=req.landmark_name,
        vibe_tag=req.vibe_tag,
        story_text=story_text,
        audio_url=audio_url,
        cache_hit=False,
        ai_cost_usd=0.002,
    ) 