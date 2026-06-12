# CollegeLinkr Flutter — Security Guide

> **Scope:** Frontend security only. Backend security is the backend developer's responsibility.
> This doc covers what YOU as the Flutter developer must implement, configure, and test.

---

## 1. Secure Token Storage

### What to do
Never store JWT tokens in `SharedPreferences` — it is plain text readable on rooted devices.

**Always use `flutter_secure_storage`:**

```dart
// lib/core/storage/secure_storage.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  final FlutterSecureStorage _storage;

  SecureStorage(this._storage);

  static const _tokenKey = 'jwt_access_token';
  static const _refreshKey = 'jwt_refresh_token';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _tokenKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: _tokenKey);
  Future<String?> getRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> clearAll() => _storage.deleteAll();
}
```

**Android config** — add to `android/app/src/main/AndroidManifest.xml`:
```xml
<application
  android:allowBackup="false"   <!-- Prevents token backup to Google Drive -->
  ...>
```

**iOS config** — use accessibility option to prevent keychain migration:
```dart
const storage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  ),
  aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ),
);
```

---

## 2. Certificate Pinning (HTTPS Only)

### Why
Prevents man-in-the-middle (MITM) attacks where someone intercepts API calls on the same Wi-Fi. This is critical because CollegeLinkr transmits Aadhaar numbers, PAN numbers, bank account details, and KYC documents.

### Implementation with Dio

```dart
// lib/core/network/dio_client.dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

Dio createSecureDio() {
  final dio = Dio();

  (dio.httpClientAdapter as IOHttpClientAdapter).createHttpClient = () {
    final client = HttpClient();

    client.badCertificateCallback = (cert, host, port) => false; // Reject bad certs

    // Pin your server's certificate SHA-256 fingerprint
    // Get it via: openssl s_client -connect api.collegelinkr.com:443 | openssl x509 -fingerprint -sha256
    client.findProxy = null;

    return client;
  };

  return dio;
}
```

### Better: Use `http_certificate_pinning` or `ssl_pinning_plugin`

```dart
// Check pinning before making requests
final result = await HttpCertificatePinning.check(
  serverURL: 'https://api.collegelinkr.com',
  headerHttp: {},
  sha: SHA.SHA256,
  allowedSHAFingerprints: [
    'AA:BB:CC:...:FF', // Your server cert fingerprint
  ],
  timeout: 60,
);

if (result.contains('CONNECTION_SECURE')) {
  // proceed
} else {
  // Block and show error
}
```

> **Tell your backend dev:** Share the server certificate SHA-256 fingerprint before release. When the certificate renews, you must update and release a new app version — plan for this.

---

## 3. Root / Jailbreak Detection

### Why
On a rooted Android or jailbroken iOS device, `flutter_secure_storage` can be bypassed. Since the app handles KYC docs, bank details, and commission payouts, you should warn users and restrict access.

```dart
// pubspec.yaml
// flutter_jailbreak_detection: ^1.x

import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';

Future<bool> isDeviceCompromised() async {
  bool jailbroken = await FlutterJailbreakDetection.jailbroken;
  bool developerMode = await FlutterJailbreakDetection.developerMode;
  return jailbroken || developerMode;
}

// In main.dart — check before showing app
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (await isDeviceCompromised()) {
    runApp(const CompromisedDeviceWarningApp());
    return;
  }

  configureDependencies();
  runApp(const CollegeLinkrApp());
}
```

**`CompromisedDeviceWarningApp`** — show a full-screen warning:
```
⚠️ Security Warning
This device appears to be rooted or jailbroken.
CollegeLinkr cannot run securely on this device.
Please use an unmodified device to protect your
KYC documents and financial information.
```

---

## 4. Screenshot & Screen Recording Prevention

### Why
Members may have Aadhaar numbers, PAN numbers, bank account details, and commission data on screen. These must not be capturable via screenshots or screen recorders.

