# Screen: Registration (`/register`)

Full registration form for new members.

---

## Layout Structure

```
┌────────────────────────────┐
│  ← Back    Create Account  │
├────────────────────────────┤
│  Full Name              *  │
│  [                      ]  │
│                            │
│  Phone Number           *  │
│  [+91] [             ] ✓  │  ← OTP verified inline
│                            │
│  Email ID               *  │
│  [                 ] [OTP] │  ← OTP verified inline
│                            │
│  Password               *  │
│  [                    👁 ] │
│                            │
│  Confirm Password       *  │
│  [                    👁 ] │
│                            │
│  By continuing, you agree  │
│  [T&C] and [Privacy Policy]│
│                            │
│      [Enter Dashboard]     │
└────────────────────────────┘
```

## Validation Rules

| Field | Rule |
|---|---|
| Full Name | 3–150 chars, alpha + special chars only |
| Phone | 10 numeric digits. OTP verification required. |
| Email | Valid format. OTP verification required. |
| Password | 8–15 chars, alpha + numeric + special |
| Confirm Password | Must match Password |

## OTP Verification Flow (Inline)
- After entering phone → auto-trigger OTP send
- Show inline OTP input below the field with 30s countdown
- Same for email — show OTP field inline on focus-out or button tap
- Field shows ✓ checkmark once OTP verified

## BLoC Events
- `RegistrationFormSubmitted` → validate all → create account → navigate to `/home/dashboard`

## Navigation
- Success → `/home/dashboard`
- T&C / Privacy Policy → `url_launcher` (device browser)
