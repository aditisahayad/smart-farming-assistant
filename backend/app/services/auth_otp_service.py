# -*- coding: utf-8 -*-
"""
USE CASE 3: Phone OTP Authentication, Auto-Expiry (TTL = 300s) & Rate Limiting
- Uses Redis SETEX for exact 5-minute auto-deletion
- Uses Redis INCR for rate-limiting (Max 3 OTP requests per phone per hour)
- One-time consumption (DEL on successful verification) to prevent replay attacks
"""

import time
import random
import uuid
import json
from typing import Dict, Any
from ..redis_client import redis_client
from ..config import OTP_TTL, OTP_MAX_ATTEMPTS

class AuthOtpService:

    @staticmethod
    def send_otp(phone_number: str) -> Dict[str, Any]:
        """Generate and store OTP in Redis with 300s TTL and hourly rate limiting."""
        phone_clean = phone_number.replace("+91", "").replace(" ", "").strip()
        
        rate_limit_key = f"ratelimit:otp:{phone_clean}"
        otp_key = f"otp:{phone_clean}"
        
        # 1. Check Rate Limiter (Max 3 attempts per hour)
        attempts = redis_client.incr(rate_limit_key)
        if attempts == 1:
            # First attempt: set 1-hour expiry (3600 seconds)
            redis_client.expire(rate_limit_key, 3600)
            
        if attempts > OTP_MAX_ATTEMPTS:
            ttl_remaining = redis_client.ttl(rate_limit_key)
            return {
                "success": False,
                "error": "RATE_LIMIT_EXCEEDED",
                "message": f"Too many OTP requests. Maximum {OTP_MAX_ATTEMPTS} per hour. Try again in {ttl_remaining} seconds.",
                "retry_after_seconds": ttl_remaining
            }
            
        # 2. Generate 6-digit OTP (e.g. 123456 or random)
        otp_code = str(random.randint(100000, 999999))
        
        # 3. Store in Redis with exact 300-second TTL (SETEX)
        redis_client.setex(otp_key, OTP_TTL, otp_code)
        
        return {
            "success": True,
            "message": f"OTP sent to +91 {phone_clean}. Valid for 5 minutes.",
            "otp_code": otp_code, # For demo verification
            "ttl_seconds": OTP_TTL,
            "hourly_attempts_used": attempts,
            "hourly_attempts_remaining": max(0, OTP_MAX_ATTEMPTS - attempts)
        }

    @staticmethod
    def verify_otp(phone_number: str, submitted_otp: str) -> Dict[str, Any]:
        """Verifies OTP from Redis, ensures single-use deletion, and generates session token."""
        phone_clean = phone_number.replace("+91", "").replace(" ", "").strip()
        otp_key = f"otp:{phone_clean}"
        
        stored_otp = redis_client.get(otp_key)
        
        # Check if expired or not found
        if not stored_otp:
            return {
                "success": False,
                "error": "OTP_EXPIRED_OR_NOT_FOUND",
                "message": "OTP has expired or was not requested. Please request a new OTP."
            }
            
        # Check match
        if stored_otp.strip() != submitted_otp.strip():
            return {
                "success": False,
                "error": "INVALID_OTP",
                "message": "The entered OTP is incorrect. Please re-enter."
            }
            
        # 1. Single-use deletion (Prevent replay attack)
        redis_client.delete(otp_key)
        
        # 2. Generate authenticated JWT / session token (Valid for 24 hours = 86400s)
        session_token = f"sess_{uuid.uuid4().hex}"
        session_key = f"session:{session_token}"
        user_data = {
            "phone": phone_clean,
            "user_id": f"usr-{phone_clean[-4:]}",
            "role": "farmer",
            "authenticated_at": time.time()
        }
        redis_client.setex(session_key, 86400, json.dumps(user_data))
        
        return {
            "success": True,
            "message": "OTP successfully verified! Welcome back.",
            "session_token": session_token,
            "user": user_data
        }
