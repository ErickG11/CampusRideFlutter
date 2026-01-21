from sqlalchemy import Column, Integer, String, DateTime
from datetime import datetime, timezone
from .db import Base


class Ride(Base):
    __tablename__ = "rides"

    id = Column(Integer, primary_key=True, index=True)

    driver_id = Column(Integer, index=True, nullable=False)

    campus_from = Column(String(60), nullable=False, index=True)
    sector_to = Column(String(60), nullable=False, index=True)

    departure_time_utc = Column(DateTime(timezone=True), nullable=False, index=True)

    car_brand = Column(String(60), nullable=True)
    plate = Column(String(20), nullable=True)

    seats_total = Column(Integer, nullable=False)

    status = Column(String(10), nullable=False, default="OPEN", index=True)

    created_at_utc = Column(
        DateTime(timezone=True),
        nullable=False,
        default=lambda: datetime.now(timezone.utc),
    )
