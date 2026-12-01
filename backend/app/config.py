import os

REDIS_HOST = os.getenv("REDIS_HOST", "localhost")
REDIS_PORT = int(os.getenv("REDIS_PORT", 6379))
REDIS_PASSWORD = os.getenv("REDIS_PASSWORD", None)
REDIS_DB = int(os.getenv("REDIS_DB", 0))

# Cache TTL Defaults (in seconds)
MANDI_CACHE_TTL = int(os.getenv("MANDI_CACHE_TTL", 3600))     # 1 hour
WEATHER_CACHE_TTL = int(os.getenv("WEATHER_CACHE_TTL", 1800)) # 30 mins
OTP_TTL = int(os.getenv("OTP_TTL", 300))                     # 5 mins (300 seconds)
OTP_MAX_ATTEMPTS = int(os.getenv("OTP_MAX_ATTEMPTS", 3))     # 3 attempts per hour
