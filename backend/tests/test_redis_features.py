# -*- coding: utf-8 -*-
"""
Automated Test Suite for Redis Services
Verifies:
1. Mandi & Weather Cache (Cache Miss vs Cache Hit latency drop)
2. Real-time Pub/Sub Notifications
3. 5-Minute OTP TTL, Replay Protection, & Hourly Rate Limiter
4. Idempotent Offline Sync Queue with deduplication
"""

import time
import sys
import os

# Add backend directory to sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

from app.redis_client import redis_client
from app.services.mandi_weather_cache import MandiWeatherCacheService
from app.services.chat_pubsub import ChatPubSubService
from app.services.auth_otp_service import AuthOtpService
from app.services.offline_sync_queue import OfflineSyncQueueService

def run_all_tests():
    print("=" * 60)
    print("🚀 RUNNING REDIS INTEGRATION TEST SUITE")
    print("=" * 60)
    redis_client.flushall()

    # -------------------------------------------------------------
    # TEST 1: Mandi & Weather Caching
    # -------------------------------------------------------------
    print("\n[TEST 1] Mandi Rates Caching (Cache Miss vs Cache Hit)...")
    
    # 1st call: Cache Miss (Simulates slow database)
    miss_res = MandiWeatherCacheService.get_mandi_rates("wheat", "anand")
    print(f"  -> First call: {miss_res['source']} in {miss_res['response_time_ms']}ms")
    assert "MISS" in miss_res['source'], "First call must be a Cache MISS"
    assert miss_res['response_time_ms'] > 200, "First call should simulate DB latency"

    # 2nd call: Cache Hit (Instant from Redis)
    hit_res = MandiWeatherCacheService.get_mandi_rates("wheat", "anand")
    print(f"  -> Second call: {hit_res['source']} in {hit_res['response_time_ms']}ms (TTL: {hit_res['ttl_remaining_seconds']}s)")
    assert "HIT" in hit_res['source'], "Second call must be a Cache HIT"
    assert hit_res['response_time_ms'] < 10, "Redis cache hit must be sub-10ms!"
    assert hit_res['ttl_remaining_seconds'] > 3500, "TTL must be close to 3600s"
    print("  ✅ Mandi Cache Test PASSED! Latency dropped by 99%!")

    # -------------------------------------------------------------
    # TEST 2: Real-time Pub/Sub Chat & Offer Notifications
    # -------------------------------------------------------------
    print("\n[TEST 2] Real-time Pub/Sub Chat & Offer Notifications...")
    received_offers = []

    def mock_farmer_listener(message):
        received_offers.append(message)

    # Farmer subscribes to notifications
    ChatPubSubService.subscribe_farmer_notifications("farmer_101", mock_farmer_listener)

    # Trader publishes an offer
    pub_res = ChatPubSubService.send_purchase_offer(
        farmer_id="farmer_101",
        trader_name="Kisan Agro Traders",
        crop_name="Sharbati Wheat",
        price_per_kg=29.0,
        quantity_kg=500.0,
        message="Farm gate pickup this Saturday"
    )
    print(f"  -> Published offer to channel: {pub_res['channel']}")
    for _ in range(30):
        if len(received_offers) >= 1:
            break
        time.sleep(0.02)
    assert len(received_offers) == 1, "Farmer subscriber must receive published offer instantly"
    assert "Kisan Agro Traders" in str(received_offers[0])
    print("  ✅ Real-time Pub/Sub Test PASSED! Instant notification delivered!")

    # -------------------------------------------------------------
    # TEST 3: OTP Auto-Expiry (TTL = 300s) & Rate Limiting
    # -------------------------------------------------------------
    print("\n[TEST 3] OTP Expiry (TTL=300s), Single-Use Deletion & Rate Limiting...")
    test_phone = "9876543210"

    # Send 1st OTP
    otp_res1 = AuthOtpService.send_otp(test_phone)
    print(f"  -> Sent OTP 1: Code={otp_res1['otp_code']}, TTL={otp_res1['ttl_seconds']}s")
    assert otp_res1['success'] is True
    assert otp_res1['ttl_seconds'] == 300
    assert redis_client.ttl(f"otp:{test_phone}") <= 300

    # Verify correct OTP
    verify_res = AuthOtpService.verify_otp(test_phone, otp_res1['otp_code'])
    print(f"  -> Verified OTP: {verify_res['message']} (Session: {verify_res.get('session_token')[:12]}...)")
    assert verify_res['success'] is True

    # Replay attack prevention: Second verification attempt must fail (Single-use deletion)
    replay_res = AuthOtpService.verify_otp(test_phone, otp_res1['otp_code'])
    print(f"  -> Replay check: {replay_res['message']}")
    assert replay_res['success'] is False, "Replay verification must be blocked"

    # Test Rate Limiting (Attempt 2, 3, 4)
    AuthOtpService.send_otp(test_phone) # attempt 2
    AuthOtpService.send_otp(test_phone) # attempt 3
    blocked_res = AuthOtpService.send_otp(test_phone) # attempt 4 (Blocked!)
    print(f"  -> 4th attempt rate limiter result: {blocked_res['message']}")
    assert blocked_res['success'] is False
    assert blocked_res['error'] == "RATE_LIMIT_EXCEEDED"
    print("  ✅ OTP Security & Rate Limiting Test PASSED! Max 3 attempts enforced.")

    # -------------------------------------------------------------
    # TEST 4: Offline Sync Queue & Idempotency
    # -------------------------------------------------------------
    print("\n[TEST 4] Offline Sync Queue & Idempotency Deduplication...")
    sync_items = [
        {"uniqueId": "uuid-sync-001", "type": "chat", "text": "Deal accepted"},
        {"uniqueId": "uuid-sync-002", "type": "diagnosis", "crop": "Tomato"},
        {"uniqueId": "uuid-sync-001", "type": "chat", "text": "Duplicate submission"} # Duplicate!
    ]

    queue_res = OfflineSyncQueueService.enqueue_batch("farmer_101", sync_items)
    print(f"  -> Submitted: {queue_res['total_submitted']}, Enqueued: {queue_res['enqueued_count']}, Skipped Duplicates: {queue_res['skipped_duplicates_count']}")
    assert queue_res['enqueued_count'] == 2, "Only 2 unique items should be enqueued"
    assert queue_res['skipped_duplicates_count'] == 1, "Duplicate UUID must be skipped"

    # Worker processing
    job1 = OfflineSyncQueueService.process_next_batch_item()
    print(f"  -> Worker processed item: {job1['job']['item_uuid']}, remaining: {job1['remaining_in_queue']}")
    assert job1['status'] == "PROCESSED_SUCCESSFULLY"
    assert job1['remaining_in_queue'] == 1

    job2 = OfflineSyncQueueService.process_next_batch_item()
    assert job2['remaining_in_queue'] == 0

    empty_job = OfflineSyncQueueService.process_next_batch_item()
    assert empty_job['status'] == "EMPTY_QUEUE"
    print("  ✅ Offline Sync Queue & Idempotency Test PASSED!")

    print("\n" + "=" * 60)
    print("🎉 ALL 4 REDIS USE CASES TESTED AND VERIFIED SUCCESSFULLY!")
    print("=" * 60)

if __name__ == "__main__":
    run_all_tests()
