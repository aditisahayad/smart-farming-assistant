# 🌱 Smart Farming Assistant (किसान साथी)

[![Smart Farming Assistant CI/CD](https://github.com/aditisahayad/smart-farming-assistant/actions/workflows/ci.yml/badge.svg)](https://github.com/aditisahayad/smart-farming-assistant/actions/workflows/ci.yml)
[![Live Mobile App](https://img.shields.io/badge/Live_App-GitHub_Pages-1B6B3A?style=flat&logo=github)](https://aditisahayad.github.io/smart-farming-assistant/)
[![FastAPI](https://img.shields.io/badge/Backend-FastAPI-009688?style=flat&logo=fastapi)](./backend/app/main.py)
[![Redis 7.2](https://img.shields.io/badge/Cache_%26_PubSub-Redis_7.2-DC382D?style=flat&logo=redis)](./backend/app/redis_client.py)
[![Docker Compose](https://img.shields.io/badge/Docker-Full_Stack-2496ED?style=flat&logo=docker)](./docker-compose.yml)
[![Flutter](https://img.shields.io/badge/Mobile-Flutter_3.19+-02569B?style=flat&logo=flutter)](./lib/main.dart)

**Smart Farming Assistant** is an offline-first, voice-enabled, multilingual agricultural platform designed for low-literacy rural farmers and produce traders across India.

> **📱 Live Interactive Mobile Web App:** **[https://aditisahayad.github.io/smart-farming-assistant/](https://aditisahayad.github.io/smart-farming-assistant/)**  
> *(Open directly on Android/iOS mobile browsers — supports camera upload, microphone speech, 23 languages, and zero-storage usage.)*

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    User["📱 Farmer / Trader Mobile App (preview.html / Flutter)"] -->|"HTTPS / Reverse Proxy"| Nginx["🌐 Nginx Alpine (Dockerfile.frontend)"]
    Nginx -->|"/api/* proxy"| API["⚡ FastAPI Backend (backend/app/main.py)"]
    Nginx -->|"Static Assets"| User
    API -->|"GET / SETEX / TTL"| RedisCache["🔴 Redis Cache (Mandi & Weather)"]
    API -->|"PUBLISH / SUBSCRIBE"| RedisPub["📢 Redis Pub/Sub (Offers & Chat)"]
    API -->|"SETEX 300s / INCR"| RedisAuth["🔐 Redis Auth (OTP & Rate Limit)"]
    API -->|"LPUSH / RPOP / Dedup"| RedisQ["📥 Redis Queue (Offline Sync)"]
    User -.->|"On-Device Edge AI"| Vision["🌿 Leaf Vision & Voice TTS"]
```

---

## ✨ Key Features

### 1. 🔐 Real Mobile Onboarding, Login & DPDP Privacy
- **23 Indian Scheduled Languages:** Instant UI + audio synchronization across English, Hindi, Bhojpuri, Bangla, Gujarati, Marathi, Punjabi, Tamil, Telugu, Urdu/Kashmiri/Sindhi (RTL layout), and more.
- **Role-Based Access:** Dedicated workflows for **Farmers** (crop disease check & direct selling) and **Verified Traders / Buyers** (crop discovery & bulk offers).
- **OTP Auth & Session Management:** Mobile number registration/login with session persistence and one-tap top-header & profile Logout.
- **DPDP Act 2023 Compliance:** Zero Aadhaar number input/storage; granular opt-in consent checkboxes (never pre-ticked).

### 2. 📸 Automated Crop Disease AI Scan
- **Zero Manual Crop Selection:** Automatic plant detection via image sampling (`autoDetectCropFromImage`) with visual AR diagnostic markers overlaid on uploaded leaf photos.
- **Upfront 4-Step Agronomic Solution:** Displays visual symptoms alongside a structured 4-step treatment card (Organic Biocontrol, Field Sanitation, Irrigation Guidance, Certified Chemical Note) + **Audio TTS Readout** in the farmer's chosen language.
- **Safety Guardrail:** Enforces verified ICAR/KVK protocols without hallucinating unverified pesticides.

### 3. 🎙️ Voice-First Assistant & Accessibility
- **Speech-to-Text & Text-to-Speech:** Farmers can ask agricultural doubts by voice and listen to responses with playback speed controls (`0.75x`, `1.0x`, `1.25x`).
- **Low-Literacy UX:** `48dp+` touch targets, `16sp+` scalable text (`100%`–`140%`), clear icon+label buttons, and zero native browser popup alerts (`alert`/`confirm`/`prompt`).

### 4. 🛒 Dual-Role Direct Marketplace
- **Farmer View (Seller Only):**
  1. **Sell Crop:** Mandatory crop name + price per kg (`₹/kg`), camera/gallery photo upload, optional description.
  2. **My Crops Preview:** Tracks trader view counts, purchase request counts, and inline modal price updates.
  3. **Buyer Chats:** View incoming purchase offers and negotiate directly with inline language translation.
- **Trader View (Buyer Only):**
  - Search bar + Crop type dropdown + Mandi location dropdown (`Anand`, `Indore`, `Kota`, `Patna`, `Nashik`) with direct Chat/Offer actions.

### 5. 🏛️ Govt Schemes, 🛰️ Satellite NDVI & 🛡️ Crop Insurance
- **Schemes:** Eligibility overview for PM-KISAN, PM-KUSUM, and SMAM with official portal references.
- **Satellite Boundary & NDVI:** Interactive farm polygon corner mapping and crop vigor index (`NDVI 0.72`).
- **Insurance:** PMFBY guide (`14447` helpline) alongside private plan calculator enforcing a configurable ₹3,000 minimum premium rule with mock-payment safety banners.

---

## ⚡ Redis Core Architecture (4 Production Use Cases)

Implemented in [`backend/app/`](./backend/app/) with seamless fallback between a live **Redis 7.2** server (`LiveRedisAdapter`) and an embedded thread-safe `InMemoryRedis` engine:

| Use Case | Service File | Redis Mechanism | Key Verified Behavior |
| :--- | :--- | :--- | :--- |
| **1. Mandi & Weather Cache** | [`mandi_weather_cache.py`](./backend/app/services/mandi_weather_cache.py) | Cache-Aside (`SETEX`, `TTL`) | Sub-millisecond cache hit (`~0.02ms` vs `~350ms` simulated DB miss); `3600s` / `1800s` auto-expiry |
| **2. Live Offers & Chat** | [`chat_pubsub.py`](./backend/app/services/chat_pubsub.py) | `PUBLISH` / `SUBSCRIBE` + `LPUSH` | Instant trader-to-farmer offer broadcast without polling |
| **3. OTP & Rate Limiting** | [`auth_otp_service.py`](./backend/app/services/auth_otp_service.py) | `SETEX` (`300s`), `DEL`, `INCR` | 5-min expiry, single-use anti-replay delete, max 3 OTPs/hour (`HTTP 429`) |
| **4. Offline Sync Queue** | [`offline_sync_queue.py`](./backend/app/services/offline_sync_queue.py) | `LPUSH` / `RPOP` + `sync:dedup:{uuid}` | Buffers reconnect traffic surges and skips duplicate UUID payloads |

---

## 🧠 ML & Security Architecture Summary

- **Designed Target ML Stack:**
  - *Leaf Vision:* **MobileNetV3 / EfficientNet-Lite** (Supervised CNN via Transfer Learning on PlantVillage + ICAR crop imagery, INT8 quantized for offline edge inference). Currently demonstrated via canvas pixel sampling & interactive AR diagnosis engine in the web app and `MockDiagnosisRepository` in Flutter.
  - *Speech & NLU:* **IndicWhisper / IndicConformer** (ASR) & **IndicBERT** (regional intent classification).
  - *Geospatial:* Multispectral NDVI index computation (`(NIR - Red) / (NIR + Red)`).
- **Security Controls:** Zero Aadhaar input/storage, phone/village privacy masking (`••••••3210`), OTP replay protection, rate limiting, and explicit consent flags.

---

## 📂 Project Structure

```text
Smart Farming Assistant App/
├── .github/workflows/ci.yml      # GitHub Actions CI/CD (Redis E2E, Frontend Audit, Docker, Pages)
├── docker-compose.yml            # Full-stack containers (Redis 7.2 + FastAPI + Nginx Frontend)
├── Dockerfile.frontend           # Lightweight Nginx Alpine container (~25MB)
├── nginx/nginx.conf              # Static hosting & /api/* reverse proxy
├── preview.html                  # Full-screen mobile web app (Live on GitHub Pages)
├── backend/
│   ├── Dockerfile
│   ├── requirements.txt
│   ├── app/
│   │   ├── main.py               # FastAPI REST endpoints & /api/v1/redis/metrics
│   │   ├── redis_client.py       # LiveRedisAdapter + InMemoryRedis fallback
│   │   └── services/             # Cache, Pub/Sub, OTP Rate-Limiter, Offline Sync Queue
│   └── tests/
│       ├── test_redis_features.py# Unit & integration tests for all 4 Redis use cases
│       └── test_api_e2e.py       # Live HTTP E2E test against running Uvicorn server
├── lib/                          # Native Flutter (Android/iOS) codebase (Riverpod + GoRouter)
├── test/unit/                    # Dart architectural & feature unit tests
└── docs/api_contract.md          # Production REST API specification
```

---

## 🚀 Quick Start

### Option 1: Run Full Stack via Docker Compose
```bash
docker compose up --build
```
- **Web App:** `http://localhost:8080`
- **FastAPI Docs (Swagger):** `http://localhost:8000/docs`
- **Redis Port:** `localhost:6379`

### Option 2: Run Backend & Tests Locally
```bash
pip install -r backend/requirements.txt
uvicorn backend.app.main:app --reload --port 8000
```

Run automated verification suites:
```bash
# Redis 4 Use-Case Integration Tests
python backend/tests/test_redis_features.py

# Live FastAPI + Redis HTTP E2E Tests
python backend/tests/test_api_e2e.py
```

### Option 3: Native Flutter App (Requires Flutter `>= 3.19.0`)
```bash
flutter pub get
flutter test
flutter run
```
