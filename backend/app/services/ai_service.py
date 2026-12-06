import httpx
import uuid
from app.config import settings
from app.schemas import ItineraryRequest, ItineraryResponse, Waypoint, OfflinePackInfo


async def _call_gemini(prompt: str) -> str | None:
    if not settings.gemini_api_key:
        return None
    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        f"gemini-2.0-flash:generateContent?key={settings.gemini_api_key}"
    )
    payload = {"contents": [{"parts": [{"text": prompt}]}]}
    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            resp = await client.post(url, json=payload)
            resp.raise_for_status()
            data = resp.json()
            return data["candidates"][0]["content"]["parts"][0]["text"].strip()
    except Exception:
        return None


async def generate_vibe_itinerary(req: ItineraryRequest) -> ItineraryResponse:
    ai_summary = await _call_gemini(
        f"Create a concise 2-sentence travel intro for this request in {req.city}: {req.prompt}"
    )
    summary = ai_summary or (
        f"Curated {req.duration_mins}-minute {', '.join(req.vibes)} walking & transit loop in "
        f"{req.city}, tailored to: '{req.prompt}'."
    )

    waypoints = [
        Waypoint(
            place_id="poi_red_fort",
            name="Red Fort (Lal Qila)",
            lat=28.6562,
            lng=77.2410,
            estimated_mins=75,
            vibe_match="History & Architecture",
            description="Start at Lahori Gate before peak crowds; admire Mughal red sandstone courtyards.",
            geofence_radius_m=150,
        ),
        Waypoint(
            place_id="poi_chandni_chai",
            name="Chandni Chowk Heritage Chai Corner",
            lat=28.6506,
            lng=77.2303,
            estimated_mins=40,
            vibe_match="Street Food",
            description="Pause for freshly brewed cardamom kulhad chai along the heritage bazaar.",
            geofence_radius_m=80,
        ),
        Waypoint(
            place_id="poi_jama_masjid",
            name="Jama Masjid",
            lat=28.6507,
            lng=77.2334,
            estimated_mins=65,
            vibe_match="Architecture",
            description="Explore the grand marble courtyard and catch golden-hour views of Old Delhi.",
            geofence_radius_m=120,
        ),
    ]

    lats = [w.lat for w in waypoints]
    lngs = [w.lng for w in waypoints]
    pad = 0.01
    offline_pack = OfflinePackInfo(
        pack_id=f"pack_{req.city.lower().replace(' ', '_')}_{uuid.uuid4().hex[:6]}",
        bbox=[min(lngs) - pad, min(lats) - pad, max(lngs) + pad, max(lats) + pad],
        estimated_size_mb=14.5,
    )

    return ItineraryResponse(
        itinerary_id=f"itin_{uuid.uuid4().hex[:10]}",
        city=req.city,
        total_duration_mins=req.duration_mins,
        summary=summary,
        waypoints=waypoints,
        offline_pack=offline_pack,
    )


async def generate_landmark_story(landmark_name: str, vibe_tag: str) -> str:
    ai_text = await _call_gemini(
        f"Write a lively 3-sentence audio tour narration about {landmark_name} focused on {vibe_tag}. "
        "Keep it conversational for headphones."
    )
    if ai_text:
        return ai_text
    return (
        f"Welcome to {landmark_name}. Known for its rich {vibe_tag.lower()} heritage, this site "
        "blends centuries of local craft with everyday city life. Take a moment to look closely at "
        "the surrounding streetscape before continuing to your next stop."
    )


async def answer_stop_and_ask(landmark_name: str, question: str, vibe: str) -> str:
    ai_text = await _call_gemini(
        f"You are a concise voice tour guide standing at {landmark_name} (vibe: {vibe}). "
        f"Answer this traveler's question in 2-3 spoken sentences: {question}"
    )
    if ai_text:
        return ai_text
    return (
        f"Great question about {landmark_name}! Regarding '{question}', this landmark is best "
        f"appreciated through its {vibe.lower()} details—check the engraved stonework near the main "
        "entrance and nearby local vendors for authentic stories."
    )