**Android:**
```kotlin
// android/app/src/main/kotlin/.../MainActivity.kt
import android.view.WindowManager

override fun onCreate(savedInstanceState: Bundle?) {
  super.onCreate(savedInstanceState)
  window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
}
```

**iOS** — add to `ios/Runner/AppDelegate.swift`:
```swift
// Automatically handled by FLAG_SECURE equivalent on iOS
// Use FlutterSecurePlugin or handle in AppDelegate
```

**Flutter plugin alternative:**
```yaml
no_screenshot: ^1.x
```

```dart
import 'package:no_screenshot/no_screenshot.dart';

// Enable on sensitive screens (KYC, Bank Details, Billings)
await NoScreenshot.instance.screenshotOff();

// Re-enable on non-sensitive screens (optional)
await NoScreenshot.instance.screenshotOn();
```

Apply on: KYC page, Edit Profile, Payment Info, Billings, and any screen showing unmasked Aadhaar/PAN/bank account.

---

## 5. Aadhaar Number Masking in UI

Per UIDAI guidelines, Aadhaar must never be displayed in full in the UI.

```dart
// lib/core/utils/masking_utils.dart

String maskAadhaar(String aadhaar) {
  // Input: "123456789012" → Output: "XXXX XXXX 9012"
  if (aadhaar.length != 12) return aadhaar;
  return 'XXXX XXXX ${aadhaar.substring(8)}';
}

String maskBankAccount(String accountNumber) {
  // Show only last 4 digits
  if (accountNumber.length < 4) return '****';
  return '${'*' * (accountNumber.length - 4)}${accountNumber.substring(accountNumber.length - 4)}';
}

String maskPhone(String phone) {
  // "+91 XXXXXX5432"
  if (phone.length < 4) return phone;
  return '+91 XXXXXX${phone.substring(phone.length - 4)}';
}

String maskEmail(String email) {
  // "r***l@gmail.com"
  final parts = email.split('@');
  if (parts.length != 2) return email;
  final name = parts[0];
  final masked = '${name[0]}${'*' * (name.length - 2)}${name[name.length - 1]}';
  return '$masked@${parts[1]}';
}
```

Use these utilities everywhere the data is displayed. Only show full values during active data entry by the user.

---

## 6. Dio Auth Interceptor — Token Injection & Refresh

```dart
// lib/core/network/auth_interceptor.dart

class AuthInterceptor extends Interceptor {
  final SecureStorage _storage;
  final Dio _dio; // separate Dio instance for refresh calls only

  AuthInterceptor(this._storage, this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.getAccessToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Try refresh
      try {
        final refreshToken = await _storage.getRefreshToken();
        final response = await _dio.post('/auth/refresh', data: {
          'refresh_token': refreshToken,
        });
        final newToken = response.data['access_token'];
        await _storage.saveTokens(
          accessToken: newToken,
          refreshToken: refreshToken!,
        );
        // Retry original request
        err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
        final retried = await _dio.fetch(err.requestOptions);
        handler.resolve(retried);
      } catch (_) {
        // Refresh failed — force logout
        await _storage.clearAll();
        // Emit unauthenticated event via AuthBloc
        handler.reject(err);
      }
    } else {
      handler.next(err);
    }
  }
}
```

---

## 7. Input Validation (Client-Side Defence)

Never rely solely on backend validation. Validate on the client to prevent garbage input and reduce attack surface.

```dart
// lib/core/utils/validators.dart

class Validators {
  static String? aadhaarNumber(String? value) {
    if (value == null || value.isEmpty) return 'Aadhaar number is required';
    if (!RegExp(r'^\d{12}$').hasMatch(value)) return 'Must be exactly 12 digits';
    return null;
  }

  static String? panNumber(String? value) {
    if (value == null || value.isEmpty) return 'PAN number is required';
    if (!RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$').hasMatch(value.toUpperCase())) {
      return 'Invalid PAN format (e.g. ABCDE1234F)';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8 || value.length > 15) return 'Must be 8–15 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(value)) return 'Must contain letters';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Must contain numbers';
    if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Must contain a special character';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Must be exactly 10 digits';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$').hasMatch(value)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? gstNumber(String? value) {
    if (value == null || value.isEmpty) return null; // Optional
    if (!RegExp(r'^[0-9A-Z]{15}$').hasMatch(value.toUpperCase())) {
      return 'GST must be 15 alphanumeric characters';
    }
    return null;
  }

  static String? pincode(String? value) {
    if (value == null || value.isEmpty) return 'Pincode is required';
    if (!RegExp(r'^\d{6}$').hasMatch(value)) return 'Must be exactly 6 digits';
    return null;
  }
}
```

