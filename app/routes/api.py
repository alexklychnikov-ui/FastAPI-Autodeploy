from fastapi import APIRouter
from pydantic import BaseModel

router = APIRouter()


class Item(BaseModel):
    name: str
    description: str | None = None
    price: float


@router.get("/items")
async def get_items():
    return {"items": []}


@router.post("/items")
async def create_item(item: Item):
    return {"message": "Item created", "item": item}

