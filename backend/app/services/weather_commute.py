from datetime import datetime, timezone
import httpx
from app.config import settings
from app.database import LIVE_ALERTS, get_nearby_road_alerts
from app.schemas import (
    CommuteAdviceRequest,
    CommuteAdviceResponse,
    CommuteOption,
    LiveAlertItem,
    WeatherSummary,
)
from app.services.geo_service import haversine_meters


async def fetch_weather(lat: float, lng: float) -> WeatherSummary:
    if settings.openweather_api_key:
        url = (
            "https://api.openweathermap.org/data/2.5/weather"
            f"?lat={lat}&lon={lng}&appid={settings.openweather_api_key}&units=metric"
        )
        try:
            async with httpx.AsyncClient(timeout=10.0) as client:
                r = await client.get(url)
                r.raise_for_status()
                d = r.json()
                condition = d["weather"][0]["main"]
                temp_c = float(d["main"]["temp"])
                rain_prob = 80 if "rain" in condition.lower() else 15
                advisory = (
                    "Rain detected - prefer covered metro or cab routes."
                    if rain_prob >= 50
                    else "Clear conditions - great for walking and outdoor stops."
                )
                return WeatherSummary(
                    condition=condition,
                    temp_c=round(temp_c, 1),
                    rain_probability=rain_prob,
                    advisory=advisory,
                )
        except Exception:
            pass

    return WeatherSummary(
        condition="Partly Cloudy",
        temp_c=24.5,
        rain_probability=20,
        advisory="Pleasant weather - walking or metro recommended; watch for minor bazaar traffic.",
    )


async def build_commute_advice(req: CommuteAdviceRequest) -> CommuteAdviceResponse:
    dist_m = haversine_meters(req.origin_lat, req.origin_lng, req.dest_lat, req.dest_lng)
    dist_km = round(max(dist_m / 1000.0, 0.2), 2)
    weather = await fetch_weather(req.origin_lat, req.origin_lng)

    now = datetime.now(timezone.utc)
    raw_alerts = get_nearby_road_alerts(req.origin_lat, req.origin_lng, radius_meters=5000)
    if not raw_alerts and LIVE_ALERTS:
        raw_alerts = [
            a
            for a in LIVE_ALERTS
            if a["expires_at"] > now
            and haversine_meters(req.origin_lat, req.origin_lng, a["lat"], a["lng"]) <= 5000
        ]

    nearby: list[LiveAlertItem] = []
    for a in raw_alerts:
        try:
            nearby.append(LiveAlertItem(**a))
        except Exception:
            continue

    has_waterlogging = any(a.alert_type in ("waterlogging", "rain") for a in nearby)

    walk_rec = dist_km <= 1.8 and weather.rain_probability < 50 and not has_waterlogging
    metro_rec = (dist_km > 1.8 and not walk_rec) or has_waterlogging

    options = [
        CommuteOption(
            mode="walk",
            eta_mins=max(4, int(dist_km * 13)),
            distance_km=dist_km,
            recommended=walk_rec,
            reason="Ideal short heritage walk with audio tour active." if walk_rec else "Longer distance or weather alert.",
        ),
        CommuteOption(
            mode="metro_transit",
            eta_mins=max(8, int(dist_km * 4) + 6),
            distance_km=dist_km,
            recommended=metro_rec,
            reason="Bypasses surface traffic and weather delays." if metro_rec else "Fast backup option.",
        ),
        CommuteOption(
            mode="auto_cab",
            eta_mins=max(6, int(dist_km * 5) + 4),
            distance_km=dist_km,
            recommended=(not walk_rec and not metro_rec),
            reason="Door-to-door comfort; subject to local congestion.",
        ),
    ]

    return CommuteAdviceResponse(
        weather=weather,
        options=options,
        nearby_alerts=nearby,
    )
