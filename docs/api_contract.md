# Smart Farming Assistant - REST API Contract Specifications

This document defines the production REST API request and response contracts corresponding to the typed repository interfaces used across the frontend.

---

## 1. Auth & Session (`AuthRepository`)

### POST `/api/v1/auth/otp/send`
**Request:**
```json
{
  "phoneNumber": "9876543210",
  "appSignature": "hash123"
}
```
**Response:** `200 OK`
```json
{
  "success": true,
  "message": "OTP sent successfully (Demo OTP: 123456)",
  "retryAfterSeconds": 30
}
```

### POST `/api/v1/auth/otp/verify`
**Request:**
```json
{
  "phoneNumber": "9876543210",
  "otp": "123456"
}
```
**Response:** `200 OK`
```json
{
  "token": "jwt_token_sample_abc123",
  "user": {
    "id": "usr-88124",
    "phoneNumber": "9876543210",
    "role": "farmer",
    "name": "Ramesh Patel",
    "preferredLanguage": "gu",
    "businessStatus": "notSubmitted"
  }
}
```

---

## 2. Mock Identity Verification (`IdentityVerificationRepository`)

### POST `/api/v1/identity/simulate-verify`
> **Safety Rule**: No real Aadhaar or ID document numbers are ever accepted or stored.
**Request:**
```json
{
  "userId": "usr-88124",
  "simulationType": "success" // "success" | "failure" | "duplicate"
}
```
**Response:** `200 OK`
```json
{
  "isVerified": true,
  "referenceId": "MOCK-VERIFIED-88219",
  "statusMessage": "Demo identity check completed successfully."
}
```

---

## 3. Profiles (`ProfileRepository`)

### GET `/api/v1/profiles/farmer/:userId`
**Response:** `200 OK`
```json
{
  "id": "usr-88124",
  "name": "Ramesh Patel",
  "state": "Gujarat",
  "district": "Anand",
  "village": "Mogri",
  "pinCode": "388345",
  "landAreaAcres": 4.5,
  "ownershipType": "owner",
  "cropsGrown": ["Wheat", "Cotton", "Castor"],
  "season": "Rabi 2024-25",
  "sowingDate": "2024-11-15",
  "irrigation": "drip"
}
```

### POST `/api/v1/profiles/business`
**Request:**
```json
{
  "contactPersonName": "Sunil Deshmukh",
  "designation": "Procurement Head",
  "personalEmail": "sunil.deshmukh@mockmail.com",
  "companyEmail": "procure@kisanagrotraders.mock",
  "legalEntityName": "Kisan Agro Traders Pvt Ltd",
  "tradeName": "Kisan Agro Traders",
  "businessType": "privateLimited",
  "panNumber": "ABCDE1234F",
  "gstinNumber": "27ABCDE1234F1Z5",
  "registrationNumber": "U01111MH2020PTC123456",
  "registeredAddress": "Plot 42, MIDC Ambad, Nashik, Maharashtra",
  "warehouseAddress": "Survey 108, Pimpalgaon Mandi Road, Nashik, Maharashtra",
  "targetCrops": ["Wheat", "Onion", "Soybean"],
  "annualProcurementTargetQuintals": 5000,
  "procurementRegions": ["Nashik", "Anand"]
}
```
**Response:** `201 Created`
```json
{
  "businessId": "biz-9921",
  "verificationStatus": "pending",
  "reviewEstimatedHours": 24
}
```

---

## 4. Disease Detection (`DiagnosisRepository`)

### POST `/api/v1/diagnosis/analyze`
**Request (Multipart Form-Data):**
- `images`: file binary (up to 3 compressed images)
- `voiceQuestion`: audio file / string
- `textQuestion`: string
- `consentForTraining`: boolean
- `isOffline`: boolean

**Response:** `200 OK`
```json
{
  "id": "diag-101",
  "cropName": "Tomato",
  "likelyDiseaseOrPest": "Early Blight (Alternaria solani) - DEMO",
  "confidencePercentage": 88.5,
  "confidenceLevel": "high",
  "severity": "Moderate",
  "symptoms": [
    "Dark concentric rings on lower leaves",
    "Yellowing surrounding target-like spots"
  ],
  "preventionTips": [
    "Ensure proper spacing for air circulation",
    "Avoid overhead watering on foliage"
  ],
  "advicePlaceholder": "Expert-approved advice will appear here"
}
```

---

## 5. Voice Assistant (`VoiceRepository`)

### POST `/api/v1/voice/query`
**Request:**
```json
{
  "transcript": "Show me tomato disease treatment and nearby mandi rate",
  "locale": "hi",
  "clientLocation": { "latitude": 22.56, "longitude": 72.92 }
}
```
**Response:** `200 OK`
```json
{
  "answerText": "Opening tomato disease scanner. Current Anand mandi rate is ₹1,400 per quintal.",
  "navigationTarget": "scanCrop",
  "requiresOnScreenTapConfirmation": false
}
```

---

## 6. Government Schemes (`SchemeRepository`)

