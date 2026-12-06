from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "AI Smart Travel & City Companion API"
    app_env: str = "development"
    database_url: str = ""
    gemini_api_key: str = ""
    openweather_api_key: str = ""
    google_maps_api_key: str = ""
    audio_cdn_base_url: str = "http://localhost:8000/static/audio"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


settings = Settings()
