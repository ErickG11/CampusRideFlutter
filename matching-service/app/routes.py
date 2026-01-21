from fastapi import APIRouter, Depends
from app.schemas import MatchRequest
from app.services.matching import find_matches
from app.security import get_user_and_token

router = APIRouter()

@router.post("/matching")
async def match_rides(
    payload: MatchRequest,
    user_and_token=Depends(get_user_and_token),
):
    _, token = user_and_token

    return await find_matches(
        origin=payload.origin,
        destination=payload.destination,
        departure_time=payload.departure_time,
        window_minutes=payload.window_minutes,
        token=token
    )
