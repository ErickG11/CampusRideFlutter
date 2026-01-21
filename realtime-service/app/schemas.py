from pydantic import BaseModel

class EventIn(BaseModel):
    type: str
    ride_id: int
    user_id: int
