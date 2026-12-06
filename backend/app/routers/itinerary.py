from fastapi import APIRouter
from app.schemas import ItineraryRequest, ItineraryResponse
from app.services.ai_service import generate_vibe_itinerary

router = APIRouter(prefix="/api/v1/itinerary", tags=["Module 1: Vibe Itinerary"])


@router.post("/generate", response_model=ItineraryResponse)
async def create_itinerary(req: ItineraryRequest):
    return await generate_vibe_itinerary(req)
