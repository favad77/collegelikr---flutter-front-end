# Screen: KYC Documents (`/profile/kyc`)

Also embedded as a section on the Dashboard until mandatory docs are verified.

---

## Layout Structure (Standalone Page)

```
┌────────────────────────────────┐
│  ← Back      KYC Documents     │
│                                │
│  Mandatory Documents           │
│  ┌──────────────────────────┐  │
│  │ Aadhaar Card   [Awaiting]│  │  ← Status badge
│  │ XXXX XXXX 1234           │  │  ← Masked number
│  │ aadhaar_doc.pdf          │
│  │ [View] (no re-upload)    │  │
│  └──────────────────────────┘  │
│                                │
│  ┌──────────────────────────┐  │
│  │ PAN Card        [Error]  │  │
│  │ ⚠ "Document unreadable"  │  │  ← Rejection reason
│  │ [ABCDE1234F           ]  │  │
│  │ [📎 Re-upload Document]  │  │
│  └──────────────────────────┘  │
│                                │
│      [Get Verified]            │  ← Only active if both docs ready
│                                │
│  Optional Documents            │
│  ┌──────────────────────────┐  │
│  │ GST Number    [Not Added]│  │
│  │ [               ]        │  │
│  │ [📎 Upload Document]     │  │
│  └──────────────────────────┘  │
│  ... CIN, TAN same pattern ... │
└────────────────────────────────┘
```

## Status Badge Colours
- Not Added → grey
- Awaiting Review → amber / orange
- Error → red (show rejection reason below badge)
- Verified → green

## Upload States by Status

| Status | Upload Controls | Action Available |
|---|---|---|
| Not Added | File picker enabled | Upload + submit |
| Awaiting Review | Disabled | None — tooltip shown |
| Error | File picker re-enabled | Re-upload + resubmit |
| Verified | Read-only | View/download only |

## Dashboard Inline KYC Section
When shown on Dashboard (before mandatory docs verified), it's a condensed version of the above. Tapping "View KYC" navigates to this full screen.

## Validated Number Fields
- Aadhaar: masked display (XXXX XXXX XXXX), but entry is 12 digits
- PAN: full display (ABCDE1234F format)
- Optional docs: shown with format hint in placeholder

## Verified State (Post-verification, in Profile)
Once both Aadhaar + PAN are `Verified`:
- KYC removed from Dashboard
- In Profile, documents shown as read-only tiles with document number + file name + download icon
- No edit possible — change requires Concern Ticket to Admin
