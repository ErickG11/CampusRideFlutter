from pydantic import BaseModel
from datetime import datetime

class MatchRequest(BaseModel):
    origin: str
    destination: str
    departure_time: datetime
    window_minutes: int = 60
