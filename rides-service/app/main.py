from fastapi import FastAPI
from .routes import router

app = FastAPI(title="CampusRide Rides Service", version="0.1.0")
app.include_router(router)

@app.get("/")
def root():
    return {"status": "rides-service ok"}
