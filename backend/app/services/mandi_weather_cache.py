# -*- coding: utf-8 -*-
"""
USE CASE 1: Mandi Rates & Weather Caching in Redis
- High throughput, sub-2ms response time
- Auto-expires via TTL (3600s for Mandi, 1800s for Weather)
- Cache-Aside Pattern
"""

import time
import json
from typing import Dict, Any
from ..redis_client import redis_client
from ..config import MANDI_CACHE_TTL, WEATHER_CACHE_TTL

# Mock APMC Mandi database for simulation when cache misses
MOCK_MANDI_DB = {
    ("wheat", "anand"): {"crop": "Sharbati Wheat", "district": "Anand, Gujarat", "min_price": 2700, "max_price": 2950, "modal_price": 2850, "unit": "Quintal", "arrivals": "450 Bags", "updated_at": "Today 08:30 AM"},
    ("wheat", "indore"): {"crop": "Durum Malvi Wheat", "district": "Indore, MP", "min_price": 2900, "max_price": 3200, "modal_price": 3100, "unit": "Quintal", "arrivals": "1200 Bags", "updated_at": "Today 08:00 AM"},
    ("tomato", "anand"): {"crop": "Hybrid Tomato", "district": "Anand, Gujarat", "min_price": 3200, "max_price": 4000, "modal_price": 3800, "unit": "Quintal", "arrivals": "800 Crates", "updated_at": "Today 07:45 AM"},
    ("mustard", "kota"): {"crop": "Yellow Mustard (Rai)", "district": "Kota, Rajasthan", "min_price": 5200, "max_price": 5600, "modal_price": 5400, "unit": "Quintal", "arrivals": "950 Bags", "updated_at": "Today 09:15 AM"},
    ("potato", "patna"): {"crop": "Kufri Jyoti Potato", "district": "Patna, Bihar", "min_price": 1400, "max_price": 1800, "modal_price": 1650, "unit": "Quintal", "arrivals": "2100 Bags", "updated_at": "Today 08:00 AM"},
}

MOCK_WEATHER_DB = {
    "anand": {"district": "Anand, Gujarat", "temp_c": 28.5, "condition": "Sunny & Clear", "humidity": 52, "rainfall_prob": "5%", "wind_kmh": 12, "advisory": "Ideal for harvesting and field drying."},
    "indore": {"district": "Indore, MP", "temp_c": 26.0, "condition": "Partly Cloudy", "humidity": 58, "rainfall_prob": "15%", "wind_kmh": 14, "advisory": "Good weather for foliar spray in evening."},
    "kota": {"district": "Kota, Rajasthan", "temp_c": 29.2, "condition": "Dry & Sunny", "humidity": 44, "rainfall_prob": "0%", "wind_kmh": 9, "advisory": "Irrigate light fields in morning."}
}

class MandiWeatherCacheService:
    
    @staticmethod
    def get_mandi_rates(crop: str, district: str) -> Dict[str, Any]:
        crop_clean = crop.lower().strip()
        dist_clean = district.lower().strip()
        cache_key = f"cache:mandi:{crop_clean}:{dist_clean}"
        
        start_time = time.time()
        
        # 1. Check Redis Cache
        cached_data = redis_client.get(cache_key)
        if cached_data:
            elapsed_ms = round((time.time() - start_time) * 1000, 2)
            ttl_remaining = redis_client.ttl(cache_key)
            data = json.loads(cached_data) if isinstance(cached_data, str) else cached_data
            return {
                "source": "REDIS_CACHE (Cache HIT)",
                "response_time_ms": elapsed_ms,
                "ttl_remaining_seconds": ttl_remaining,
                "data": data
            }
            
        # 2. Cache Miss: Fetch from slow APMC Database / Govt Portal
        time.sleep(0.35) # Simulating network/DB roundtrip (350ms)
        data = MOCK_MANDI_DB.get((crop_clean, dist_clean)) or {
            "crop": crop.capitalize(),
            "district": district.capitalize(),
            "min_price": 2500,
            "max_price": 2800,
            "modal_price": 2650,
            "unit": "Quintal",
            "arrivals": "500 Bags",
            "updated_at": "Today"
        }
        
        # 3. Store in Redis with TTL = 3600s
        redis_client.setex(cache_key, MANDI_CACHE_TTL, json.dumps(data))
        elapsed_ms = round((time.time() - start_time) * 1000, 2)
        
        return {
            "source": "APMC_DATABASE (Cache MISS -> Stored in Redis)",
            "response_time_ms": elapsed_ms,
            "ttl_remaining_seconds": MANDI_CACHE_TTL,
            "data": data
        }

    @staticmethod
    def get_weather_forecast(district: str) -> Dict[str, Any]:
        dist_clean = district.lower().strip()
        cache_key = f"cache:weather:{dist_clean}"
        
        start_time = time.time()
        cached_data = redis_client.get(cache_key)
        if cached_data:
            elapsed_ms = round((time.time() - start_time) * 1000, 2)
            ttl_remaining = redis_client.ttl(cache_key)
            data = json.loads(cached_data) if isinstance(cached_data, str) else cached_data
            return {
                "source": "REDIS_CACHE (Cache HIT)",
                "response_time_ms": elapsed_ms,
                "ttl_remaining_seconds": ttl_remaining,
                "data": data
            }
            
        # Cache Miss
        time.sleep(0.30)
        data = MOCK_WEATHER_DB.get(dist_clean) or {
            "district": district.capitalize(),
            "temp_c": 27.0,
            "condition": "Clear Sky",
            "humidity": 50,
            "rainfall_prob": "10%",
            "wind_kmh": 10,
            "advisory": "Normal weather."
        }
        
        redis_client.setex(cache_key, WEATHER_CACHE_TTL, json.dumps(data))
        elapsed_ms = round((time.time() - start_time) * 1000, 2)
        return {
            "source": "METEOROLOGY_API (Cache MISS -> Stored in Redis)",
            "response_time_ms": elapsed_ms,
            "ttl_remaining_seconds": WEATHER_CACHE_TTL,
            "data": data
        }
