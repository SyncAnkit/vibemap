from app.config import settings
from app.database import LANDMARKS_CACHE
from app.schemas import AudioStoryRequest, AudioStoryResponse
from app.services.ai_service import generate_landmark_story


async def get_or_generate_audio_story(req: AudioStoryRequest) -> AudioStoryResponse:
    """
    Cost-Saving Cache-First Strategy:
    1. Check geospatial cache (place_id + vibe_tag).
    2. Cache Hit -> Return cached script & MP3 URL ($0 AI/TTS cost).
    3. Cache Miss -> Call Gemini + TTS, save to DB, and return.
    """
    cache_key = (req.place_id, req.vibe_tag)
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

    # Cache Miss -> Generate story and synthesize audio URL
    story_text = await generate_landmark_story(req.landmark_name, req.vibe_tag)
    audio_url = f"{settings.audio_cdn_base_url}/{req.place_id}_{req.vibe_tag.lower().replace(' ', '_')}.mp3"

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
