from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health():
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json()["status"] == "ok"


def test_module1_generate_itinerary():
    resp = client.post(
        "/api/v1/itinerary/generate",
        json={
            "prompt": "4 hours near Old Delhi, historic architecture and street chai",
            "city": "New Delhi",
            "duration_mins": 240,
            "vibes": ["History", "Street Food"],
        },
    )
    assert resp.status_code == 200
    data = resp.json()
    assert len(data["waypoints"]) >= 3
    assert "offline_pack" in data


def test_module2_commute_and_live_alerts():
    resp = client.post(
        "/api/v1/commute/advice",
        json={
            "origin_lat": 28.6562,
            "origin_lng": 77.2410,
            "dest_lat": 28.6507,
            "dest_lng": 77.2334,
        },
    )
    assert resp.status_code == 200
    data = resp.json()
    assert "weather" in data
    assert len(data["options"]) == 3


def test_module3_audio_story_cache_hit_and_miss():
    # 1. Pre-seeded cache hit ($0 AI cost)
    hit = client.post(
        "/api/v1/audio-guide/story",
        json={
            "place_id": "poi_red_fort",
            "landmark_name": "Red Fort (Lal Qila)",
            "lat": 28.6562,
            "lng": 77.2410,
            "vibe_tag": "History",
        },
    )
    assert hit.status_code == 200
    assert hit.json()["cache_hit"] is True
    assert hit.json()["ai_cost_usd"] == 0.0

    # 2. New place -> cache miss, then second call -> cache hit
    payload = {
        "place_id": "poi_humayun_tomb",
        "landmark_name": "Humayun's Tomb",
        "lat": 28.5933,
        "lng": 77.2507,
        "vibe_tag": "Architecture",
    }
    miss = client.post("/api/v1/audio-guide/story", json=payload)
    assert miss.status_code == 200
    assert miss.json()["cache_hit"] is False

    second = client.post("/api/v1/audio-guide/story", json=payload)
    assert second.status_code == 200
    assert second.json()["cache_hit"] is True


def test_module4_ar_nearby_landmarks():
    resp = client.get(
        "/api/v1/ar/nearby",
        params={"lat": 28.6550, "lng": 77.2400, "heading": 220.0, "radius_m": 5000, "fov_degrees": 360},
    )
    assert resp.status_code == 200
    data = resp.json()
    assert len(data["visible_pois"]) >= 1
    assert "bearing_degrees" in data["visible_pois"][0]


def test_play_store_ai_moderation_report():
    resp = client.post(
        "/api/v1/moderation/report",
        json={
            "content_type": "audio_story",
            "reference_id": "poi_red_fort",
            "reason": "Inaccurate historical date",
        },
    )
    assert resp.status_code == 200
    assert resp.json()["status"] == "received"
