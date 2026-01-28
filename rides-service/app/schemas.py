from pydantic import BaseModel, Field, ConfigDict
from datetime import datetime
from typing import Optional, List


class RideCreateRequest(BaseModel):
    campus_from: str = Field(..., min_length=2, max_length=60)
    sector_to: str = Field(..., min_length=2, max_length=60)
    departure_time_utc: datetime

    car_brand: Optional[str] = Field(None, max_length=60)
    plate: Optional[str] = Field(None, max_length=20)

    seats_total: int = Field(..., ge=1, le=8)


class RideResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)  # ✅ para SQLAlchemy

    id: int
    driver_id: int
    campus_from: str
    sector_to: str
    departure_time_utc: datetime
    car_brand: Optional[str] = None
    plate: Optional[str] = None
    seats_total: int
    status: str


class MyRidesResponse(BaseModel):
    results: List[RideResponse]


class SearchResponse(BaseModel):
    target_time_utc: datetime
    window_start_utc: datetime
    window_end_utc: datetime
    results: List[RideResponse]
