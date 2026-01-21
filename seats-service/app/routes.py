from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import text

from .db import Base, engine, get_db
from .models import SeatState
from .schemas import InitSeatsRequest, SeatStateResponse, ReserveResponse, ReleaseResponse
from .security import get_current_user

router = APIRouter(prefix="/seats", tags=["seats"])


@router.on_event("startup")
def create_tables():
    Base.metadata.create_all(bind=engine)


@router.post("/init", response_model=SeatStateResponse)
def init_seats(payload: InitSeatsRequest, db: Session = Depends(get_db), user=Depends(get_current_user)):
    # idempotente: si ya existe, devuelve el estado actual
    existing = db.query(SeatState).filter(SeatState.ride_id == payload.ride_id).first()
    if existing:
        return SeatStateResponse(
            ride_id=existing.ride_id,
            seats_total=existing.seats_total,
            seats_left=existing.seats_left,
            status=existing.status,
        )

    state = SeatState(
        ride_id=payload.ride_id,
        seats_total=payload.seats_total,
        seats_left=payload.seats_total,
        status="OPEN"
    )
    db.add(state)
    db.commit()
    db.refresh(state)

    return SeatStateResponse(
        ride_id=state.ride_id,
        seats_total=state.seats_total,
        seats_left=state.seats_left,
        status=state.status,
    )


@router.get("/{ride_id}", response_model=SeatStateResponse)
def get_state(ride_id: int, db: Session = Depends(get_db), user=Depends(get_current_user)):
    state = db.query(SeatState).filter(SeatState.ride_id == ride_id).first()
    if not state:
        raise HTTPException(status_code=404, detail="Ride not found in seats")

    return SeatStateResponse(
        ride_id=state.ride_id,
        seats_total=state.seats_total,
        seats_left=state.seats_left,
        status=state.status,
    )


@router.post("/reserve/{ride_id}", response_model=ReserveResponse)
def reserve_seat(ride_id: int, db: Session = Depends(get_db), user=Depends(get_current_user)):
    # Reservar 1 asiento de forma ATÓMICA:
    # solo si status=OPEN y seats_left>0
    result = db.execute(
        text("""
            UPDATE seat_state
            SET seats_left = seats_left - 1
            WHERE ride_id = :ride_id
              AND status = 'OPEN'
              AND seats_left > 0
            RETURNING seats_left
        """),
        {"ride_id": ride_id}
    ).fetchone()

    if not result:
        # puede ser que no exista, o que ya esté cerrado, o que no haya cupos
        state = db.query(SeatState).filter(SeatState.ride_id == ride_id).first()
        if not state:
            raise HTTPException(status_code=404, detail="Ride not found in seats")
        if state.status != "OPEN":
            raise HTTPException(status_code=409, detail="Ride is closed")
        raise HTTPException(status_code=409, detail="No seats left")

    db.commit()
    seats_left = int(result[0])
    return ReserveResponse(ride_id=ride_id, seats_left=seats_left)


@router.post("/release/{ride_id}", response_model=ReleaseResponse)
def release_seat(ride_id: int, db: Session = Depends(get_db), user=Depends(get_current_user)):
    state = db.query(SeatState).filter(SeatState.ride_id == ride_id).first()
    if not state:
        raise HTTPException(status_code=404, detail="Ride not found in seats")

    if state.status != "OPEN":
        raise HTTPException(status_code=409, detail="Ride is closed")

    if state.seats_left >= state.seats_total:
        raise HTTPException(status_code=409, detail="Seats already full")

    state.seats_left += 1
    db.commit()
    db.refresh(state)

    return ReleaseResponse(ride_id=ride_id, seats_left=state.seats_left)


@router.patch("/{ride_id}/close", response_model=SeatStateResponse)
def close_seats(ride_id: int, db: Session = Depends(get_db), user=Depends(get_current_user)):
    state = db.query(SeatState).filter(SeatState.ride_id == ride_id).first()
    if not state:
        raise HTTPException(status_code=404, detail="Ride not found in seats")

    state.status = "CLOSED"
    db.commit()
    db.refresh(state)

    return SeatStateResponse(
        ride_id=state.ride_id,
        seats_total=state.seats_total,
        seats_left=state.seats_left,
        status=state.status,
    )