---

## 8. File Upload Security (Client-Side)

Before sending any file to the backend:

```dart
// lib/core/utils/file_validator.dart

class FileValidator {
  static const int maxFileSizeBytes = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
  static const List<String> allowedMimeTypes = [
    'application/pdf',
    'image/jpeg',
    'image/png',
  ];

  static FileValidationResult validate(PlatformFile file) {
    // Size check
    if (file.size > maxFileSizeBytes) {
      return FileValidationResult.error('File size exceeds 5 MB limit');
    }

    // Extension check
    final ext = file.extension?.toLowerCase();
    if (ext == null || !allowedExtensions.contains(ext)) {
      return FileValidationResult.error(
        'Only PDF, JPG, JPEG, PNG files are allowed',
      );
    }

    // Check magic bytes (file header) — don't trust extension alone
    if (file.bytes != null) {
      if (!_hasValidMagicBytes(file.bytes!, ext)) {
        return FileValidationResult.error('File content does not match its extension');
      }
    }

    return FileValidationResult.valid();
  }

  static bool _hasValidMagicBytes(List<int> bytes, String ext) {
    if (bytes.length < 4) return false;
    switch (ext) {
      case 'pdf':
        // PDF magic: %PDF
        return bytes[0] == 0x25 && bytes[1] == 0x50 &&
               bytes[2] == 0x44 && bytes[3] == 0x46;
      case 'jpg':
      case 'jpeg':
        // JPEG magic: FF D8 FF
        return bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF;
      case 'png':
        // PNG magic: 89 50 4E 47
        return bytes[0] == 0x89 && bytes[1] == 0x50 &&
               bytes[2] == 0x4E && bytes[3] == 0x47;
      default:
        return false;
    }
  }
}
```

This magic byte check prevents someone from renaming a malicious file to `.pdf` and uploading it.

---

## 9. Prevent Log Leakage in Production

Never log sensitive data. In release builds, disable all debug logs.

```dart
// lib/core/utils/app_logger.dart

class AppLogger {
  static void log(String message, {Object? error}) {
    // Only log in debug mode
    assert(() {
      debugPrint('[CollegeLinkr] $message');
      if (error != null) debugPrint('[Error] $error');
      return true;
    }());
  }
}
```

Also configure Dio to only log in debug:
```dart
if (kDebugMode) {
  dio.interceptors.add(PrettyDioLogger(
    requestHeader: true,
    requestBody: false, // Never log request bodies — may contain tokens/passwords
    responseBody: false,
  ));
}
```

**Never log:**
- Passwords or OTPs
- JWT tokens
- Aadhaar numbers
- Bank account numbers
- API request/response bodies in production

---

## 10. Obfuscate Release Builds

Obfuscation makes it very hard to reverse-engineer your compiled app.

**Android:**
```bash
# Build with obfuscation
flutter build apk --release \
  --obfuscate \
  --split-debug-info=build/debug-info/android
```

**iOS:**
```bash
flutter build ios --release \
  --obfuscate \
  --split-debug-info=build/debug-info/ios
```

Save the `split-debug-info` folder securely — you need it to decode crash stack traces from production.

Also enable ProGuard rules in `android/app/build.gradle`:
```gradle
buildTypes {
  release {
    minifyEnabled true
    shrinkResources true
    proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
  }
}
```

---

## 11. Deep Link Validation

CollegeLinkr members share WhatsApp links containing their Member ID. These links can be tampered with. Always validate on the backend side, but on the frontend:

