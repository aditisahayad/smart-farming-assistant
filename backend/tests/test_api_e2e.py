# -*- coding: utf-8 -*-
"""
Full FastAPI HTTP End-to-End Integration Test (Login OTP -> API -> Redis -> Logout/Metrics)
Starts live uvicorn FastAPI server, executes real HTTP requests against all endpoints, and terminates cleanly.
"""

import subprocess
import time
import sys
import os
import requests

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
from app.redis_client import redis_client

def run_http_e2e_tests():
    # Ensure clean Redis keyspace (isolated from prior unit tests when sharing live Redis)
    redis_client.flushall()
    backend_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
    env = os.environ.copy()
    env["PYTHONPATH"] = backend_dir

    print("=" * 65)
    print("🌐 STARTING LIVE FASTAPI + REDIS HTTP E2E TEST SUITE")
    print("=" * 65)

    # Start Uvicorn server on ephemeral port 8765
    proc = subprocess.Popen(
        [sys.executable, "-m", "uvicorn", "app.main:app", "--host", "127.0.0.1", "--port", "8765"],
        cwd=backend_dir,
        env=env,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
    )

    base = "http://127.0.0.1:8765"
    try:
        # Wait for server healthcheck
        healthy = False
        for _ in range(25):
            try:
                r = requests.get(f"{base}/healthz", timeout=1)
                if r.status_code == 200 and r.json().get("status") == "HEALTHY":
                    healthy = True
                    break
            except Exception:
                time.sleep(0.3)

        assert healthy, "FastAPI server failed to become healthy in time"
        print("✅ [1/7] GET /healthz -> 200 HEALTHY (Redis Connected)")

        # 2. Auth OTP Send & Rate Limit + Verify (Login Flow)
        phone = "9876543210"
        r_otp = requests.post(f"{base}/api/v1/auth/otp/send", json={"phoneNumber": phone})
        assert r_otp.status_code == 200
        otp_data = r_otp.json()
        assert otp_data["success"] is True and otp_data["ttl_seconds"] == 300
        code = otp_data["otp_code"]
        print(f"✅ [2/7] POST /api/v1/auth/otp/send -> OTP {code} issued (TTL=300s)")

        # Verify wrong OTP rejected
        r_bad = requests.post(f"{base}/api/v1/auth/otp/verify", json={"phoneNumber": phone, "otp": "000000"})
        assert r_bad.status_code == 400

        # Verify correct OTP
        r_ok = requests.post(f"{base}/api/v1/auth/otp/verify", json={"phoneNumber": phone, "otp": code})
        assert r_ok.status_code == 200
        assert r_ok.json()["session_token"].startswith("sess_")

        # Replay check blocked
        r_replay = requests.post(f"{base}/api/v1/auth/otp/verify", json={"phoneNumber": phone, "otp": code})
        assert r_replay.status_code == 400

        # Rate limiter (2 more allowed, 4th -> HTTP 429)
        requests.post(f"{base}/api/v1/auth/otp/send", json={"phoneNumber": phone})
        requests.post(f"{base}/api/v1/auth/otp/send", json={"phoneNumber": phone})
        r_limit = requests.post(f"{base}/api/v1/auth/otp/send", json={"phoneNumber": phone})
        assert r_limit.status_code == 429
        print("✅ [3/7] POST /api/v1/auth/otp/verify & Rate Limit -> Replay blocked (400), 4th OTP blocked (429)")

        # 4. Mandi Rates & Weather Caching
        r_miss = requests.get(f"{base}/api/v1/mandi/rates", params={"crop": "wheat", "district": "anand"})
        assert r_miss.status_code == 200
        assert "MISS" in r_miss.json()["source"]

        r_hit = requests.get(f"{base}/api/v1/mandi/rates", params={"crop": "wheat", "district": "anand"})
        assert r_hit.status_code == 200
        assert "HIT" in r_hit.json()["source"]
        assert r_hit.json()["response_time_ms"] < 15

        r_w = requests.get(f"{base}/api/v1/weather", params={"district": "anand"})
        assert r_w.status_code == 200
        print(f"✅ [4/7] GET /api/v1/mandi/rates & /weather -> Cache MISS ({r_miss.json()['response_time_ms']}ms) -> Cache HIT ({r_hit.json()['response_time_ms']}ms)")

        # 5. Pub/Sub Offer & Chat Broadcast
        r_offer = requests.post(f"{base}/api/v1/market/offers/publish", json={
            "farmerId": "usr-3210",
            "traderName": "Rajesh Agrotech",
            "cropName": "Sharbati Wheat",
            "pricePerKg": 29.0,
            "quantityKg": 500,
            "message": "Ready for Saturday pickup"
        })
        assert r_offer.status_code == 200 and r_offer.json()["status"] == "PUBLISHED"

        r_chat = requests.post(f"{base}/api/v1/chat/messages", json={
            "threadId": "th-101",
            "senderName": "Ramesh Patel",
            "messageText": "Accepted at Rs 29/kg",
            "isCounterOffer": False
        })
        assert r_chat.status_code == 200 and r_chat.json()["status"] == "DELIVERED"
        print("✅ [5/7] POST /api/v1/market/offers/publish & /chat/messages -> Pub/Sub broadcasted")

        # 6. Offline Sync Batch Queue & Worker Processing
        r_sync = requests.post(f"{base}/api/v1/sync/batch", json={
            "farmerId": "usr-3210",
            "items": [
                {"uniqueId": "e2e-uuid-1", "type": "diagnosis", "crop": "Tomato"},
                {"uniqueId": "e2e-uuid-1", "type": "diagnosis", "crop": "Tomato"}
            ]
        })
        assert r_sync.status_code == 200
        sync_res = r_sync.json()
        assert sync_res["enqueued_count"] == 1 and sync_res["skipped_duplicates_count"] == 1

        r_proc = requests.post(f"{base}/api/v1/sync/process-next")
        assert r_proc.status_code == 200 and r_proc.json()["status"] == "PROCESSED_SUCCESSFULLY"
        print("✅ [6/7] POST /api/v1/sync/batch & /process-next -> Idempotent queue verified")

        # 7. Live Redis Metrics
        r_met = requests.get(f"{base}/api/v1/redis/metrics")
        assert r_met.status_code == 200
        met = r_met.json()
        assert met["status"] == "ONLINE" and met["total_active_keys"] >= 4
        print(f"✅ [7/7] GET /api/v1/redis/metrics -> ONLINE ({met['total_active_keys']} active keys)")

        print("\n🎉 ALL 7 FASTAPI + REDIS LIVE HTTP E2E TESTS PASSED 100%!")

    finally:
        proc.terminate()
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()

if __name__ == "__main__":
    run_http_e2e_tests()
