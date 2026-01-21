from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    DATABASE_URL: str
    JWT_SECRET: str
    JWT_ALG: str = "HS256"

    SEATS_SERVICE_URL: str
    REALTIME_SERVICE_URL: str   

    class Config:
        env_file = ".env"

settings = Settings()

