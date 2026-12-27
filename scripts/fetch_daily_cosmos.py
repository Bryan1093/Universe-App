"""Daily NASA Open API fetcher for zero-cost static JSON hosting (GitHub Actions + Pages).

Usage:
  NASA_API_KEY=your_key python scripts/fetch_daily_cosmos.py > daily_cosmos.json
"""

from __future__ import annotations

import json
import os
import urllib.parse
import urllib.request
from datetime import datetime, timezone

NASA_KEY = os.environ.get("NASA_API_KEY", "DEMO_KEY")


def fetch_json(url: str) -> dict:
    req = urllib.request.Request(url, headers={"User-Agent": "AstralisCosmosFetcher/1.0"})
    with urllib.request.urlopen(req, timeout=15) as resp:
        return json.loads(resp.read().decode("utf-8"))


def fetch_apod() -> dict | None:
    url = "https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=5"
    items = fetch_json(url)
    if not isinstance(items, list):
        items = [items]
    for data in items:
        if data.get("media_type") != "image":
            continue
        cp = (data.get("copyright") or "").strip()
        if cp and "public domain" not in cp.lower():
            continue
        return {
            "title": data.get("title", ""),
            "date": data.get("date", ""),
            "explanation": data.get("explanation", ""),
            "imageUrl": data.get("hdurl") or data.get("url", ""),
            "credit": "NASA / Public Domain (APOD)",
            "isPublicDomain": True,
        }
    return None


def fetch_library(query: str, limit: int = 8) -> list[dict]:
    encoded = urllib.parse.quote(query)
    url = f"https://images-api.nasa.gov/search?q={encoded}&media_type=image"
    data = fetch_json(url)
    items = data.get("collection", {}).get("items", [])
    results = []
    for item in items[:limit]:
        meta = (item.get("data") or [{}])[0]
        links = item.get("links") or []
        href = next((l.get("href") for l in links if l.get("href")), None)
        if not href:
            continue
        results.append(
            {
                "nasaId": meta.get("nasa_id", ""),
                "title": meta.get("title", ""),
                "description": meta.get("description", ""),
                "imageUrl": href,
                "center": meta.get("center", "NASA"),
                "dateCreated": meta.get("date_created", ""),
            }
        )
    return results


def main() -> None:
    payload = {
        "generatedAtUtc": datetime.now(timezone.utc).isoformat(),
        "apod": fetch_apod(),
        "featuredGallery": fetch_library("James Webb nebula", limit=8),
    }
    print(json.dumps(payload, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
