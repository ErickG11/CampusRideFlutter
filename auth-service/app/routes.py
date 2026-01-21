from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from .db import get_db, Base, engine
from .models import User
from .schemas import (
    RegisterRequest,
    LoginRequest,
    TokenResponse,
    MeResponse
)
from .security import (
    hash_password,
    verify_password,
    create_access_token,
    decode_token
)

# =========================
# Router & Security Scheme
# =========================

router = APIRouter(prefix="/auth", tags=["auth"])
bearer_scheme = HTTPBearer()

# =========================
# Startup: create tables
# =========================

@router.on_event("startup")
def create_tables():
    Base.metadata.create_all(bind=engine)

# =========================
# Register
# =========================

@router.post("/register", response_model=MeResponse)
def register(payload: RegisterRequest, db: Session = Depends(get_db)):
    exists = db.query(User).filter(User.username == payload.username).first()
    if exists:
        raise HTTPException(status_code=409, detail="Username already exists")

    user = User(
        username=payload.username,
        password_hash=hash_password(payload.password),
        role=payload.role.upper()
    )

    db.add(user)
    db.commit()
    db.refresh(user)

    return MeResponse(
        id=user.id,
        username=user.username,
        role=user.role
    )

# =========================
# Login
# =========================

@router.post("/login", response_model=TokenResponse)
def login(payload: LoginRequest, db: Session = Depends(get_db)):
    user = db.query(User).filter(User.username == payload.username).first()

    if not user or not verify_password(payload.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid credentials")

    token = create_access_token({
        "sub": str(user.id),
        "username": user.username,
        "role": user.role
    })

    return TokenResponse(access_token=token)

# =========================
# Get current user (JWT)
# =========================

@router.get("/me", response_model=MeResponse)
def me(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db)
):
    token = credentials.credentials  # JWT sin "Bearer "

    try:
        payload = decode_token(token)
    except ValueError:
        raise HTTPException(status_code=401, detail="Invalid token")

    user_id = int(payload.get("sub"))
    user = db.query(User).filter(User.id == user_id).first()

    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    return MeResponse(
        id=user.id,
        username=user.username,
        role=user.role
    )
