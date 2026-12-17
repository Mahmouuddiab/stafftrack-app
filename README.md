# StaffTrack

A secure employee attendance app built with Flutter. Employees check in and out from their own phone, verified by **biometrics**, a **hardware-backed device key** and their **location**.

![Flutter](https://img.shields.io/badge/Flutter-3.27+-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)
![State](https://img.shields.io/badge/State-Riverpod-0D2C54)
![Architecture](https://img.shields.io/badge/Architecture-Clean-2E7D32)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey)

## Features

### Employee
- Sign in with employee number and password
- Required password change on first login or after a reset
- Bind one phone to the account using an ECDSA P-256 key
- Biometric check in and check out
- Location-verified attendance within the office radius
- Today's status with check-in time, check-out time, late and early-leave flags

### Admin
- View and search employees
- Add employees with a first password and role
- Edit name and role, activate or deactivate accounts
- Reset an employee's password and registered phone

## How It Works

```mermaid
sequenceDiagram
    participant E as Employee
    participant A as App
    participant S as Secure Hardware
    participant B as Backend

    E->>A: Tap Check in
    A->>A: Get GPS location
    A->>B: POST /attendance/challenge
    B-->>A: One-time nonce
    A->>S: Sign nonce
    S->>E: Biometric prompt
    E-->>S: Fingerprint / Face ID
    S-->>A: Signature
    A->>B: POST /attendance/check-in
    B->>B: Verify signature, location and rules
    B-->>A: Attendance recorded
```

The private key is generated on the device and is never sent to the server. Only the public key is registered. Biometric data never leaves the phone.

## Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter / Dart |
| Architecture | Clean Architecture, feature-first |
| State management | `flutter_riverpod` |
| Networking | `dio` |
| Navigation | `go_router` |
| Secure storage | `flutter_secure_storage` |
| Biometric signing | `biometric_signature` |
| Location | `geolocator` |
| Backend | ASP.NET Core Web API, MySQL |

## Project Structure

```text
lib/
├── core/
│   ├── error/          # App exceptions
│   ├── network/        # Dio helper, endpoints, error messages
│   ├── router/         # GoRouter configuration
│   ├── theme/          # Colors
│   └── widgets/        # Shared widgets
├── features/
│   ├── admin/          # Employee management
│   ├── attendance/     # Check in, check out, today's status
│   ├── auth/           # Login, change password
│   └── device/         # Phone registration
└── main.dart
```

Each feature is split into three layers:

```text
feature/
├── data/               # Data sources, models, repository implementations
├── domain/             # Entities, repository contracts, use cases
└── presentation/       # Providers, screens, widgets
```

## Getting Started

### Prerequisites
- Flutter 3.27 or later
- Android Studio and/or Xcode
- A device with biometrics enrolled
- Access to a running StaffTrack API

### Installation

```bash
git clone <repository-url>
cd staff_track
flutter pub get
flutter run
```

### Configuration

Set the API base URL in `lib/core/network/api_constant.dart`:

```dart
static const String baseUrl = 'https://stafftrack.runasp.net/api/v1';
```

### Platform Setup

**Android**
- `MainActivity` must extend `FlutterFragmentActivity`
- Required permissions: `INTERNET`, `USE_BIOMETRIC`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`

**iOS**
- Required `Info.plist` keys: `NSFaceIDUsageDescription`, `NSLocationWhenInUseUsageDescription`
- Test on a physical iPhone. Key creation in the Secure Enclave is not supported by this setup on the Simulator

## API Endpoints

All paths are relative to `/api/v1`.

| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/auth/login` | Sign in |
| `POST` | `/auth/change-password` | Change own password |
| `POST` | `/devices/register` | Register the device public key |
| `POST` | `/attendance/challenge` | Get a one-time nonce |
| `POST` | `/attendance/check-in` | Record arrival |
| `POST` | `/attendance/check-out` | Record leaving |
| `GET` | `/attendance/me` | Get own attendance history |
| `GET` | `/admin/employees` | List employees |
| `POST` | `/admin/employees` | Add an employee |
| `PUT` | `/admin/employees/{id}` | Edit or deactivate an employee |
| `POST` | `/admin/employees/{id}/reset` | Reset password and phone |
| `GET` | `/admin/attendance` | Attendance by date |
| `GET` | `/admin/settings` | Read work settings |
| `PUT` | `/admin/settings` | Update work settings |

## Security

- One-time, expiring challenge for every check-in and check-out
- Signature verification and location radius checks on the server
- One registered phone per employee, replaceable only through an admin reset
- Device key invalidated when the enrolled biometrics change
- Mocked locations rejected in release builds where the platform reports them

## Roadmap

- [x] Authentication and password change
- [x] Device registration
- [x] Check in and check out
- [x] Today's attendance status
- [x] Admin employee management
- [ ] Admin daily attendance report
- [ ] Admin work settings screen
- [ ] Employee attendance history screen
- [ ] Auto login, route guards and logout

## Build

```bash
# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ipa --release
```

## Author

**Mahmoud**, Flutter Developer
Riyadh, Saudi Arabia

## License

Proprietary. All rights reserved.