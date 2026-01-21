from fastapi import FastAPI
from .routes import router

app = FastAPI(title="CampusRide - Seats Service")
app.include_router(router)

@app.get("/")
def root():
    return {"service": "seats-service", "status": "ok"}
