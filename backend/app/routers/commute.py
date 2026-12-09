from fastapi import APIRouter, HTTPException
from app.database import insert_road_alert, upvote_road_alert
from app.schemas import (
    CommuteAdviceRequest,
    CommuteAdviceResponse,
    LiveAlertCreate,
    LiveAlertItem,
)
from app.services.weather_commute import build_commute_advice

router = APIRouter(prefix="/api/v1/commute", tags=["Module 2: Smart Commute & Alerts"])


@router.post("/advice", response_model=CommuteAdviceResponse)
async def get_commute_advice(req: CommuteAdviceRequest):
    return await build_commute_advice(req)


@router.post("/alerts", response_model=LiveAlertItem)
async def report_live_alert(alert: LiveAlertCreate):
    saved = insert_road_alert(
        alert_type=alert.alert_type,
        description=alert.description,
        lat=alert.lat,
        lng=alert.lng,
    )
    return LiveAlertItem(**saved)


@router.post("/alerts/{alert_id}/upvote", response_model=LiveAlertItem)
async def upvote_alert(alert_id: str):
    updated = upvote_road_alert(alert_id)
    if not updated:
        raise HTTPException(status_code=404, detail="Alert not found")
    return LiveAlertItem(**updated)
