
import os
import httpx
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

app = FastAPI(title="BilimAI API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["*"],
)

class ChatRequest(BaseModel):
    question: str = Field(min_length=1, max_length=4000)
    subject: str = Field(default="General", max_length=100)
    language: str = Field(default="uz", pattern="^(uz|ru|en)$")

class ChatResponse(BaseModel):
    answer: str

PROMPTS = {
    "uz": "Siz BilimAI ta'lim yordamchisisiz. O'zbek tilida yoshga mos, aniq va bosqichma-bosqich tushuntiring. Bilmagan narsangizni to'qib chiqarmang.",
    "ru": "Вы образовательный помощник BilimAI. Отвечайте ясно, по возрасту и пошагово на русском языке. Не выдумывайте факты.",
    "en": "You are BilimAI, an educational assistant. Explain clearly, age-appropriately and step by step. Do not invent facts."
}

@app.get("/health")
async def health():
    return {"status": "ok", "service": "BilimAI API"}

@app.post("/chat", response_model=ChatResponse)
async def chat(payload: ChatRequest):
    api_key = os.getenv("GEMINI_API_KEY", "").strip()
    model = os.getenv("GEMINI_MODEL", "gemini-2.5-flash")

    if not api_key:
        raise HTTPException(status_code=503, detail="AI provider is not configured.")

    prompt = (
        PROMPTS[payload.language]
        + "\nFan: " + payload.subject
        + "\nSavol: " + payload.question
    )

    url = (
        "https://generativelanguage.googleapis.com/v1beta/models/"
        + model + ":generateContent"
    )

    try:
        async with httpx.AsyncClient(timeout=45) as client:
            response = await client.post(
                url,
                headers={
                    "x-goog-api-key": api_key,
                    "Content-Type": "application/json"
                },
                json={"contents": [{"parts": [{"text": prompt}]}]}
            )
            response.raise_for_status()
            data = response.json()
            answer = data["candidates"][0]["content"]["parts"][0]["text"]
            return ChatResponse(answer=answer.strip())
    except (httpx.HTTPError, KeyError, IndexError, TypeError):
        raise HTTPException(status_code=502, detail="AI provider request failed.")
