from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session
from datetime import timedelta, timezone, datetime

from .db import get_db, Base, engine
from .models import Ride
from .schemas import RideCreateRequest, RideResponse, SearchResponse
from .security import require_driver

router = APIRouter(prefix="/rides", tags=["rides"])


@router.on_event("startup")
def create_tables():
    Base.metadata.create_all(bind=engine)


def to_response(ride: Ride) -> RideResponse:
    return RideResponse(
        id=ride.id,
        driver_id=ride.driver_id,
        campus_from=ride.campus_from,
        sector_to=ride.sector_to,
        departure_time_utc=ride.departure_time_utc,
        car_brand=ride.car_brand,
        plate=ride.plate,
        seats_total=ride.seats_total,
        status=ride.status,
    )


@router.post("", response_model=RideResponse)
def create_ride(
    payload: RideCreateRequest,
    db: Session = Depends(get_db),
    user: dict = Depends(require_driver),
):
    driver_id = int(user["sub"])

    dt = payload.departure_time_utc
    if dt.tzinfo is None:
        raise HTTPException(
            status_code=422, detail="departure_time_utc must include timezone (UTC)"
        )

    ride = Ride(
        driver_id=driver_id,
        campus_from=payload.campus_from.strip(),
        sector_to=payload.sector_to.strip(),
        departure_time_utc=dt.astimezone(timezone.utc),
        car_brand=(payload.car_brand.strip() if payload.car_brand else None),
        plate=(payload.plate.strip().upper() if payload.plate else None),
        seats_total=payload.seats_total,
        status="OPEN",
    )

    db.add(ride)
    db.commit()
    db.refresh(ride)
    return to_response(ride)


@router.get("/search", response_model=SearchResponse)
def search_rides(
    campus_from: str = Query(..., min_length=2),
    sector_to: str = Query(..., min_length=2),
    target_time_utc: str = Query(..., description="ISO-8601 con zona, ej: 2026-01-07T10:00:00Z"),
    db: Session = Depends(get_db),
):
    try:
        target_dt = datetime.fromisoformat(target_time_utc.replace("Z", "+00:00"))
    except Exception:
        raise HTTPException(
            status_code=422, detail="Invalid target_time_utc format (use ISO-8601)"
        )

    if target_dt.tzinfo is None:
        raise HTTPException(status_code=422, detail="target_time_utc must include timezone (UTC)")

    target_dt = target_dt.astimezone(timezone.utc)
    window_start = target_dt - timedelta(hours=1)
    window_end = target_dt + timedelta(hours=1)

    results = (
        db.query(Ride)
        .filter(Ride.status == "OPEN")
        .filter(Ride.campus_from == campus_from.strip())
        .filter(Ride.sector_to == sector_to.strip())
        .filter(Ride.departure_time_utc >= window_start)
        .filter(Ride.departure_time_utc <= window_end)
        .order_by(Ride.departure_time_utc.asc())
        .all()
    )

    return SearchResponse(
        target_time_utc=target_dt,
        window_start_utc=window_start,
        window_end_utc=window_end,
        results=[to_response(r) for r in results],
    )


@router.patch("/{ride_id}/close", response_model=RideResponse)
def close_ride(
    ride_id: int,
    db: Session = Depends(get_db),
    user: dict = Depends(require_driver),
):
    driver_id = int(user["sub"])

    ride = db.query(Ride).filter(Ride.id == ride_id).first()
    if not ride:
        raise HTTPException(status_code=404, detail="Ride not found")

    if ride.driver_id != driver_id:
        raise HTTPException(status_code=403, detail="You can only close your own rides")

    ride.status = "CLOSED"
    db.commit()
    db.refresh(ride)
    return to_response(ride)
