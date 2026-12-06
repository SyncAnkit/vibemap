from datetime import datetime
from typing import List, Literal, Optional
from pydantic import BaseModel, Field


# --- Module 1: Vibe-Based Itinerary & Offline Maps ---
class ItineraryRequest(BaseModel):
    prompt: str = Field(..., min_length=5, example="4 hours near Old Delhi, love historic architecture and street chai, hate crowded malls")
    city: str = Field(default="New Delhi")
    duration_mins: int = Field(default=240, ge=30, le=720)
    vibes: List[str] = Field(default_factory=lambda: ["History", "Architecture", "Street Food"])
    start_lat: float = Field(default=28.6562)
    start_lng: float = Field(default=77.2410)


class Waypoint(BaseModel):
    place_id: str
    name: str
    lat: float
    lng: float
    estimated_mins: int
    vibe_match: str
    description: str
    geofence_radius_m: int = 100


class OfflinePackInfo(BaseModel):
    pack_id: str
    bbox: List[float]  # [min_lng, min_lat, max_lng, max_lat]
    estimated_size_mb: float
    tile_provider: str = "Mapbox Vector Tiles"


class ItineraryResponse(BaseModel):
    itinerary_id: str
    city: str
    total_duration_mins: int
    summary: str
    waypoints: List[Waypoint]
    offline_pack: OfflinePackInfo


# --- Module 2: Smart Commute & Weather Predictor ---
class CommuteAdviceRequest(BaseModel):
    origin_lat: float
    origin_lng: float
    dest_lat: float
    dest_lng: float


class CommuteOption(BaseModel):
    mode: Literal["walk", "metro_transit", "auto_cab", "bike"]
    eta_mins: int
    distance_km: float
    recommended: bool
    reason: str


class WeatherSummary(BaseModel):
    condition: str
    temp_c: float
    rain_probability: int
    advisory: str


class LiveAlertCreate(BaseModel):
    lat: float
    lng: float
    alert_type: Literal["traffic", "waterlogging", "rain", "crowd", "roadblock"]
    description: str = Field(..., min_length=3, max_length=240)


class LiveAlertItem(LiveAlertCreate):
    id: str
    upvotes: int
    expires_at: datetime


class CommuteAdviceResponse(BaseModel):
    weather: WeatherSummary
    options: List[CommuteOption]
    nearby_alerts: List[LiveAlertItem]


# --- Module 3: Geofenced Audio Tour Guide & Stop-and-Ask ---
class AudioStoryRequest(BaseModel):
    place_id: str
    landmark_name: str
    lat: float
    lng: float
    vibe_tag: str = "History"


class AudioStoryResponse(BaseModel):
    place_id: str
    landmark_name: str
    vibe_tag: str
    story_text: str
    audio_url: str
    cache_hit: bool
    ai_cost_usd: float


class StopAndAskRequest(BaseModel):
    landmark_name: str
    question: str = Field(..., min_length=2)
    current_vibe: str = "History"


class StopAndAskResponse(BaseModel):
    landmark_name: str
    answer: str


# --- Module 4: AR Landmark & Skyline Identifier ---
class ArPoiItem(BaseModel):
    place_id: str
    name: str
    lat: float
    lng: float
    distance_meters: float
    bearing_degrees: float
    historical_year: str
    short_fact: str
    archival_note: str


class ArScanResponse(BaseModel):
    user_lat: float
    user_lng: float
    heading_degrees: float
    visible_pois: List[ArPoiItem]


# --- Play Store Compliance: AI Content Moderation ---
class ContentReportRequest(BaseModel):
    content_type: Literal["itinerary", "audio_story", "qa_response", "ar_info"]
    reference_id: str
    reason: str
    details: Optional[str] = None


class ContentReportResponse(BaseModel):
    report_id: str
    status: str = "received"