```dart
// lib/core/router/route_guards.dart

bool isValidMemberId(String memberId) {
  // Format: COLKr + exactly 6 digits
  return RegExp(r'^COLKr\d{6}$').hasMatch(memberId);
}

// In go_router redirect
redirect: (context, state) {
  final ref = state.uri.queryParameters['ref'];
  if (ref != null && !isValidMemberId(ref)) {
    return '/error?reason=invalid_link';
  }
  return null;
},
```

---

## 12. Session Timeout & Auto-Logout

For a fintech-adjacent app handling commissions and KYC, implement an inactivity timeout.

```dart
// lib/core/session/session_manager.dart

class SessionManager {
  static const Duration _inactivityTimeout = Duration(minutes: 15);
  Timer? _timer;

  void resetTimer(BuildContext context) {
    _timer?.cancel();
    _timer = Timer(_inactivityTimeout, () => _logout(context));
  }

  void _logout(BuildContext context) {
    context.read<AuthBloc>().add(LogoutRequested());
  }

  void dispose() => _timer?.cancel();
}
```

Wrap the shell route with a `GestureDetector` that calls `resetTimer` on any tap/scroll:
```dart
GestureDetector(
  behavior: HitTestBehavior.translucent,
  onTapDown: (_) => sessionManager.resetTimer(context),
  onPanDown: (_) => sessionManager.resetTimer(context),
  child: child,
)
```

---

## 13. Biometric Lock (Optional but Recommended)

For returning users, prompt biometric authentication before showing sensitive sections (Billings, KYC, Bank Details).

```dart
// pubspec: local_auth: ^2.x

import 'package:local_auth/local_auth.dart';

final _auth = LocalAuthentication();

Future<bool> authenticateWithBiometrics() async {
  final canAuth = await _auth.canCheckBiometrics;
  if (!canAuth) return true; // Allow if device has no biometrics

  return await _auth.authenticate(
    localizedReason: 'Confirm your identity to view financial information',
    options: const AuthenticationOptions(
      biometricOnly: false, // Allow PIN fallback
      stickyAuth: true,
    ),
  );
}
```

Trigger this on entry to: Payment Info, Billings, KYC documents page.

---

## 14. Network Security Config (Android)

Prevent cleartext HTTP traffic entirely.

Create `android/app/src/main/res/xml/network_security_config.xml`:
```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
  <base-config cleartextTrafficPermitted="false">
    <trust-anchors>
      <certificates src="system" />
    </trust-anchors>
  </base-config>
  <domain-config cleartextTrafficPermitted="false">
    <domain includeSubdomains="true">api.collegelinkr.com</domain>
  </domain-config>
</network-security-config>
```

Reference it in `AndroidManifest.xml`:
```xml
<application
  android:networkSecurityConfig="@xml/network_security_config"
  ...>
```

---

## 15. App Transport Security (iOS)

In `ios/Runner/Info.plist` — ensure this is NOT present (it allows HTTP):
```xml
<!-- REMOVE THIS if present -->
<key>NSAppTransportSecurity</key>
<dict>
  <key>NSAllowsArbitraryLoads</key>
  <true/>
</dict>
```

iOS enforces HTTPS by default (ATS). Do not disable it.

---

# Security Testing Guide

## How to Test Each Security Measure

---

### Test 1 — Secure Storage Verification

**What to check:** JWT token is not in plain SharedPreferences.

**Steps:**
1. Login to the app
2. On Android emulator, run:
```bash
adb shell
run-as com.collegelinkr.app
cat shared_prefs/FlutterSharedPreferences.xml
```
3. Confirm: no token visible in the XML file
4. Check EncryptedSharedPreferences location:
```bash
ls /data/data/com.collegelinkr.app/shared_prefs/
```
Token should only be in `FlutterSecureStorage` (encrypted) — not readable as plain text.

---

### Test 2 — Certificate Pinning

**What to check:** API calls fail when intercepted by a proxy.

