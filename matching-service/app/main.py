from fastapi import FastAPI
from .routes import router

app = FastAPI(title="Matching Service")

app.include_router(router)
