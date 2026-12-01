# Smart Farming Assistant (Frontend)

Frontend implementation of **Smart Farming Assistant** for Android and iOS from a unified Flutter codebase, designed specifically for rural and low-literacy users in India.

---

## 🌾 Key Highlights & Design Principles

- **Rural Low-Literacy Usability**:
  - Minimum touch targets: **48 dp**
  - Minimum body text: **16 sp** (supports scaling up to 200%)
  - Color is **never** the sole signal: every primary button combines a clear icon + text label.
  - One primary action per screen.
  - Dedicated **"Listen"** (Text-to-Speech) button on diagnoses, schemes, consent, and help texts.
- **Multilingual Support (23 Locales)**:
  - English and Hindi fully translated.
  - 21 other scheduled Indian languages supported with fallback architecture marked `[translation pending]`.
  - Script-directed layout: Right-to-Left (RTL) enabled for Urdu (`ur`), Kashmiri (`ks`), and Sindhi (`sd`).
  - State-based language suggestion with user confirmation dialog (manual choice always persists).
- **Safety & Compliance (Strict)**:
  - **No Aadhaar collection**: Demo identity check only with simulated outcomes (`Simulate success`, `Simulate failure`, `Simulate duplicate user`). No Aadhaar input fields anywhere.
  - **Mock Payment & Insurance**: Prominent `"Mock - no money is charged"` banner. No card, bank, or UPI details collected.
  - **Demo Data Transparency**: Every mock diagnosis, scheme, price, or policy is clearly badged with `DEMO DATA`.
  - **Pesticide Safety**: Exact placeholder `"Expert-approved advice will appear here"` used without inventing chemical advice.
  - **Fictional Private Insurance**: Configurable minimum premium of ₹3,000 enforced for private plans; PMFBY remains unaffected and displays official portal links & 14447 helpline.

---

## 📂 Project Structure

```
lib/
├── app/
│   ├── app.dart                   # MaterialApp.router with Riverpod, Theme, L10n & RTL Directionality
│   ├── router/
│   │   ├── app_router.dart        # go_router with role-based & business verification guards
│   │   └── route_names.dart       # Central route constants
│   └── theme/
│       ├── app_colors.dart        # Green (#1B6B3A), Amber (#F2A900), Surface (#FAFAF5), Red (#B3261E)
│       ├── app_typography.dart    # 16sp+ body text & Noto Sans font fallback chain
│       └── app_theme.dart         # Light & Dark themes meeting 48dp touch targets and 12dp card corners
├── core/
│   ├── di/
│   │   └── dependency_injection.dart # Riverpod providers for all domain repositories
│   ├── l10n/
│   │   ├── app_localizations.dart # Typed localization strings with EN & HI complete
│   │   ├── language_suggestion.dart # State-to-language suggestion service
│   │   └── supported_locales.dart # 23 Indian languages, native scripts & RTL definitions
│   ├── network/
│   │   └── network_info.dart      # NetworkStatus notifier (online, slow, offline, syncing, failed)
│   ├── notifications/
│   │   └── notification_service.dart # Push notification contract (FCM & APNs ready)
│   ├── sync/
│   │   └── offline_sync_queue.dart# Idempotent offline queue with unique UUIDs
│   └── widgets/
│       ├── accessible_button.dart # Icon + Text accessible button (48dp+)
│       ├── demo_banner.dart       # DEMO DATA and Mock Payment safety banners
│       ├── empty_state_view.dart  # Empty state view with action
│       ├── error_state_view.dart  # Error state with retry
│       ├── listen_button.dart     # Audio TTS "Listen" button for rural accessibility
│       ├── loading_state_view.dart# Calm progress feedback
│       └── offline_status_bar.dart# Connection bar with debug simulator switcher
└── features/
    ├── auth/                      # Phone OTP, Demo Identity Check, Role Selection
    ├── profile/                   # Farmer & Multi-Step Business KYC Profiles
    ├── home/                      # Large visual dashboard tiles (Scan, Voice, Schemes, etc.)
    ├── disease_detection/         # Camera framing, quality check, low confidence & advice placeholder
    ├── voice/                     # Voice assistant, transcript, speed control
    ├── schemes/                   # Govt schemes with "May be eligible" disclaimer & portal links
    ├── marketplace/               # Crop listings, offers/counter-offers timeline & orders
    ├── chat/                      # Negotiation chat with translation toggle
    ├── calls/                     # Encrypted voice/video call mock & network drop fallback
    ├── insurance/                 # PMFBY guide vs Private plans (₹3,000 min rule)
    ├── satellite/                 # Farm polygon boundary & DEMO NDVI vegetation index
    └── settings/                  # Offline packs, language switch & account deletion
```

---

## 🛠️ Prerequisites & Setup

### Requirements
- **Flutter SDK**: `>= 3.19.0` (Dart `>= 3.3.0`)
- **Android**: Android SDK supporting **API level 26+ (Android 8.0 Oreo)**.
- **iOS**: macOS workstation with **Xcode 15+** supporting **iOS 15.0+** deployment target.

---

## 🚀 Running the App

### 1. Fetch Dependencies
```bash
flutter pub get
```

### 2. Run on Android
Connect an Android device (Android 8.0+) or start an emulator:
```bash
flutter run -d android
```

### 3. Run on iOS (Requires macOS with Xcode)
Open the simulator or connect an iOS device (iOS 15+):
```bash
cd ios
pod install
cd ..
flutter run -d ios
```

---

## 🧪 Testing

Run all unit and architectural verification tests:
```bash
flutter test
```

Tests verify:
1. Duplicate phone rejection across both Farmer and Business roles.
2. Demo identity check simulation (success, failure, duplicate) without any real Aadhaar input.
3. Language retention: manual language survives location change; RTL applied to Urdu, Kashmiri, and Sindhi.
4. Low confidence diagnosis shows **no disease guess** and directs to a local Krishi Vigyan Kendra expert.
5. Fictional private insurance plans strictly enforce **minimum premium of ₹3,000**, while PMFBY remains unaffected.
6. Offline sync queue is idempotent (syncs each item exactly once).
