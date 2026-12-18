import os
import time
from typing import Any

import httpx
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware

APP_NAME = "GoalZone API"
PROVIDER_BASE = "https://v3.football.api-sports.io"
API_KEY = os.getenv("API_SPORTS_KEY", "").strip()
CACHE_SECONDS = int(os.getenv("CACHE_SECONDS", "15"))
TIMEOUT_SECONDS = float(os.getenv("UPSTREAM_TIMEOUT_SECONDS", "12"))

app = FastAPI(title=APP_NAME, version="2.0.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("CORS_ORIGINS", "*").split(","),
    allow_credentials=False,
    allow_methods=["GET"],
    allow_headers=["*"],
)

_cache: dict[str, tuple[float, dict[str, Any]]] = {}


@app.get("/health")
async def health():
    return {
        "status": "ok",
        "service": APP_NAME,
        "provider_configured": bool(API_KEY),
    }


async def provider_get(path: str, params: dict[str, Any]) -> dict[str, Any]:
    if not API_KEY:
        raise HTTPException(status_code=503, detail="Sports API key is not configured on the server")

    key = path + "?" + "&".join(
        f"{k}={v}" for k, v in sorted(params.items()) if v is not None
    )
    now = time.monotonic()
    cached = _cache.get(key)
    if cached and now - cached[0] < CACHE_SECONDS:
        return cached[1]

    try:
        async with httpx.AsyncClient(timeout=TIMEOUT_SECONDS) as client:
            response = await client.get(
                f"{PROVIDER_BASE}/{path.lstrip('/')}",
                params={k: v for k, v in params.items() if v is not None},
                headers={"x-apisports-key": API_KEY},
            )
        if response.status_code == 429:
            raise HTTPException(status_code=429, detail="Sports provider rate limit reached")
        response.raise_for_status()
        payload = response.json()
        if not isinstance(payload, dict):
            raise HTTPException(status_code=502, detail="Invalid upstream response")
        if payload.get("errors"):
            raise HTTPException(status_code=502, detail="Sports provider returned an error")
        _cache[key] = (now, payload)
        return payload
    except HTTPException:
        raise
    except httpx.TimeoutException:
        raise HTTPException(status_code=504, detail="Sports provider timed out")
    except (httpx.HTTPError, ValueError):
        raise HTTPException(status_code=502, detail="Could not reach sports provider")


@app.get("/fixtures")
async def fixtures(
    live: str | None = Query(default=None, max_length=16),
    date: str | None = Query(default=None, pattern=r"^\d{4}-\d{2}-\d{2}$"),
    league: int | None = Query(default=None, ge=1),
    season: int | None = Query(default=None, ge=1900, le=2100),
    team: int | None = Query(default=None, ge=1),
):
    if not live and not date and not league and not team:
        raise HTTPException(status_code=400, detail="Specify live, date, league, or team")
    return await provider_get("fixtures", {
        "live": live, "date": date, "league": league, "season": season, "team": team,
    })


@app.get("/standings")
async def standings(league: int = Query(ge=1), season: int = Query(ge=1900, le=2100)):
    return await provider_get("standings", {"league": league, "season": season})


@app.get("/fixtures/events")
async def events(fixture: int = Query(ge=1)):
    return await provider_get("fixtures/events", {"fixture": fixture})


@app.get("/fixtures/statistics")
async def statistics(fixture: int = Query(ge=1)):
    return await provider_get("fixtures/statistics", {"fixture": fixture})


@app.get("/fixtures/lineups")
async def lineups(fixture: int = Query(ge=1)):
    return await provider_get("fixtures/lineups", {"fixture": fixture})


@app.get("/fixtures/headtohead")
async def headtohead(h2h: str = Query(min_length=3, max_length=32)):
    return await provider_get("fixtures/headtohead", {"h2h": h2h})


@app.get("/players/topscorers")
async def top_scorers(league: int = Query(ge=1), season: int = Query(ge=1900, le=2100)):
    return await provider_get("players/topscorers", {"league": league, "season": season})


@app.get("/teams")
async def teams(search: str = Query(min_length=2, max_length=64)):
    return await provider_get("teams", {"search": search})


@app.get("/leagues")
async def leagues(country: str | None = Query(default=None, max_length=64),
                  current: bool = True):
    return await provider_get("leagues", {"country": country, "current": current})
