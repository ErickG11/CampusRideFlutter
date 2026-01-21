from fastapi import FastAPI
from .routes import router as auth_router

app = FastAPI(title="CampusRide Auth Service")
from .config import settings

print("AUTH JWT_SECRET len:", len(settings.JWT_SECRET))
print("AUTH JWT_ALGORITHM:", settings.JWT_ALGORITHM)

app.include_router(auth_router)
