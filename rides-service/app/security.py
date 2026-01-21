from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from jose import jwt, JWTError
from .config import settings

bearer_scheme = HTTPBearer()


def decode_token(token: str) -> dict:
    # Seguridad extra: limpia "Bearer " si llega mal
    if token.lower().startswith("bearer "):
        token = token.split(" ", 1)[1].strip()

    try:
        return jwt.decode(
            token,
            settings.JWT_SECRET,
            algorithms=[settings.JWT_ALGORITHM],
        )
    except JWTError:
        raise ValueError("Invalid token")


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
) -> dict:
    token = credentials.credentials  # ← AQUÍ viene solo el token, sin Bearer
    try:
        payload = decode_token(token)
    except ValueError:
        raise HTTPException(status_code=401, detail="Invalid token")

    if "sub" not in payload or "role" not in payload:
        raise HTTPException(status_code=401, detail="Invalid token payload")

    return payload


def require_driver(user: dict = Depends(get_current_user)) -> dict:
    if user.get("role") != "DRIVER":
        raise HTTPException(status_code=403, detail="Driver role required")
    return user
