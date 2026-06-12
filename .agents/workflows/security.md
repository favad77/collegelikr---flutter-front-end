---
description: The CollegeLinkr Flutter Security Guide is a comprehensive frontend security reference written specifically for the Flutter developer responsible for building and maintaining the CollegeLinkr mobile application
---

# CollegeLinkr Flutter Security Guide

---

## Layer 1 — Authentication and Token Management

**Secure token storage:** Never store JWTs in `SharedPreferences` — on rooted devices (common in CollegeLinkr's demographic) it's a plain readable file. Use `flutter_secure_storage`, which uses the Android Keystore and iOS Keychain. Key material never leaves the hardware enclave.

**Storage abstraction:** Create a single `SecureStorage` wrapper class registered as a singleton. Expose only `saveTokens`, `getAccessToken`, `getRefreshToken`, `saveUserId`, and `clearAll`. Nothing else in the codebase touches `flutter_secure_storage` directly.

**Platform config:**
- Android: Set `android:allowBackup="false"` in the manifest to prevent Auto Backup copying encrypted data to Google Drive. Enable `encryptedSharedPreferences: true` in the Android storage options.
- iOS: Use `KeychainAccessibility.first_unlock_this_device` — items are accessible after first unlock but don't migrate to new devices via iCloud Keychain sync.

**Auth interceptor:** A Dio interceptor injects the access token into every request and silently refreshes it on 401. Use an `_isRefreshing` flag and a pending-requests queue to prevent multiple simultaneous refresh calls — only the first 401 triggers a refresh; the rest wait and retry with the new token. On refresh failure, call `clearAll()` and force logout.

**Session timeout:** Use a 15-minute inactivity timer. Wrap the authenticated shell with a `GestureDetector` that resets the timer on any tap, pan, or scale gesture. On timeout, dispatch a `SessionExpired` event to `AuthBloc`.

---

## Layer 2 — Network Security

**Certificate pinning:** TLS alone doesn't stop MITM attacks on shared Wi-Fi. Hardcode the server's SHA-256 certificate fingerprint using `http_certificate_pinning`. Verify the connection during app initialisation — if the check fails, halt and show an error. The fingerprint must come from your backend developer. Plan releases around certificate renewals (every 90 days–2 years); include both current and next fingerprints during the transition window.

**Secure Dio setup:** Set `badCertificateCallback` to always return false (reject bad certs). Set connect and receive timeouts to 30 seconds. Wrap `PrettyDioLogger` in a `kDebugMode` guard so it never runs in release.

**Android:** Add a `network_security_config.xml` that sets `cleartextTrafficPermitted="false"` for all domains including `api.collegelinkr.com`. Reference it in the manifest.

**iOS:** Do not disable App Transport Security. Verify `Info.plist` does not contain `NSAllowsArbitraryLoads: true`. Remove it if present.

---

## Layer 3 — Device Security

**Root/jailbreak detection:** Use `flutter_jailbreak_detection` to check both `jailbroken` and `developerMode` flags before app initialisation in `main()`. If rooted, run a separate `CompromisedDeviceApp` — a full-screen, non-dismissible warning — and return immediately. The main app never runs.

**Screenshot prevention:** Apply `FLAG_SECURE` in native Android `MainActivity` (`WindowManager.LayoutParams.FLAG_SECURE`). Alternatively use the `no_screenshot` plugin. Call `screenshotOff()` on KYC documents, edit profile, payment info, billings, and any screen showing unmasked Aadhaar or PAN. Call `screenshotOn()` in `dispose()`.

**Biometric auth:** Use `local_auth` with `biometricOnly: false` (allows PIN fallback), `stickyAuth: true`, and `useErrorDialogs: true`. Guard payment info and KYC pages behind biometric authentication.

---

## Layer 4 — Data Protection

**Masking:** Never display full sensitive values outside of active data entry. Apply masking utilities everywhere:
- Aadhaar → `XXXX XXXX 5678`
- Bank account → `****4567`
- PAN → `XXXXXX789A`
- Phone → `+91 XXXXXX1234`
- Email → `j***e@domain.com`
- IFSC → `XXXXXXX234`

Use a `MaskedDataTile` widget that requires biometric authentication to reveal the full value, then auto-hides it after 10 seconds.

**Logging:** Use an `AppLogger` class that wraps all log calls inside `assert()`. The Dart compiler strips `assert()` bodies entirely from release builds — the log call literally does not exist in the binary. This is stronger than a `kDebugMode` runtime check. Never log JWTs, refresh tokens, Aadhaar, PAN, bank account numbers, IFSC codes, or full request/response bodies.

**Deep link validation:** Validate the `ref` query parameter on the `/register` route against the regex `^COLKr\d{6}$`. Redirect invalid values to an error page. Never pass unsanitised deep link params to the backend.

---

## Layer 5 — Input Validation and File Security

**Form validators:** Validate all fields client-side before any network call:
- Aadhaar: exactly 12 digits, first digit not 0 or 1
- PAN: `[A-Z]{5}[0-9]{4}[A-Z]` format
- Phone: 10 digits, starts with 6–9
- Password: 8–15 chars, at least one letter, number, and special character
- Email, pincode (6 digits, no leading 0), GST, IFSC (`[A-Z]{4}0[A-Z0-9]{6}`), bank account (9–18 digits) all validated with appropriate regexes

**File uploads:** Before uploading any KYC document, validate: file is not empty, size ≤ 5 MB, extension is in `[pdf, jpg, jpeg, png]`, and magic bytes match the extension (PDF: `%PDF`, JPEG: `0xFF 0xD8 0xFF`, PNG: `0x89 PNG`). Reject on the first failing check with a clear error. Set `withData: true` in the file picker call so bytes are available for the magic byte check. No network request should ever be made with an unvalidated file.

---

## Layer 6 — Build Hardening

**Obfuscation:** Build release binaries with `--obfuscate --split-debug-info=<path>`. Store the debug-info folder securely with the release tag — it's required to decode production crash stack traces. Without it, crashes are undebuggable.

**R8/ProGuard:** Enable `minifyEnabled true` and `shrinkResources true` in the release build config. Add keep rules for Flutter, flutter_secure_storage, and okhttp3. Let R8 strip everything else.

**Debug guards:** Wrap all `PrettyDioLogger` calls, debug widgets, and test endpoints in `kDebugMode`. Never commit hardcoded API keys, test Aadhaar numbers, or test bank account numbers — use environment variables or `.env` files excluded from version control.

---

## Security Testing Plan

| # | Test | Pass Condition |
|---|------|---------------|
| 1 | **Secure storage** — adb into device, read `FlutterSharedPreferences.xml`, search for `eyJ`/`Bearer` | No token visible |
| 2 | **Certificate pinning** — proxy traffic through mitmproxy with its CA installed | App shows network error; no traffic visible |
| 3 | **Root detection** — install on rooted emulator or Magisk device | Blocking warning shown; app does not proceed |
| 4 | **Screenshot** — screenshot a sensitive screen (KYC, billing, payment) | Screenshot is black |
| 5 | **Data masking** — check UI and Logcat for full Aadhaar, PAN, JWT | Masked in UI; nothing in Logcat |
| 6 | **Input validation** — invalid phone, Aadhaar, PAN, password, email, pincode, IFSC | Errors shown; no network request fired |
| 7 | **Magic bytes** — rename a `.txt` to `.pdf`, attempt KYC upload | Rejected immediately; no upload |
| 8 | **Session timeout** — leave app idle 16 minutes | Redirected to login |
| 9 | **Release log check** — install release APK, search Logcat for sensitive strings | Zero results |
| 10 | **Obfuscation** — open release APK in jadx, search source class names | Only `a`, `b`, `c` visible |
| 11 | **Cleartext traffic** — trigger an HTTP request in debug build on Android | `CLEARTEXT not permitted` error |
| 12 | **Deep link tampering** — test invalid/injection `ref` params | All rejected; no crash |

---

## Recommended Tools

- **mitmproxy** — certificate pinning tests (`pip install mitmproxy`)
- **Burp Suite Community** — alternative proxy with richer request manipulation UI
- **jadx** — APK decompiler for obfuscation and hardcoded string checks
- **MobSF** — automated APK security scanner; run via Docker before every release
- **Frida** — runtime hooking to test if pinning/root detection can be bypassed
- **Drozer** — checks for unintended exported Android components

---

## Pre-Release Checklist

**Auth & Tokens**
- [ ] JWTs in `flutter_secure_storage` with `encryptedSharedPreferences: true`
- [ ] `clearAll()` on logout
- [ ] `allowBackup="false"` in manifest; `first_unlock_this_device` on iOS
- [ ] Auth interceptor with token refresh and concurrent-request race guard
- [ ] 15-minute inactivity session timeout

**Network**
- [ ] Certificate pinning active; fingerprint from backend dev; renewal date tracked
- [ ] `badCertificateCallback` returns false
- [ ] Cleartext blocked on Android; ATS not disabled on iOS

**Data Protection**
- [ ] All PII masked in UI; only unmasked during active entry
- [ ] `MaskedDataTile` with biometric reveal and 10-second auto-hide
- [ ] `AppLogger` with `assert()` wrappers; no raw `print()` calls
- [ ] Deep link `ref` validated with regex

**Device Security**
- [ ] Root/jailbreak detection blocks app launch
- [ ] `FLAG_SECURE` on sensitive screens
- [ ] Biometric gate on KYC and payment pages

**Input & Files**
- [ ] All form field validators in place
- [ ] File upload validates size, extension, and magic bytes before any network call

**Build**
- [ ] `--obfuscate --split-debug-info` on release builds; debug-info saved securely
- [ ] `minifyEnabled` and `shrinkResources` true
- [ ] No hardcoded secrets in any file

**Tests Passed**
- [ ] Tests 1–12 above all pass
- [ ] MobSF scan: no critical or high findings

---

> **Scope:** Frontend only. Coordinate with backend on rate limiting, OTP brute-force prevention, AES-256 at-rest encryption, JWT expiry, refresh token rotation, and UIDAI compliance.