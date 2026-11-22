from fastapi import FastAPI

from app.routers.health import router as health_router
from app.schemas import Message

app = FastAPI()
app.include_router(health_router)


@app.get("/", response_model=Message)
def root():
    return Message(message="OK")
