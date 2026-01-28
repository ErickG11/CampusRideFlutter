from fastapi import APIRouter, Depends, HTTPException, status, Request
from sqlalchemy.orm import Session
import httpx
from datetime import datetime, timedelta

from .db import get_db
from .models import Ride
from .schemas import (
    RideCreateRequest,
    RideResponse,
    SearchResponse,
    MyRidesResponse,
)
from .security import get_current_user
from .config import settings

router = APIRouter(prefix="/rides", tags=["rides"])


# -------------------------
# Helpers
# -------------------------
def _extract_token(request: Request) -> str:
    auth = request.headers.get("Authorization")
    if not auth or not auth.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Authorization header missing")
    return auth.split(" ", 1)[1].strip()


async def seats_init(ride_id: int, seats_total: int, token: str) -> None:
    """
    Crea el registro en seats-service para que luego reserve/release funcione.
    """
    url = f"{settings.SEATS_SERVICE_URL}/seats/init"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.post(
            url,
            json={"ride_id": ride_id, "seats_total": seats_total},
            headers={"Authorization": f"Bearer {token}"},
        )

    if r.status_code not in (200, 201):
        raise HTTPException(status_code=502, detail=f"seats-service init error: {r.text}")


def _get_driver_id(user: dict) -> int:
    sub = user.get("sub")

    # Caso 1: sub ya es int
    if isinstance(sub, int):
        return sub

    # Caso 2: sub es string numérico: "4"
    if isinstance(sub, str) and sub.isdigit():
        return int(sub)

    # Caso 3: usa claim alterno si lo tienes
    uid = user.get("user_id") or user.get("id")
    if uid is not None and str(uid).isdigit():
        return int(uid)

    raise HTTPException(
        status_code=401,
        detail="Invalid token payload: user id not found (sub/user_id)",
    )


def _parse_iso_datetime(value: str) -> datetime:
    """
    Acepta:
      - 2026-01-21T19:35:25.876Z
      - 2026-01-21T19:35:25+00:00
      - 2026-01-21T19:35:25
    """
    try:
        if value.endswith("Z"):
            return datetime.fromisoformat(value.replace("Z", "+00:00"))
        return datetime.fromisoformat(value)
    except Exception:
        raise HTTPException(status_code=422, detail="Invalid target_time_utc format (use ISO-8601)")


# -------------------------
# POST /rides  (Create Ride)
# -------------------------
@router.post("", response_model=RideResponse, status_code=status.HTTP_201_CREATED)
async def create_ride(
    payload: RideCreateRequest,
    request: Request,
    user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    token = _extract_token(request)
    driver_id = _get_driver_id(user)

    # 1) Guardar la ride en DB
    ride = Ride(
        driver_id=driver_id,
        campus_from=payload.campus_from,
        sector_to=payload.sector_to,
        departure_time_utc=payload.departure_time_utc,
        car_brand=payload.car_brand,
        plate=payload.plate,
        seats_total=payload.seats_total,
        status="OPEN",
    )

    db.add(ride)
    db.commit()
    db.refresh(ride)

    # 2) Inicializar seats para esta ride
    await seats_init(
        ride_id=ride.id,
        seats_total=payload.seats_total,
        token=token,
    )

    return ride


# -------------------------
# GET /rides/search
# -------------------------
@router.get("/search", response_model=SearchResponse)
async def search_rides(
    campus_from: str,
    sector_to: str,
    target_time_utc: str,
    request: Request,
    user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    target_dt = _parse_iso_datetime(target_time_utc)

    # Ventana ±1 hora
    window_start = target_dt - timedelta(hours=1)
    window_end = target_dt + timedelta(hours=1)

    rides = (
        db.query(Ride)
        .filter(Ride.campus_from == campus_from)
        .filter(Ride.sector_to == sector_to)
        .filter(Ride.status == "OPEN")
        .filter(Ride.departure_time_utc >= window_start)
        .filter(Ride.departure_time_utc <= window_end)
        .order_by(Ride.departure_time_utc.asc())
        .all()
    )

    return {
        "target_time_utc": target_dt,
        "window_start_utc": window_start,
        "window_end_utc": window_end,
        "results": rides,
    }


# -------------------------
# PATCH /rides/{ride_id}/close
# -------------------------
@router.patch("/{ride_id}/close", response_model=RideResponse)
async def close_ride(
    ride_id: int,
    request: Request,
    user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    driver_id = _get_driver_id(user)

    ride = db.query(Ride).filter(Ride.id == ride_id).first()
    if not ride:
        raise HTTPException(status_code=404, detail="Ride not found")

    if ride.driver_id != driver_id:
        raise HTTPException(status_code=403, detail="Not allowed")

    ride.status = "CLOSED"
    db.commit()
    db.refresh(ride)
    return ride


# -------------------------
# GET /rides/mine  (Mis rutas)
# -------------------------
@router.get("/mine", response_model=MyRidesResponse)
async def my_rides(
    request: Request,
    user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    driver_id = _get_driver_id(user)

    rides = (
        db.query(Ride)
        .filter(Ride.driver_id == driver_id)
        .order_by(Ride.id.desc())
        .all()
    )

    return {"results": rides}
