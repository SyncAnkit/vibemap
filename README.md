# AI Smart Travel & City Companion (Unified Build)

A single-build, production-structured full-stack mobile application combining **all four geospatial & AI modules** into one unified codebase:

1. **Vibe-Based AI Itinerary & Offline Map Generator** — Natural-language prompt to time-boxed route with offline tile pack support.
2. **Smart Multi-Modal Commute & Weather Predictor** — Real-time weather advisories, transport mode recommendations, and crowd-sourced road/waterlogging alerts.
3. **AI-Powered Geofenced Audio Tour Guide** — Adaptive GPS polling, 50m–150m geofence triggers, server-side cached AI stories + TTS audio, and "Stop & Ask" voice Q&A.
4. **AR Landmark & Skyline Identifier** — GPS + compass bearing sensor fusion rendering floating AR landmark cards with distance and historical timelines.

---

## Project Architecture

```text
ai-smart-travel-companion/
├── database/schema.sql          # PostgreSQL + PostGIS tables & spatial indexes
├── backend/                     # FastAPI Secure API Gateway (hides all API keys)
│   ├── app/
│   │   ├── main.py              # Entry point, CORS, routers
│   │   ├── services/            # Gemini AI, Cache-First TTS, Weather/Commute, Geo Math
│   │   └── routers/             # Endpoints for all 4 modules + AI content moderation
│   └── tests/test_api.py        # Automated pytest suite
└── mobile_flutter/              # Cross-platform Flutter App (Android & iOS)
    ├── android/ & ios/          # Permissions & foreground service config
    └── lib/
        ├── screens/             # Unified 4-tab UI (Itinerary, Commute, Audio Guide, AR)
        ├── services/            # Adaptive GPS, Geofencing, Audio Tour, AR Bearing
        └── widgets/             # Play Store Location Disclosure & Report AI button
```

---

## Quick Start

### 1. Backend Setup (FastAPI)

```bash
cd backend
python -m venv venv

# Windows:
venv\Scripts\activate
# macOS / Linux:
source venv/bin/activate

pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --reload --port 8000
```

> **Instant Dev Mode:** The backend runs out of the box with intelligent mock fallbacks even before you add live API keys to `.env`. Add your `GEMINI_API_KEY`, `OPENWEATHER_API_KEY`, and `GOOGLE_MAPS_API_KEY` in `backend/.env` to switch to live external APIs.

Run tests:
```bash
pytest -v
```

### 2. Database Setup (PostgreSQL + PostGIS)

Run with Docker:
```bash
docker-compose up -d
```
Or run `database/schema.sql` directly inside Supabase SQL Editor (enable the `postgis` extension first).

### 3. Flutter Mobile App Setup

```bash
cd mobile_flutter
flutter pub get
flutter run
```

Update `lib/core/config.dart` with your local machine IP (e.g., `http://10.0.2.2:8000` for Android Emulator, or your deployed Render/Cloud Run URL).

---

## Built-In Battery & Play Store Compliance

- **Zero Client-Side Secret Keys:** All Gemini, Maps, and OpenWeatherMap keys live strictly on the FastAPI backend.
- **Cache-First AI Storytelling:** `landmarks_cache` stores generated scripts and audio URLs by `(place_id, vibe_tag)` so repeat visits cost `$0` in LLM/TTS fees.
- **Adaptive Sensor Lifecycle:** GPS polling switches from low-power to high-accuracy only within 500m of a tour zone, and the AR camera disposes immediately on tab switch.
- **Google Play Store Safeguards:** Includes `LocationDisclosureDialog` (prominent background location consent before OS prompts), `ReportAiButton` on AI outputs, and Android Foreground Service declarations in `AndroidManifest.xml`.
