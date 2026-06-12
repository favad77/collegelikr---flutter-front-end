# CollegeLinkr Flutter — Frontend Documentation Index

> **Scope:** Flutter frontend only. Backend handled separately. 
> **Platform:** iOS 18+ · Android 15.0+ (API 35)  
> **Auth:** JWT via Dio interceptor · Razorpay for payments

---

## 📐 Architecture

| Document | Description |
|---|---|
| [`architecture/ARCHITECTURE.md`](architecture/ARCHITECTURE.md) | Architecture decision (Clean Architecture), BLoC rationale, get_it DI, go_router, package list, folder structure, testing strategy |

---

## 🧩 Features

Each feature has its own deep-dive doc covering folder structure, BLoC events/states, entities, business rules, and API endpoint summary.

| Feature | Document | Key Complexity |
|---|---|---|
| Auth | [`features/auth/AUTH_FEATURE.md`](features/auth/AUTH_FEATURE.md) | WhatsApp OTP, social login, resend countdown timer |
| Dashboard | [`features/dashboard/DASHBOARD_FEATURE.md`](features/dashboard/DASHBOARD_FEATURE.md) | Banner priority logic, metric cards, tutorial video, raise concern |
| KYC | [`features/kyc/KYC_FEATURE.md`](features/kyc/KYC_FEATURE.md) | Status lifecycle (4 states), upload gating, post-verification behaviour |
| Colleges | [`features/colleges/COLLEGES_FEATURE.md`](features/colleges/COLLEGES_FEATURE.md) | Member-type-based commission display, application link generation, course table |
| Leads | [`features/leads/LEADS_FEATURE.md`](features/leads/LEADS_FEATURE.md) | Wallet pick vs Razorpay flow, recharge tier logic, multi-filter system, lead export |
| Applications | [`features/applications/APPLICATIONS_FEATURE.md`](features/applications/APPLICATIONS_FEATURE.md) | 4-tab state machine, fee receipt upload, 7-day revert countdown, commission return |
| Billings | [`features/billings/BILLINGS_FEATURE.md`](features/billings/BILLINGS_FEATURE.md) | 4 wallet transaction types, invoice sharing, credit note download |
| Profile | [`features/profile/PROFILE_FEATURE.md`](features/profile/PROFILE_FEATURE.md) | Field lock logic, bank account CRUD, pincode auto-fill, delete account flow |

---

## 📱 Screens

Individual screen layouts with ASCII wireframes, widget lists, business rules, and navigation targets.

| Screen | Document |
|---|---|
| Login | [`screens/login_screen.md`](screens/login_screen.md) |
| Registration | [`screens/registration_screen.md`](screens/registration_screen.md) |
| OTP Verification | [`screens/otp_verification_screen.md`](screens/otp_verification_screen.md) |
| Forgot Password | — (covered in login_screen.md) |
| Dashboard | [`screens/dashboard_screen.md`](screens/dashboard_screen.md) |
| Colleges | [`screens/colleges_screen.md`](screens/colleges_screen.md) |
| Leads | [`screens/leads_screen.md`](screens/leads_screen.md) |
| Applications (4 tabs) | [`screens/applications_screen.md`](screens/applications_screen.md) |
| Billings (4 tabs) | [`screens/billings_screen.md`](screens/billings_screen.md) |
| Profile Menu | [`screens/profile_screen.md`](screens/profile_screen.md) |
| Edit Profile | (in profile_screen.md) |
| Update/Set Password | (in profile_screen.md) |
| Payment Info | (in profile_screen.md) |
| Concern Tickets | (in profile_screen.md) |
| Delete Account | (in profile_screen.md) |
| KYC Documents | [`screens/kyc_screen.md`](screens/kyc_screen.md) |
| Wallet Recharge | [`screens/wallet_recharge_screen.md`](screens/wallet_recharge_screen.md) |

---

## 🚦 App Flow Overview

```
App Launch
    │
    ├─ Has JWT token? ─── YES ──→ /home/dashboard
    │
    └─ NO ──→ /login
                │
                ├─ WhatsApp OTP ──→ /otp ──→ Dashboard
                │
                ├─ Password login ──→ Dashboard
                │
                ├─ Social login ──→ Dashboard
                │
                └─ Not registered ──→ /register ──→ /otp ──→ Dashboard


Dashboard (Shell Route with Bottom Nav)
    │
    ├── /home/dashboard     ← Tab 1
    ├── /home/colleges      ← Tab 2
    ├── /home/leads         ← Tab 3
    ├── /home/applications  ← Tab 4
    └── /home/billings      ← Tab 5

Profile (Outside Shell Route, no bottom nav)
    │
    ├── /profile/edit
    ├── /profile/password
    ├── /profile/payment-info
    ├── /profile/kyc
    ├── /profile/concerns
    ├── /profile/faq
    ├── /profile/about
    └── /profile/delete
```

---

## 🔑 Architecture Summary (Quick Reference)

| Concern | Decision |
|---|---|
| Architecture pattern | Clean Architecture (feature-first) |
| State management | `flutter_bloc` (BLoC pattern) |
| Dependency injection | `get_it` + `injectable` |
| Navigation | `go_router` (shell route for bottom nav, redirect guards for auth) |
| Networking | `Dio` + `Retrofit` + auth interceptor |
| Local secrets | `flutter_secure_storage` (JWT token) |
| Offline cache | `hive_flutter` (college listings) |
| Payments | `razorpay_flutter` |
| File upload | `file_picker` + multipart Dio |
| Social auth | `google_sign_in`, `flutter_facebook_auth`, `sign_in_with_apple`, `linkedin_login` |
| OTP input | `pinput` |
| Video player | `video_player` + `chewie` |
| Error handling | `Either<Failure, T>` via `dartz` — no exceptions in UI |
| Models | `freezed` + `json_serializable` |
| Testing | `bloc_test` + `mocktail` |

---

## 📦 Bottom Navigation Structure

```dart
enum BottomNavTab { dashboard, colleges, leads, applications, billings }
```

The bottom nav is a persistent `ShellRoute` in go_router. Each tab maintains its own navigation stack independently.

---

## ⚠️ Important Frontend Rules

1. **Never call backend directly from a widget** — always go through BLoC → use case → repository
2. **Commission display defaults to Consultant slab** if member type is unassigned
3. **Aadhaar numbers must be masked** in UI (show XXXX XXXX 1234)
4. **Lead phone/email are null** in Locked tab — never try to display them
5. **Closing date check is client-side** — hide Generate/Copy/Share, show "Closed" label
6. **Wallet negative balance** → show in red everywhere it appears
7. **Revert countdown** is calculated from `revertMarkedAt` timestamp — no backend polling needed for display
8. **Invoice/Credit Note sharing** uses `share_plus` for native sheet, not in-app viewer
9. **Tutorial video sharing** is explicitly disabled in ChewieController
10. **T&C and Privacy Policy** always open in device browser via `url_launcher`
