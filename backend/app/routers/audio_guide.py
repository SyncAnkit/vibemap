import os
from fastapi import APIRouter
from pydantic import BaseModel
from app.database import get_cached_audio_story, save_audio_story

router = APIRouter(prefix="/audio", tags=["Audio Guide"])


class AudioStoryRequest(BaseModel):
    place_id: str
    landmark_name: str
    lat: float = 28.6562
    lng: float = 77.2410
    vibe_tag: str = "Heritage"


def _generate_story_text(landmark_name: str, vibe_tag: str) -> str:
    """Generate a short audio story with Gemini, with a safe fallback."""
    api_key = os.getenv("GEMINI_API_KEY")
    if api_key:
        try:
            import google.generativeai as genai

            genai.configure(api_key=api_key)
            model = genai.GenerativeModel("gemini-1.5-flash")
            prompt = (
                f"Write a vivid, 3-sentence audio tour story for {landmark_name} "
                f"with a {vibe_tag} vibe. Keep it engaging and spoken-word friendly."
            )
            response = model.generate_content(prompt)
            if response and response.text:
                return response.text.strip()
        except Exception:
            pass

    return (
        f"Welcome to {landmark_name}. Known for its unforgettable {vibe_tag.lower()} "
        "atmosphere, this landmark blends centuries of local stories with vibrant daily life. "
        "Take a moment to look around and soak in the details that make this stop iconic."
    )


@router.post("/story")