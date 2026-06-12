# Screen: Login (`/login`)

Default landing screen of the app.

---

## Layout Structure

```
┌────────────────────────────┐
│         App Logo           │
│      CollegeLinkr          │
├────────────────────────────┤
│  [+91] [Phone Number    ]  │  ← Fixed prefix, 10-digit numeric
│                            │
│     [Send OTP Button]      │
├────────────────────────────┤
│         ── OR ──           │
│                            │
│  [Member ID / Email     ]  │
│  [Password          👁 ]   │
│                  Forgot?   │
│     [Login to Dashboard]   │
├────────────────────────────┤
│  New here? Register →      │
├────────────────────────────┤
│  ── Continue with ──       │
│  [G] [f] [in] [🍎]        │
└────────────────────────────┘
```

## Widgets Used
- `PhoneInputField` — +91 prefix locked, numeric only, 10 digits
- `PasswordField` — eye icon toggle
- `SocialLoginButtons` — row of 4 OAuth buttons
- `AppButton` — primary CTA

## BLoC Connections
- `PhoneSubmitted` → check registered → `AuthOtpSent`
- If `AuthOtpSent(isNewUser: true)` → navigate to OTP page with registration intent
- `PasswordLoginRequested` → `AuthAuthenticated` → navigate to `/home/dashboard`
- `SocialLoginRequested` → same flow

## Validation
- Phone: reject non-numeric and length != 10 inline
- Member ID format: COLKr + 6 digits
- Email: valid domain format
- Both identifier and password required — field-level error if either missing

## Navigation
- OTP sent → `/otp?purpose=login&phone=XXXXXXXXXX`
- Unregistered phone → `/otp?purpose=register&phone=XXXXXXXXXX`
- "Register →" → `/register`
- "Forgot?" → `/forgot-password`
- Auth success → `/home/dashboard`
