from sqlalchemy import Column, Integer, String, DateTime
from sqlalchemy.sql import func
from .db import Base

class SeatState(Base):
    __tablename__ = "seat_state"

    ride_id = Column(Integer, primary_key=True, index=True)
    seats_total = Column(Integer, nullable=False)
    seats_left = Column(Integer, nullable=False)
    status = Column(String(20), nullable=False, default="OPEN")  # OPEN | CLOSED

    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
