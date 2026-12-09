cd D:\ai-smart-travel-companion; $readme = @'
# VibeMap — AI Smart Travel & City Companion

[![Live Web App](https://img.shields.io/badge/Live%20App-Vercel-000000?style=for-the-badge&logo=vercel)](https://vibemap-brown.vercel.app)
[![Backend API](https://img.shields.io/badge/API-Render-46E3B7?style=for-the-badge&logo=render&logoColor=000)](https://vibemap-12bm.onrender.com/docs)
[![Build Android APK](https://github.com/SyncAnkit/vibemap/actions/workflows/build-apk.yml/badge.svg)](https://github.com/SyncAnkit/vibemap/actions)
[![Flutter](https://img.shields.io/badge/Flutter-Web%20%26%20Android-02569B?style=for-the-badge&logo=flutter)](https://flutter.dev)
[![FastAPI](https://img.shields.io/badge/FastAPI-Python%203.11-009688?style=for-the-badge&logo=fastapi)](https://fastapi.tiangolo.com)
[![Supabase PostGIS](https://img.shields.io/badge/Supabase-PostGIS-3ECF8E?style=for-the-badge&logo=supabase&logoColor=000)](https://supabase.com)

**VibeMap** is a full-stack AI travel and city navigation companion built with **Flutter**, **FastAPI**, and **Supabase PostGIS**. It combines geofenced audio storytelling, live AR landmark detection, weather-aware multi-modal commute recommendations, and crowdsourced spatial road alerts in a dark glassmorphism interface.

---

## Live Links & Resources

| Resource | URL | Description |
| :--- | :--- | :--- |
| **Live Web App (Vercel)** | [vibemap-brown.vercel.app](https://vibemap-brown.vercel.app) | Production Flutter Web SPA (use **Demo: Red Fort** to simulate geofenced audio) |
| **Backend API Gateway (Render)** | [vibemap-12bm.onrender.com](https://vibemap-12bm.onrender.com) | FastAPI REST backend hosted on Render *(free tier may take ~30–50s on cold start)* |
| **Interactive API Docs (Swagger)** | [vibemap-12bm.onrender.com/docs](https://vibemap-12bm.onrender.com/docs) | Live OpenAPI / Swagger UI for testing all endpoints |
| **API Reference (ReDoc)** | [vibemap-12bm.onrender.com/redoc](https://vibemap-12bm.onrender.com/redoc) | Structured API schema documentation |
| **Android APK Builds (CI/CD)** | [GitHub Actions Releases](https://github.com/SyncAnkit/vibemap/actions) | Automated release APK builds via [`.github/workflows/build-apk.yml`](https://github.com/SyncAnkit/vibemap/blob/main/.github/workflows/build-apk.yml) |
| **Source Repository** | [github.com/SyncAnkit/vibemap](https://github.com/SyncAnkit/vibemap) | Complete Flutter frontend, FastAPI backend, PostGIS SQL schemas & CI workflows |

---

## System Architecture

```text
+-----------------------------------+       +-----------------------------------+
|      Flutter Client (Web/APK)     |       |     GitHub Actions CI/CD          |
|  - Dark Glassmorphism UI          |       |  - Builds release Android APK     |
|  - GPS Geofencing & Compass AR    |       |  - Publishes downloadable artifact|
|  - TTS Audio & Voice Q&A          |       +-----------------------------------+
+-----------------+-----------------+
                  | HTTPS / REST (JSON)
                  v
+-----------------------------------+       +-----------------------------------+
|     FastAPI Backend (Render)      | ----> |     OpenWeatherMap & Geo APIs     |
|  - /api/v1/audio-guide            |       |  - Live weather & rain probability|
|  - /api/v1/commute                |       |  - Haversine distance & routing   |
|  - /api/v1/ar-scanner             |       +-----------------------------------+
|  - /api/v1/itinerary              |
|  - /api/v1/moderation             |
+-----------------+-----------------+
                  | SQLAlchemy + GeoAlchemy2
                  v
+-----------------------------------+
|    Supabase PostgreSQL + PostGIS  |
|  - audio_stories (2-tier cache)   |
|  - road_alerts (5 km radius GIS)  |
+-----------------------------------+

Core Modules
Geofenced Audio Tour & Stop-and-Ask Voice Q&A (/api/v1/audio-guide)

Automatically triggers narrated monument stories when entering a landmark geofence (or via the Demo: Red Fort simulator on web).

Backed by a two-tier cache in Supabase PostGIS to serve repeat landmark queries with low latency.

Smart Commute & Proximity Road Alerts (/api/v1/commute)

Combines real-time weather conditions with Haversine distance calculations to recommend Walk, Metro Transit, or Auto/Cab options.

Queries PostGIS within a 5 km radius for active crowdsourced alerts (waterlogging, traffic, roadblocks) with live upvote support.

AR Landmark Scanner (/api/v1/ar-scanner)

Uses device camera feed and compass bearing to identify nearby landmarks and overlay contextual cards.

Smart Itinerary Builder (/api/v1/itinerary)

Generates time-aware city sightseeing schedules tailored to location and pace.

Safety & Content Moderation (/api/v1/moderation)

Validates user-submitted alerts and voice queries before persistence.

Project Structure
Plaintext
ai-smart-travel-companion/
├── .github/workflows/
│   └── build-apk.yml          # Cloud Android APK build pipeline
├── backend/
│   ├── app/
│   │   ├── routers/           # audio_guide, commute, ar_scanner, itinerary, moderation
│   │   ├── services/          # weather_commute, geo_service, AI story & vision services
│   │   ├── config.py          # Environment & API key settings
│   │   ├── database.py        # Supabase PostGIS connection & spatial helpers
│   │   ├── main.py            # FastAPI app & CORS middleware
│   │   └── schemas.py         # Pydantic request/response models
│   └── requirements.txt
├── database/                  # PostGIS schema & spatial index migrations
└── mobile_flutter/
    ├── android/               # Android v2 embedding & sensor permissions
    ├── lib/
    │   └── core/config.dart   # Production Render API configuration
    ├── web/
    │   └── vercel.json        # SPA rewrite configuration for Vercel
    └── pubspec.yaml
Local Development Setup
1. Backend (FastAPI)
Bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
2. Frontend (Flutter Web & Android)
Bash
cd mobile_flutter
flutter pub get

# Run in Chrome (defaults to [https://vibemap-12bm.onrender.com](https://vibemap-12bm.onrender.com))
flutter run -d chrome

# Point to a local FastAPI instance instead:
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
Installing the Android APK
Open the GitHub Actions tab in this repository.

Select the latest completed Build Android APK run.

Download vibemap-release-apk under Artifacts, extract app-release.apk, and install it on your Android device.
'@; [System.IO.File]::WriteAllText("$PWD\README.md", $readme, [System.Text.UTF8Encoding]::new($false)); git add README.md; git commit -m "Add comprehensive README with live Vercel, Render, Swagger, and APK links"; git push origin main; if (Get-Command gh -ErrorAction SilentlyContinue) { gh repo edit SyncAnkit/vibemap --description "AI-driven smart travel companion featuring geofenced audio tours, AR landmark scanning, weather-aware commute routing, and Supabase PostGIS spatial alerts." --homepage "https://vibemap-brown.vercel.app" --add-topic "flutter,fastapi,supabase,postgis,python,travel-app,augmented-reality,github-actions,vercel,render" } else { Write-Host "README pushed! Update About manually at https://github.com/SyncAnkit/vibemap (Website: https://vibemap-brown.vercel.app)" }
