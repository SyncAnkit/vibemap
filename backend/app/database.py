from datetime import datetime, timedelta, timezone
from typing import Dict, List, Tuple
import uuid

# Lightweight in-memory store with pre-seeded landmarks for instant local execution.
# Swap these repository functions with asyncpg / Supabase queries using database/schema.sql in production.

LANDMARKS_CACHE: Dict[Tuple[str, str], dict] = {
    ("poi_red_fort", "History"): {
        "place_id": "poi_red_fort",
        "name": "Red Fort (Lal Qila)",
        "lat": 28.6562,
        "lng": 77.2410,
        "geofence_radius": 150,
        "vibe_tag": "History",
        "story_text": (
            "Commissioned by Mughal Emperor Shah Jahan in 1638, the Red Fort served as the ceremonial "
            "and political heart of Shahjahanabad. Its towering red sandstone walls stretch over two kilometers "
            "and blend Persian, Timurid, and Indian architectural traditions."
        ),
        "audio_url": "https://cdn.example.com/audio/poi_red_fort_history.mp3",
        "historical_year": "1638",
        "archival_note": "Originally bordered directly by the Yamuna River before the river shifted east.",
    },
    ("poi_jama_masjid", "Architecture"): {
        "place_id": "poi_jama_masjid",
        "name": "Jama Masjid",
        "lat": 28.6507,
        "lng": 77.2334,
        "geofence_radius": 120,
        "vibe_tag": "Architecture",
        "story_text": (
            "Completed in 1656 using alternating strips of red sandstone and white marble, Jama Masjid's "
            "courtyard can hold 25,000 worshippers. Climb the southern minaret for a sweeping view of Old Delhi's rooftops."
        ),
        "audio_url": "https://cdn.example.com/audio/poi_jama_masjid_arch.mp3",
        "historical_year": "1656",
        "archival_note": "Built by over 5,000 artisans over six years under Shah Jahan.",
    },
    ("poi_india_gate", "History"): {
        "place_id": "poi_india_gate",
        "name": "India Gate",
        "lat": 28.6129,
        "lng": 77.2295,
        "geofence_radius": 150,
        "vibe_tag": "History",
        "story_text": (
            "Designed by Sir Edwin Lutyens and inaugurated in 1931, this 42-meter triumphal arch honors "
            "over 70,000 soldiers of the undivided Indian Army who died in World War I."
        ),
        "audio_url": "https://cdn.example.com/audio/poi_india_gate_history.mp3",
        "historical_year": "1931",
        "archival_note": "Formerly known as the All-India War Memorial at the eastern end of Kartavya Path.",
    },
    ("poi_chandni_chai", "Street Food"): {
        "place_id": "poi_chandni_chai",
        "name": "Chandni Chowk Heritage Chai Corner",
        "lat": 28.6506,
        "lng": 77.2303,
        "geofence_radius": 80,
        "vibe_tag": "Street Food",
        "story_text": (
            "Tucked along the historic lanes of Chandni Chowk, traditional kulhad chai stalls simmer cardamom, "
            "crushed ginger, and thick buffalo milk in brass vessels for early-morning traders and walkers."
        ),
        "audio_url": "https://cdn.example.com/audio/poi_chandni_chai_food.mp3",
        "historical_year": "1650s Bazaar",
        "archival_note": "Chandni Chowk once featured a central water canal reflecting moonlight.",
    },
}

LIVE_ALERTS: List[dict] = [
    {
        "id": str(uuid.uuid4()),
        "lat": 28.6530,
        "lng": 77.2350,
        "alert_type": "traffic",
        "description": "Heavy rickshaw congestion near Chandni Chowk Metro Gate 2.",
        "upvotes": 4,
        "expires_at": datetime.now(timezone.utc) + timedelta(hours=2),
    }
]

CONTENT_REPORTS: List[dict] = []
