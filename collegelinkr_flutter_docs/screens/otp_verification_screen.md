# Screen: OTP Verification (`/otp`)

Shared screen for OTP entry — used for login, registration, and forgot password flows.

---

## Query Parameters
- `purpose`: `login` | `register` | `forgotPassword`
- `phone`: the phone number OTP was sent to (displayed masked: +91 XXXXXX5432)

---

## Layout Structure

```
┌────────────────────────────┐
│  ← Back                    │
│                            │
│  Enter OTP                 │
│  Sent to +91 XXXXXX5432   │
│                            │
│  ┌──┐ ┌──┐ ┌──┐ ┌──┐     │
│  │  │ │  │ │  │ │  │     │  ← 6-box pinput
│  └──┘ └──┘ └──┘ └──┘     │
│                            │
│  Resend OTP (28s)          │  ← disabled during countdown
│                            │
│     [Verify OTP]           │
└────────────────────────────┘
```

## Widgets
- `PinPut` (pinput package) — 6 boxes, numeric only, auto-submit on last digit
- Countdown timer — driven by `AuthResendCooldown` state
- Resend button — enabled after 30s

## Business Rules
- Auto-submit on 6th digit entered
- Incorrect OTP → show inline error, clear boxes
- Expired OTP → "OTP expired. Request a new one." + enable Resend immediately
- Multiple OTPs: only the latest is valid

## Navigation After Verify
- `purpose == login` → `/home/dashboard`
- `purpose == register` → `/home/dashboard`
- `purpose == forgotPassword` → `/forgot-password/set-password`
