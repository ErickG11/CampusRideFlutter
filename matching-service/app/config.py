from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # Microservices URLs (Docker network)
    RIDES_SERVICE_URL: str = "http://rides-service:8002"

    # JWT
    JWT_SECRET: str
    JWT_ALG: str = "HS256"

    class Config:
        env_file = ".env"
        extra = "ignore"  # ignora variables extra si existen

settings = Settings()
