from pydantic import BaseModel, Field

class InitSeatsRequest(BaseModel):
    ride_id: int = Field(..., ge=1)
    seats_total: int = Field(..., ge=1)

class SeatStateResponse(BaseModel):
    ride_id: int
    seats_total: int
    seats_left: int
    status: str

class ReserveResponse(BaseModel):
    ride_id: int
    seats_left: int

class ReleaseResponse(BaseModel):
    ride_id: int
    seats_left: int
