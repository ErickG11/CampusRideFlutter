from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    DATABASE_URL: str
    JWT_SECRET: str
    JWT_ALGORITHM: str = "HS256"
    SEATS_SERVICE_URL: str = "http://127.0.0.1:8003"

    class Config:
        env_file = ".env"

settings = Settings()