### GET `/api/v1/schemes?state=Central&landSize=4.5&category=Small+%26+Marginal`
**Response:** `200 OK`
```json
[
  {
    "id": "scheme-01",
    "title": "PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)",
    "ministryOrDepartment": "Ministry of Agriculture & Farmers Welfare",
    "state": "Central",
    "shortSummary": "Financial benefit of ₹6,000 per year in 3 equal installments.",
    "detailedBenefit": "Direct income support of ₹2,000 every 4 months.",
    "eligibilityCriteria": [
      "Small and marginal landholder farmer families"
    ],
    "applicationDeadline": "Open enrollment throughout year",
    "officialPortalUrl": "https://pmkisan.gov.in",
    "officialSourceName": "Department of Agriculture and Farmers Welfare",
    "lastVerifiedDate": "2024-11-01T00:00:00Z"
  }
]
```

---

## 7. Marketplace (`MarketplaceRepository`)

### POST `/api/v1/market/listings`
**Request:**
```json
{
  "cropName": "Sharbati Wheat (DEMO)",
  "variety": "C-306 Golden",
  "quantityQuintals": 150.0,
  "unit": "Quintals",
  "grade": "Grade A Premium",
  "expectedPricePerUnit": 2850.0,
  "harvestDate": "2024-11-20",
  "pickupDistrict": "Anand",
  "state": "Gujarat",
  "photoUrls": ["https://cdn.mock/crops/wheat.jpg"]
}
```
**Response:** `201 Created`
```json
{
  "listingId": "lst-101",
  "status": "active",
  "createdAt": "2024-11-24T10:00:00Z"
}
```

### POST `/api/v1/market/offers/:offerId/counter`
**Request:**
```json
{
  "counterPartyName": "Ramesh Patel (Farmer)",
  "newPrice": 2800.0,
  "newQuantity": 150.0
}
```
**Response:** `200 OK`
```json
{
  "offerId": "ofr-501",
  "status": "counteredByFarmer",
  "latestPrice": 2800.0
}
```

---

## 8. Chat & Calls (`ChatRepository`, `CallService`)

### POST `/api/v1/chat/messages`
**Request:**
```json
{
  "threadId": "th-101",
  "type": "text",
  "content": "Our truck will arrive at 9 AM."
}
```
**Response:** `201 Created`
```json
{
  "id": "msg-99",
  "status": "sent",
  "timestamp": "2024-11-27T10:20:00Z",
  "translatedContent": "हमारा ट्रक सुबह 9 बजे पहुंचेगा।"
}
```

---

## 9. Crop Insurance (`InsuranceRepository`)

### GET `/api/v1/insurance/plans/pmfby`
**Response:** `200 OK`
```json
{
  "id": "pmfby-official",
  "planName": "Pradhan Mantri Fasal Bima Yojana (PMFBY)",
  "officialPortalUrl": "https://pmfby.gov.in",
  "helplineNumber": "14447",
  "coveredRisks": ["Standing crop loss", "Prevented sowing", "Post-harvest loss"]
}
```

### POST `/api/v1/insurance/private/apply`
> **Rule**: Must enforce configurable minimum premium of ₹3,000.
**Request:**
```json
{
  "planId": "plan-priv-01",
  "cropName": "Wheat",
  "calculatedPremium": 3600.0,
  "farmAreaAcres": 4.5
}
```
**Response:** `201 Created`
```json
{
  "policyNumber": "POL-DEMO-2024-8819",
  "status": "policyPending",
  "mockReceiptId": "MOCK-RCPT-4401",
  "disclaimer": "MOCK - No real money is charged or transferred."
}
```

---

## 10. Satellite & Farm Polygon (`SatelliteRepository`)

### GET `/api/v1/satellite/ndvi/:farmId`
**Response:** `200 OK`
```json
{
  "farmId": "farm-patel-01",
  "intendedDataSource": "ISRO VEDAS / Bhuvan Open Data (Intended Source - DEMO)",
  "observationDate": "2024-11-26T00:00:00Z",
  "currentNdviValue": 0.72,
  "vegetationHealthSummary": "Vigorous Vegetative Vigor",
  "hasCloudGapWarning": false,
  "hasSmallFieldResolutionWarning": false,
  "weeklyHistory": [
    { "date": "2024-11-19", "ndviValue": 0.69, "vegetationHealthClass": "Vigorous" },
    { "date": "2024-11-26", "ndviValue": 0.72, "vegetationHealthClass": "Vigorous" }
  ]
}
```

---

## 11. Offline Sync (`SyncService`)

### POST `/api/v1/sync/batch`
**Request:**
```json
{
  "items": [
    {
      "uniqueId": "6ba7b810-9dad-11d1-80b4-00c04fd430c8",
      "type": "chatMessage",
      "payload": { "threadId": "th-101", "content": "Confirmed harvest ready" },
      "queuedAt": "2024-11-27T08:15:00Z"
    }
  ]
}
```
**Response:** `200 OK`
```json
{
  "processedIds": ["6ba7b810-9dad-11d1-80b4-00c04fd430c8"],
  "failedIds": []
}
```
