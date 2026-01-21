from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from .connection_manager import manager
from .schemas import EventIn

router = APIRouter(tags=["default"])

@router.websocket("/ws")
async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True:
            # si el cliente manda texto, le respondemos "pong: ..."
            msg = await websocket.receive_text()
            await websocket.send_text(f"pong: {msg}")
    except WebSocketDisconnect:
        manager.disconnect(websocket)

@router.post("/event")
async def push_event(event: EventIn):
    # Esto es lo que alimenta el WS
    payload = event.model_dump()
    await manager.broadcast_json(payload)
    return {"status": "ok", "sent_to": len(manager.active_connections)}
