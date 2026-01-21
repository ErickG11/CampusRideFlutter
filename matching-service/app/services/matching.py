import httpx
from fastapi import HTTPException
from datetime import datetime, timezone
from app.config import settings


def to_iso_z(dt: datetime) -> str:
    """
    Convierte datetime a ISO-8601 con Z (UTC).
    Evita casos inválidos tipo: ...+00:00Z
    """
    # si viene naive, asume UTC
    if dt.tzinfo is None:
        dt = dt.replace(tzinfo=timezone.utc)

    dt_utc = dt.astimezone(timezone.utc)
    return dt_utc.isoformat().replace("+00:00", "Z")


async def find_matches(
    origin: str,
    destination: str,
    departure_time: datetime,
    window_minutes: int,
    token: str
):
    headers = {"Authorization": f"Bearer {token}"}

    params = {
        # 👇 usa los nombres que tu Rides Service realmente espera.
        # Si en Swagger de rides/search te sale campus_from y sector_to, déjalo así:
        "campus_from": origin,
        "sector_to": destination,

        # ✅ nombre correcto (Rides lo está validando así)
        "target_time_utc": to_iso_z(departure_time),

        # ✅ te faltaba enviarlo
        "window_minutes": window_minutes
    }

    async with httpx.AsyncClient(timeout=10) as client:
        r = await client.get(
            f"{settings.RIDES_SERVICE_URL}/rides/search",
            params=params,
            headers=headers
        )

    if r.status_code != 200:
        raise HTTPException(
            status_code=502,
            detail=f"rides-service error: {r.text}"
        )

    data = r.json()

    # Si tu rides devuelve {"results":[...]} perfecto:
    rides = data.get("results", data if isinstance(data, list) else [])

    matches = []
    for ride in rides:
        matches.append({
            "ride_id": ride.get("id"),
            "driver_id": ride.get("driver_id"),
            "departure_time": ride.get("departure_time_utc"),
            "price": ride.get("price"),
            "status": ride.get("status"),
        })

    return matches
