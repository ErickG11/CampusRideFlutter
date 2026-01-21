from sqlalchemy import Column, Integer, String, DateTime, func, UniqueConstraint
from .db import Base

class Join(Base):
    __tablename__ = "joins"
    __table_args__ = (
        UniqueConstraint("ride_id", "user_id", name="uq_join_ride_user"),
    )

    id = Column(Integer, primary_key=True, index=True)
    ride_id = Column(Integer, nullable=False, index=True)
    user_id = Column(Integer, nullable=False, index=True)
    status = Column(String(20), nullable=False, default="ACTIVE")  # ACTIVE | CANCELED
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
