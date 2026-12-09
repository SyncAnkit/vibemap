from datetime import datetime, timedelta, timezone
import uuid
from fastapi import APIRouter, HTTPException
from app.database import LIVE_ALERTS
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
    item = {
        "id": str(uuid.uuid4()),
        **alert.model_dump(),
        "upvotes": 1,
        "expires_at": datetime.now(timezone.utc) + timedelta(hours=3),
    }
    LIVE_ALERTS.append(item)
    return LiveAlertItem(**item)


@router.post("/alerts/{alert_id}/upvote", response_model=LiveAlertItem)
async def upvote_alert(alert_id: str):
    for a in LIVE_ALERTS:
        if a["id"] == alert_id:
            a["upvotes"] += 1
            return LiveAlertItem(**a)
    raise HTTPException(status_code=404, detail="Alert not found")
