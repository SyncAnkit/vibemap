import uuid
from fastapi import APIRouter
from app.database import CONTENT_REPORTS
from app.schemas import ContentReportRequest, ContentReportResponse

router = APIRouter(prefix="/api/v1/moderation", tags=["Play Store AI Compliance"])


@router.post("/report", response_model=ContentReportResponse)
async def report_ai_content(req: ContentReportRequest):
    report_id = f"rep_{uuid.uuid4().hex[:8]}"
    CONTENT_REPORTS.append({"report_id": report_id, **req.model_dump()})
    return ContentReportResponse(report_id=report_id, status="received")
