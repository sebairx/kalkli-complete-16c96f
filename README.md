# Kalkli 📡
### Real Presence. Real Connections.

Kalkli is a next-generation proximity social app powered by **Bluetooth Low Energy (BLE)**, designed to connect you with real people physically around you — in the same place, at the same moment.

No phone numbers. No public emails. No fake distance-based browsing. Only real, face-to-face presence.

---

## Architecture

```
kalkli/
├── flutter_app/          # Cross-platform Flutter mobile app (iOS + Android)
│   ├── lib/
│   │   ├── core/
│   │   │   ├── config/   # App configuration, Supabase keys
│   │   │   ├── router/   # GoRouter navigation
│   │   │   ├── services/ # BLE engine, E2E encryption
│   │   │   └── theme/    # Design system, typography
│   │   └── features/
│   │       ├── auth/     # Sign in, liveness check, profile setup
│   │       ├── nearby/   # BLE radar, nearby discovery
│   │       ├── chat/     # Conversations, E2E messaging
│   │       ├── profile/  # Profile, mode selector, venue echoes
│   │       └── shell/    # Bottom nav shell
└── supabase/
    ├── migrations/       # Full database schema (SQL)
    └── functions/        # Deno edge functions
        ├── rotate-ble-id/
        ├── detect-nearby/
        ├── send-hello/
        └── respond-hello/
```

---

## Tech Stack

| Layer | Technology |
|-------|------------|
| Mobile | Flutter 3.x (iOS + Android) |
| State management | Riverpod 2 + code generation |
| Navigation | GoRouter 13 |
| Backend | Supabase (PostgreSQL + Auth + Realtime + Edge Functions) |
| BLE | flutter_blue_plus |
| Encryption | AES-256-GCM (client-side, pointycastle) |
| Auth | Supabase Auth (Apple Sign-In, Google OAuth) |
| Real-time | Supabase Realtime (WebSocket streams) |
| Storage | Flutter Secure Storage (encryption keys) |

---

## Supabase Project

**URL:** `https://tpxvuboavuhockgmxwpi.supabase.co`
**Region:** EU West 1 (Ireland)

### Database Tables

| Table | Description |
|-------|-------------|
| `profiles` | User profiles, BLE ID, mode, pause state |
| `ble_sessions` | Active BLE broadcast records |
| `detections` | Mutual proximity detection log |
| `hello_requests` | Hello requests with 10-min TTL |
| `conversations` | Accepted chat sessions |
| `messages` | E2E encrypted message content |
| `venue_echoes` | Past co-presence by venue |
| `moment_cards` | Shared moment keepsakes |
| `blocks` | User block list |
| `reports` | Abuse reports |

### Edge Functions (Deployed)

| Function | Purpose |
|----------|---------|
| `rotate-ble-id` | Generates new encrypted BLE ID every 15 min |
| `detect-nearby` | Resolves detected BLE IDs to user profiles |
| `send-hello` | Creates a Hello request with expiry |
| `respond-hello` | Accept/decline a Hello, opens conversation |

---

## How BLE Detection Works

```
Phone A                          Phone B
   │                                │
   ├──── broadcasts KALKLI_A3:F9:.. ──────►│
   │◄──── broadcasts KALKLI_C7:1A:.. ──────┤
   │                                │
   ├── detects B's signal (RSSI check) ──►  │
   │◄── detects A's signal (RSSI check) ── │
   │                                │
   ├── POST /detect-nearby ──► backend      │
   │                    ◄── [profile B] ───┤
   │                                │
   ├── Shows B's profile photo              │
   ├── User taps "Hello" ─────────────────►│
   │                         notification  │
   │◄────────── B accepts ────────────────┤
   │                                │
   └── E2E encrypted chat opens ──────────►│
```

**Privacy:** Each device broadcasts a **rotating ID** (changes every 15 minutes) derived from a hashed combination of user ID + timestamp + random seed. The raw user identity is never broadcast over BLE.

---

## Getting Started

### Prerequisites

- Flutter 3.2+ (`flutter --version`)
- Dart 3.2+
- Xcode 15+ (iOS)
- Android Studio / SDK 34+ (Android)
- Supabase CLI (optional, for local dev)

### 1. Clone & Install

```bash
git clone https://github.com/your-org/kalkli.git
cd kalkli/flutter_app
flutter pub get
```

### 2. Generate code

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 3. iOS Setup

```bash
cd ios && pod install && cd ..
```

Add to `ios/Runner/Info.plist`:
```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Kalkli uses Bluetooth to detect people physically nearby.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Kalkli uses Bluetooth to broadcast your encrypted presence to nearby users.</string>
```

### 4. Android Setup

Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.BLUETOOTH_SCAN"
    android:usesPermissionFlags="neverForLocation" />
<uses-permission android:name="android.permission.BLUETOOTH_ADVERTISE" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
```

### 5. Run

```bash
flutter run
```

---

## Privacy Architecture

| Feature | Implementation |
|---------|---------------|
| No phone number | Supabase auth (Apple/Google only) |
| Rotating BLE ID | `rotate-ble-id` edge function, every 15 min |
| E2E encryption | AES-256-GCM, keys in device secure storage |
| Device binding | One profile per device fingerprint |
| Liveness check | Selfie verification on first login |
| Pause mode | Stops BLE broadcast + scanning entirely |
| Block system | Filtered at edge function level |
| GDPR | EU West region, no unnecessary data retained |

---

## Key Product Features

### Venue Echoes
Past co-presence at a location is stored (with permission), so the app shows people you've been detected with at the same venue before — even when they're not currently there. Solves cold-start density problem.

### Pause Mode (not "Invisible")
Replaces invisible mode. Framing matters: pause means temporarily offline, not secretly watching. Core mutual presence promise stays intact.

### Context Profiles (Mode)
- **Social** — Default, for everyday encounters
- **Professional** — Shows role/company context
- **Conference** — Event-specific profile variant

### Shared Moment Cards
After a chat closes, both users can save a timestamped keepsake card — no photo, just the fact of meeting at this place and time.

---

## Roadmap

- [ ] Push notifications for Hello requests (APNs + FCM)
- [ ] Campus launch mode (density seeding)
- [ ] Venue Echoes UI
- [ ] Moment Cards full implementation
- [ ] Conference/event mode
- [ ] Admin moderation dashboard
- [ ] Analytics (privacy-preserving, aggregated only)

---

## License

MIT — see [LICENSE](LICENSE)

---

Built with ❤️ for real human presence.
