import httpx
from .config import settings


def get_rides_client(auth_header: str) -> httpx.Client:
    return httpx.Client(
        base_url=settings.rides_base_url,
        headers={"Authorization": auth_header},
        timeout=10.0,
    )


def get_seats_client(auth_header: str) -> httpx.Client:
    return httpx.Client(
        base_url=settings.seats_base_url,
        headers={"Authorization": auth_header},
        timeout=10.0,
    )
