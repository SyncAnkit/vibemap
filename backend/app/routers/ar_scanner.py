from fastapi import APIRouter, Query
from app.database import LANDMARKS_CACHE
from app.schemas import ArPoiItem, ArScanResponse
from app.services.geo_service import angular_difference, calculate_bearing, haversine_meters

router = APIRouter(prefix="/api/v1/ar", tags=["Module 4: AR Landmark Identifier"])


@router.get("/nearby", response_model=ArScanResponse)
async def get_ar_landmarks(
    lat: float = Query(..., description="User GPS latitude"),
    lng: float = Query(..., description="User GPS longitude"),
    heading: float = Query(0.0, ge=0.0, lt=360.0, description="Compass heading in degrees"),
    radius_m: float = Query(3000.0, ge=50.0, le=15000.0),
    fov_degrees: float = Query(180.0, ge=30.0, le=360.0),
):
    seen_places = set()
    visible = []
    for item in LANDMARKS_CACHE.values():
        if item["place_id"] in seen_places:
            continue
        dist = haversine_meters(lat, lng, item["lat"], item["lng"])
        if dist <= radius_m:
            bearing = calculate_bearing(lat, lng, item["lat"], item["lng"])
            if abs(angular_difference(heading, bearing)) <= fov_degrees / 2.0:
                seen_places.add(item["place_id"])
                visible.append(
                    ArPoiItem(
                        place_id=item["place_id"],
                        name=item["name"],
                        lat=item["lat"],
                        lng=item["lng"],
                        distance_meters=round(dist, 1),
                        bearing_degrees=round(bearing, 1),
                        historical_year=item.get("historical_year", "Historic"),
                        short_fact=item["story_text"][:140] + "...",
                        archival_note=item.get("archival_note", ""),
                    )
                )
    visible.sort(key=lambda p: p.distance_meters)
    return ArScanResponse(
        user_lat=lat,
        user_lng=lng,
        heading_degrees=heading,
        visible_pois=visible,
    )
