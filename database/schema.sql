-- AI Smart Travel & City Companion — PostgreSQL + PostGIS Schema

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Users table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email TEXT UNIQUE NOT NULL,
    preferred_vibes TEXT[] DEFAULT ARRAY['History', 'Street Food'],
    tts_voice TEXT DEFAULT 'en-IN-Neural2-A',
    saved_routes JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Landmarks Cache (Cache-First Geospatial AI Storytelling)
CREATE TABLE IF NOT EXISTS landmarks_cache (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    place_id TEXT NOT NULL,
    name TEXT NOT NULL,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    location GEOGRAPHY(POINT, 4326) GENERATED ALWAYS AS (
        ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography
    ) STORED,
    geofence_radius INTEGER DEFAULT 100,
    vibe_tag TEXT NOT NULL DEFAULT 'History',
    story_text TEXT NOT NULL,
    audio_url TEXT,
    historical_year TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (place_id, vibe_tag)
);

CREATE INDEX IF NOT EXISTS idx_landmarks_location
    ON landmarks_cache USING GIST (location);

-- 3. Itineraries table
CREATE TABLE IF NOT EXISTS itineraries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    city TEXT NOT NULL,
    prompt TEXT NOT NULL,
    duration_mins INTEGER NOT NULL,
    waypoints_json JSONB NOT NULL,
    offline_pack_id TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Crowd-sourced Live Alerts (Auto-expiring micro-alerts)
CREATE TABLE IF NOT EXISTS live_alerts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    location GEOGRAPHY(POINT, 4326) GENERATED ALWAYS AS (
        ST_SetSRID(ST_MakePoint(lng, lat), 4326)::geography
    ) STORED,
    alert_type TEXT NOT NULL CHECK (alert_type IN ('traffic', 'waterlogging', 'rain', 'crowd', 'roadblock')),
    description TEXT NOT NULL,
    upvotes INTEGER DEFAULT 1,
    expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '3 hours'),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_live_alerts_location
    ON live_alerts USING GIST (location);

-- 5. AI Content Moderation Reports (Google Play AI Policy Compliance)
CREATE TABLE IF NOT EXISTS content_reports (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    content_type TEXT NOT NULL CHECK (content_type IN ('itinerary', 'audio_story', 'qa_response', 'ar_info')),
    reference_id TEXT NOT NULL,
    reason TEXT NOT NULL,
    details TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Helper function: Find nearby landmarks within radius_meters
CREATE OR REPLACE FUNCTION get_nearby_landmarks(
    user_lat DOUBLE PRECISION,
    user_lng DOUBLE PRECISION,
    radius_meters INTEGER DEFAULT 1000
)
RETURNS TABLE (
    place_id TEXT,
    name TEXT,
    lat DOUBLE PRECISION,
    lng DOUBLE PRECISION,
    geofence_radius INTEGER,
    vibe_tag TEXT,
    story_text TEXT,
    audio_url TEXT,
    historical_year TEXT,
    distance_meters DOUBLE PRECISION
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        lc.place_id,
        lc.name,
        lc.lat,
        lc.lng,
        lc.geofence_radius,
        lc.vibe_tag,
        lc.story_text,
        lc.audio_url,
        lc.historical_year,
        ST_Distance(
            lc.location,
            ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography
        ) AS distance_meters
    FROM landmarks_cache lc
    WHERE ST_DWithin(
        lc.location,
        ST_SetSRID(ST_MakePoint(user_lng, user_lat), 4326)::geography,
        radius_meters
    )
    ORDER BY distance_meters ASC;
END;
$$ LANGUAGE plpgsql;
