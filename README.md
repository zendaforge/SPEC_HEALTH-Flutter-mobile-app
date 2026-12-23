# SPEC_HEALTH — Flutter Mobile App (Android & iOS)

Cross-platform Flutter port of the standalone **SPEC_HEALTH** telemedicine, hospital, practitioner, lab, pharmacy, and emergency network platform.

## Features
- **Authentication**: Live Google Sign-In via Firebase Auth (when `google-services.json` / `GoogleService-Info.plist` is bundled) + instant **Quick Access** mode (Patient, Doctor, Admin) for immediate standalone testing with full local persistence.
- **Role Onboarding & Profiles**: 17 clinical & community roles, profile photo upload, verification document upload, GPS/city coordinates, specialty dropdown, consultation fees, and payout bank account setup.
- **Home Dashboard**: Availability toggle, live emergency SOS banner with one-tap `112` dial, nearby practitioner carousel, specialty strip, KPI metrics, and quick actions.
- **Discover**: Search & filter practitioners across 15+ roles and healthcare facilities (hospitals, clinics, diagnostic labs, pharmacies, maternity, dental, emergency centers), sorted by Haversine GPS distance, with one-tap Auto-Match.
- **Encrypted Consultations**: Room-scoped AES-256-GCM end-to-end encryption (`SPH:v1:<iv>:<ciphertext+tag>`, wire-compatible with the original Kotlin `SpecCrypto.kt`), text/Rx/lab/note message types, voice notes, document attachments, and inline payment receipts.
- **Live Audio & Video Calls**: Cross-platform WebRTC (`flutter_webrtc`) with peer-to-peer offer/answer/ICE signaling, camera flip, mute, speakerphone, and incoming call overlay.
- **Emergency Center**: Emergency Medical ID (blood group, genotype, allergies, ICE contact, organ donor), SOS broadcast sheet, live dispatch feed, responder acceptance, and instant `112` dialer.
- **Clinical Cases & Patient Intake**: Vitals logging (BP, HR, Temp, SpO₂), priority triage, practitioner assignment, assessment notes, and prescriptions.
- **Payments, Subscriptions & Provider Wallet**: Paystack inline WebView checkout (live with `--dart-define=PAYSTACK_PUBLIC_KEY=pk_...`, sandbox otherwise), 6 consultation pass plans (7 days – 1 year), receipts, real-time provider wallet crediting, and bank withdrawal requests.
- **Feedback, Complaints & Notifications**: Ticket submission with severity/category, admin replies, and unread alert tracking.
- **Admin Console**: Overview KPIs, live SOS management, user approval/decline/removal with document review, facility verification, complaint responses, payout approvals/rejections, and platform activity feed.
- **Adaptive & Themed**: Material 3 with Manrope, Inter & JetBrains Mono fonts, Light/Dark/System themes, and responsive bottom nav bar / navigation rail.

## Build & Run

```bash
flutter pub get
flutter test
flutter run
```

### Build Release APK (Android)
```bash
flutter build apk --release
# Optional live Paystack key:
flutter build apk --release --dart-define=PAYSTACK_PUBLIC_KEY=pk_live_or_test_key
```

### Build for iOS (on macOS with Xcode)
```bash
cd ios && pod install && cd ..
flutter build ios --release
```

## Connecting Live Firebase
1. Place `google-services.json` in `android/app/` (package name: `com.aistudio.spechealth.vxqmtr`).
2. Place `GoogleService-Info.plist` in `ios/Runner/`.
3. The app automatically detects Firebase on startup and uses Firestore database `ai-studio-android-specheal-4d5241d7-8013-476d-8d84-0af3cbbeb40b`.
4. Included Firestore rules and blueprint: `firestore.rules`, `firebase.json`, `firebase-blueprint.json`.
