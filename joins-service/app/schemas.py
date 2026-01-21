from pydantic import BaseModel, Field

class JoinCreateRequest(BaseModel):
    ride_id: int = Field(..., ge=1)

class JoinResponse(BaseModel):
    id: int
    ride_id: int
    user_id: int
    status: str

    class Config:
        from_attributes = True
