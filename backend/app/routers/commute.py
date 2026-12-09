import os
import httpx
from fastapi import APIRouter, Query
from pydantic import BaseModel
from app.database import LIVE_ALERTS, get_nearby_road_alerts, insert_road_alert

router = APIRouter(prefix="/commute", tags=["Commute & Alerts"])


class RoadAlertCreate(BaseModel):
    alert_type: str
    description: str
    lat: float
    lng: float


def _fetch_weather(lat: float, lng: float) -> dict:
    """Fetch live weather from OpenWeatherMap, with a safe fallback."""
    api_key = os.getenv("OPENWEATHER_API_KEY")
    if api_key:
        try:
            url = (
                "https://api.openweathermap.org/data/2.5/weather"
                f"?lat={lat}&lon={lng}&appid={api_key}&units=metric"
            )
            resp = httpx.get(url, timeout=6.0)
            if resp.status_code == 200:
                data = resp.json()
                return {
                    "temp_c": round(data["main"]["temp"], 1),
                    "condition": data["weather"][0]["main"],
                    "description": data["weather"][0]["description"],
                }
        except Exception:
            pass

    return {
        "temp_c": 26.0,
        "condition": "Clear",
        "description": "clear sky",
    }


@router.get("/status")
def get_commute_status(
    lat: float = Query(28.6562),
    lng: float = Query(77.2410),
    radius_m: int = Query(2000),
):
    weather = _fetch_weather(lat, lng)
    nearby_alerts = get_nearby_road_alerts(lat=lat, lng=lng, radius_meters=radius_m)

    advice = "Smooth commute expected."
    if weather["condition"].lower() in {"rain", "thunderstorm", "drizzle"}:
        advice = "Wet roads ahead—carry rain gear and allow extra travel time."
    elif len(nearby_alerts) > 0:
        advice = f"{len(nearby_alerts)} active road alert(s) within {radius_m // 1000} km."

    return {
        "weather": weather,
        "advice": advice,
        "nearby_alerts": nearby_alerts,
    }


@router.post("/alerts")
def report_road_alert(payload: RoadAlertCreate):
    saved = insert_road_alert(
        alert_type=payload.alert_type,
        description=payload.description,
        lat=payload.lat,
        lng=payload.lng,
    )
    if saved:
        LIVE_ALERTS.append(saved)
        return {"status": "saved", "alert": saved}

    return {"status": "error", "detail": "Could not save road alert."}


@router.get("/alerts/nearby")
def list_nearby_alerts(
    lat: float = Query(28.6562),
    lng: float = Query(77.2410),
    radius_m: int = Query(2000),
):
    alerts = get_nearby_road_alerts(lat=lat, lng=lng, radius_meters=radius_m)
    return {"count": len(alerts), "alerts": alerts}