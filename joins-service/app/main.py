from fastapi import FastAPI
from .routes import router

app = FastAPI(title="CampusRide Joins Service")
app.include_router(router)

@app.get("/")
def root():
    return {"service": "joins-service", "status": "ok"}
