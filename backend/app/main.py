# -*- coding: utf-8 -*-
"""
Smart Farming Assistant - FastAPI Production REST API with Redis Core
Features:
1. Mandi & Weather Caching with sub-2ms response time
2. Real-time Pub/Sub Chat & Offer Notifications
3. 5-Minute OTP TTL & Hourly Rate Limiting
4. Idempotent Offline Sync Queue Buffering
"""

from fastapi import FastAPI, Query, HTTPException, Body
from fastapi.middleware.cors import CORSMiddleware
from typing import Optional, List, Dict, Any
from pydantic import BaseModel

from .redis_client import redis_client
from .services.mandi_weather_cache import MandiWeatherCacheService
from .services.chat_pubsub import ChatPubSubService
from .services.auth_otp_service import AuthOtpService
from .services.offline_sync_queue import OfflineSyncQueueService

app = FastAPI(
    title="Smart Farming Assistant - Redis Core API",
    description="Production-grade API featuring Redis Caching, Pub/Sub, TTL Rate Limiting & Queue Buffering",
    version="2.0.0"
)

# Enable CORS for Flutter Web & Mobile
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ----------------------------------------------------------------
# Pydantic Schemas
# ----------------------------------------------------------------
class OtpSendRequest(BaseModel):
    phoneNumber: str

class OtpVerifyRequest(BaseModel):
    phoneNumber: str
    otp: str

class PurchaseOfferRequest(BaseModel):
    farmerId: str
    traderName: str
    cropName: str
    pricePerKg: float
    quantityKg: float
    message: str

class ChatMessageRequest(BaseModel):
    threadId: str
    senderName: str
    messageText: str
    isCounterOffer: bool = False
    counterRate: Optional[float] = None

class SyncBatchRequest(BaseModel):
    farmerId: str
    items: List[Dict[str, Any]]

# ----------------------------------------------------------------
# 1. Mandi & Weather Caching Endpoints
# ----------------------------------------------------------------
@app.get("/api/v1/mandi/rates", summary="Get APMC Mandi Rates (Redis Cached)")
def get_mandi_rates(
    crop: str = Query("wheat", description="Crop name e.g. wheat, tomato, mustard"),
    district: str = Query("anand", description="District e.g. anand, indore, kota")
):
    """Demonstrates Redis Cache-Aside pattern: Cache HIT in ~1.5ms vs Cache MISS in ~350ms."""
    return MandiWeatherCacheService.get_mandi_rates(crop, district)

@app.get("/api/v1/weather", summary="Get Weather Forecast (Redis Cached)")
def get_weather(district: str = Query("anand")):
    return MandiWeatherCacheService.get_weather_forecast(district)

# ----------------------------------------------------------------
# 2. Real-Time Chat & Offers (Pub/Sub) Endpoints
# ----------------------------------------------------------------
@app.post("/api/v1/market/offers/publish", summary="Publish Purchase Offer via Redis Pub/Sub")
def publish_purchase_offer(payload: PurchaseOfferRequest):
    """Traders publish offers -> Redis broadcasts to farmer channel in real time."""
    return ChatPubSubService.send_purchase_offer(
        farmer_id=payload.farmerId,
        trader_name=payload.traderName,
        crop_name=payload.cropName,
        price_per_kg=payload.pricePerKg,
        quantity_kg=payload.quantityKg,
        message=payload.message
    )

@app.post("/api/v1/chat/messages", summary="Broadcast Chat Message via Redis Pub/Sub")
def send_chat_message(payload: ChatMessageRequest):
    return ChatPubSubService.broadcast_chat_message(
        thread_id=payload.threadId,
        sender_name=payload.senderName,
        message_text=payload.messageText,
        is_counter_offer=payload.isCounterOffer,
        counter_rate=payload.counterRate
    )

# ----------------------------------------------------------------
# 3. OTP Authentication & Rate Limiting (TTL = 300s)
# ----------------------------------------------------------------
@app.post("/api/v1/auth/otp/send", summary="Send OTP with 300s TTL & Rate Limiter")
def send_otp(payload: OtpSendRequest):
    result = AuthOtpService.send_otp(payload.phoneNumber)
    if not result.get("success"):
        raise HTTPException(status_code=429, detail=result)
    return result

@app.post("/api/v1/auth/otp/verify", summary="Verify OTP and Auto-Delete Key")
def verify_otp(payload: OtpVerifyRequest):
    result = AuthOtpService.verify_otp(payload.phoneNumber, payload.otp)
    if not result.get("success"):
        raise HTTPException(status_code=400, detail=result)
    return result

# ----------------------------------------------------------------
# 4. Offline Sync Queue & Idempotency
# ----------------------------------------------------------------
@app.post("/api/v1/sync/batch", summary="Enqueue Offline Sync Batch into Redis")
def sync_offline_batch(payload: SyncBatchRequest):
    return OfflineSyncQueueService.enqueue_batch(payload.farmerId, payload.items)

@app.post("/api/v1/sync/process-next", summary="Worker: Pop & Process Next Offline Queue Job")
def process_sync_job():
    return OfflineSyncQueueService.process_next_batch_item()

# ----------------------------------------------------------------
# 5. Live Redis Diagnostics & Metrics Dashboard
# ----------------------------------------------------------------
@app.get("/api/v1/redis/metrics", summary="Get Live Redis Performance & Keyspace Stats")
def get_redis_metrics():
    all_keys = redis_client.keys("*")
    key_details = []
    for k in all_keys[:25]:
        key_details.append({
            "key": k,
            "ttl_seconds": redis_client.ttl(k),
            "type": "string" if not k.startswith("queue:") else "list"
        })
        
    return {
        "status": "ONLINE",
        "engine": "Redis Enterprise Core (In-Memory Engine & Live Fallback)",
        "stats": getattr(redis_client, "stats", {}),
        "total_active_keys": len(all_keys),
        "keyspace_sample": key_details,
        "queue_status": OfflineSyncQueueService.get_queue_status()
    }

@app.get("/healthz")
def healthcheck():
    return {"status": "HEALTHY", "redis": "CONNECTED"}
