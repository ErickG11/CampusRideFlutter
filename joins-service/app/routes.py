from fastapi import APIRouter, Depends, HTTPException, status, Request
from sqlalchemy.orm import Session
from sqlalchemy.exc import IntegrityError
import httpx

from .db import Base, engine, get_db
from .models import Join
from .schemas import JoinCreateRequest, JoinResponse
from .security import get_current_user
from .config import settings

router = APIRouter(prefix="/joins", tags=["joins"])


# ---------- Startup ----------
@router.on_event("startup")
def create_tables():
    Base.metadata.create_all(bind=engine)


# ---------- Seats calls ----------
async def seats_reserve(ride_id: int, token: str):
    url = f"{settings.SEATS_SERVICE_URL}/seats/reserve/{ride_id}"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.post(url, headers={"Authorization": f"Bearer {token}"})

    if r.status_code != 200:
        raise HTTPException(status_code=409, detail=f"Seats reserve failed: {r.text}")


async def seats_release(ride_id: int, token: str):
    url = f"{settings.SEATS_SERVICE_URL}/seats/release/{ride_id}"
    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.post(url, headers={"Authorization": f"Bearer {token}"})

    if r.status_code != 200:
        raise HTTPException(status_code=409, detail=f"Seats release failed: {r.text}")


# ---------- Realtime notification ----------
async def notify_realtime(event: dict):
    # ✅ Importante: realtime NO debe tumbar el join si falla (solo warning)
    try:
        async with httpx.AsyncClient(timeout=5) as client:
            await client.post(f"{settings.REALTIME_SERVICE_URL}/event", json=event)
    except Exception as e:
        # No lanzamos error; el join ya es válido
        print(f"[WARN] Realtime notify failed: {e}")


# ---------- Create Join ----------
@router.post("", response_model=JoinResponse, status_code=status.HTTP_201_CREATED)
async def create_join(
    payload: JoinCreateRequest,
    request: Request,
    user=Depends(get_current_user),
    db: Session = Depends(get_db),
):
    user_id = int(user["sub"])

    # 🔐 Extraer token REAL del header
    auth_header = request.headers.get("Authorization")
    if not auth_header or not auth_header.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Authorization header missing")

    token = auth_header.replace("Bearer ", "", 1).strip()

    # 1) Reservar asiento (Seats = fuente de verdad)
    await seats_reserve(payload.ride_id, token)

    # 2) Crear Join en DB
    join = Join(
        ride_id=payload.ride_id,
        user_id=user_id,
        status="ACTIVE",
    )

    try:
        db.add(join)
        db.commit()
        db.refresh(join)
    except IntegrityError:
        db.rollback()
        # rollback seat si falla DB
        await seats_release(payload.ride_id, token)
        raise HTTPException(status_code=409, detail="Join already exists")

    # 3) Notificar Realtime (no rompe si falla)
    await notify_realtime(
        {
            "type": "seat_reserved",
            "ride_id": payload.ride_id,
            "user_id": user_id,
        }
    )

    return join