**Steps:**
1. Install [mitmproxy](https://mitmproxy.org/) on your laptop
2. Set Android emulator/device proxy to your laptop's IP + mitmproxy port
3. Install mitmproxy's certificate on the device
4. Run the app and try to login or load colleges
5. **Expected result:** App shows a network error or security error — API calls are NOT visible in mitmproxy
6. **Failure:** If API requests and responses are visible in mitmproxy, pinning is not working

Tools: mitmproxy, Burp Suite Community Edition, Charles Proxy

---

### Test 3 — Root Detection

**Steps:**
1. Use a rooted Android emulator (Android Studio AVD with root enabled) or Magisk-rooted device
2. Install and run the app
3. **Expected:** App shows "Compromised Device" warning screen and does not proceed
4. **Failure:** App runs normally on a rooted device

---

### Test 4 — Screenshot Prevention

**Steps:**
1. Navigate to KYC page, Payment Info, or Billings
2. Press the Android screenshot button (Volume Down + Power)
3. **Expected:** Screenshot shows a black/blank screen — not the app content
4. **Failure:** Screenshot captures the actual screen content

On iOS, the screen should also appear black in the app switcher for FLAG_SECURE-equivalent screens.

---

### Test 5 — Aadhaar/PAN Masking

**Steps:**
1. Submit KYC documents
2. Navigate to Profile > KYC Documents (verified state)
3. **Expected:** Aadhaar shown as `XXXX XXXX 9012`, not `123456789012`
4. Check Profile > Payment Info > Bank Account
5. **Expected:** Account number shown as `****4567`
6. Open Logcat in Android Studio and filter by your app's tag
7. **Expected:** No Aadhaar or PAN numbers appear in logs

---

### Test 6 — Input Validation Testing

Test each field with malicious/invalid input:

| Field | Test Input | Expected Result |
|---|---|---|
| Phone | `abc1234567` | Inline error — letters rejected |
| Phone | `98765` | Inline error — too short |
| Aadhaar | `12345` | Error — must be 12 digits |
| Aadhaar | `abcd12345678` | Error — numeric only |
| PAN | `ABCDE12345` | Error — wrong format |
| Password | `12345678` | Error — no letters/special chars |
| Password | `abc` | Error — too short |
| Email | `favad@` | Error — invalid format |
| Pincode | `1234` | Error — must be 6 digits |
| File upload | Rename `.exe` to `.pdf` | Error — magic byte mismatch |
| File upload | 6 MB PDF | Error — exceeds 5 MB |

---

### Test 7 — File Magic Byte Validation

**Steps:**
1. Take any file (e.g., a `.txt` or `.exe`)
2. Rename it to `document.pdf`
3. Try to upload it in the KYC section
4. **Expected:** App shows "File content does not match its extension" error
5. **Failure:** File is accepted and uploaded

---

### Test 8 — Session Timeout

**Steps:**
1. Login to the app
2. Leave the app open without touching it for 15+ minutes
3. Come back and tap anywhere
4. **Expected:** App shows login screen or biometric prompt
5. **Failure:** App is still fully usable without re-authentication

---

### Test 9 — Production Log Check

**Steps:**
1. Build a release APK: `flutter build apk --release`
2. Install on device and connect to Android Studio Logcat
3. Login, navigate through KYC, Billings, etc.
4. Filter Logcat to your app's package
5. **Expected:** No sensitive data (tokens, Aadhaar, PAN, passwords) in logs
6. **Failure:** Any of the above appear in Logcat output

---

### Test 10 — Obfuscation Check

**Steps:**
1. Build release APK with obfuscation
2. Download [jadx](https://github.com/skylot/jadx) — a free APK decompiler
3. Open the APK in jadx
4. Try to find class names like `AuthBloc`, `KycRepository`, `SecureStorage`
5. **Expected:** Class names are replaced with `a`, `b`, `c` etc. — unreadable
6. **Failure:** Clear class/method names are visible in decompiled code

---

### Test 11 — Cleartext Traffic Block

**Steps:**
1. Try to make a request to `http://` (not `https://`) in debug
2. **Expected:** Android throws `java.io.IOException: CLEARTEXT communication not permitted`
3. Confirm in Network Security Config that no cleartext is permitted

---

### Test 12 — Deep Link Tampering

**Steps:**
1. Generate a valid application link from the app
2. Manually modify the `ref` parameter to an invalid value: `?ref=INVALID123`
3. Open the modified link
4. **Expected:** App shows an error or redirects to an error page
5. Test with SQL-like strings: `?ref=COLKr'; DROP TABLE members; --`
6. **Expected:** Rejected by the regex validator client-side

---

## Recommended Security Testing Tools

| Tool | Purpose | Free? |
|---|---|---|
| [mitmproxy](https://mitmproxy.org/) | MITM proxy to test certificate pinning | Yes |
| [Burp Suite Community](https://portswigger.net/burp/communitydownload) | Intercept and modify HTTPS traffic | Yes |
| [jadx](https://github.com/skylot/jadx) | Decompile APK to check obfuscation | Yes |
| [MobSF](https://mobsf.github.io/docs/) | Automated mobile security scanner | Yes |
| [apktool](https://apktool.org/) | Decode APK resources | Yes |
| Android Studio Logcat | Check for log leakage | Built-in |
| [Frida](https://frida.re/) | Dynamic instrumentation — bypass checks | Yes |
| [Drozer](https://github.com/WithSecureLabs/drozer) | Android attack surface analysis | Yes |

---

## MobSF — Quickest Automated Scan

MobSF (Mobile Security Framework) gives you a full security report in minutes.

```bash
# Run MobSF via Docker
docker pull opensecurity/mobile-security-framework-mobsf
docker run -it --rm -p 8000:8000 opensecurity/mobile-security-framework-mobsf

# Open http://localhost:8000
# Upload your release APK
# Get a full security score with issues listed
```

MobSF checks for: hardcoded secrets, insecure permissions, exported components, cleartext traffic, weak crypto, and more.

---

## Security Checklist Before Release

```
Auth & Tokens
  [ ] JWT stored in flutter_secure_storage (not SharedPreferences)
  [ ] Token cleared on logout (storage.deleteAll())
  [ ] allowBackup="false" in AndroidManifest
  [ ] Session auto-timeout after 15 minutes inactivity

Network
  [ ] Certificate pinning implemented and tested via mitmproxy
  [ ] Network Security Config blocks cleartext HTTP (Android)
  [ ] ATS not disabled in Info.plist (iOS)
  [ ] All API calls use HTTPS only

Data Protection
  [ ] Aadhaar shown as XXXX XXXX XXXX in all UI
  [ ] Bank account numbers masked (****4567)
  [ ] No sensitive data in Logcat (production build tested)
  [ ] Screenshot/screen recording disabled on sensitive screens

Device Security
  [ ] Root/jailbreak detection implemented
  [ ] Compromised device shows blocking warning screen
  [ ] Biometric lock on Payment Info and KYC pages (if implemented)

Input & Files
  [ ] All form fields have client-side regex validation
  [ ] File upload checks: size (5MB), extension, magic bytes
  [ ] Deep link ref parameter validated against COLKrXXXXXX format

Build
  [ ] Release build uses --obfuscate flag
  [ ] split-debug-info saved securely for crash decoding
  [ ] ProGuard/R8 enabled on Android
  [ ] kDebugMode guards around all logging

Testing Done
  [ ] mitmproxy test passed (certificate pinning blocks proxy)
  [ ] Root detection tested on emulator
  [ ] Screenshot test passed (black screen on capture)
  [ ] MobSF scan completed with no critical/high issues
  [ ] Jadx decompile shows obfuscated class names
  [ ] All 12 security tests from this doc passed
```

---

*This document covers frontend security only. Coordinate with your backend developer on: API rate limiting, OTP abuse prevention, server-side KYC document encryption (AES-256), JWT expiry policy, and UIDAI Aadhaar handling compliance.*
