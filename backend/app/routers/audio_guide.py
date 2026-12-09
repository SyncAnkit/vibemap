from fastapi import APIRouter
from app.schemas import (
    AudioStoryRequest,
    AudioStoryResponse,
    StopAndAskRequest,
    StopAndAskResponse,
)
from app.services.tts_service import get_or_generate_audio_story
from app.services.ai_service import answer_stop_and_ask

router = APIRouter(prefix="/api/v1/audio-guide", tags=["Module 3: Geofenced Audio Guide"])


@router.post("/story", response_model=AudioStoryResponse)
async def get_landmark_audio_story(req: AudioStoryRequest):
    return await get_or_generate_audio_story(req)


@router.post("/stop-and-ask", response_model=StopAndAskResponse)
async def stop_and_ask(req: StopAndAskRequest):
    answer = await answer_stop_and_ask(req.landmark_name, req.question, req.current_vibe)
    return StopAndAskResponse(landmark_name=req.landmark_name, answer=answer)
