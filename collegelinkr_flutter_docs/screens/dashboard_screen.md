# Screen: Dashboard (`/home/dashboard`)

Post-login landing screen. Accessible via bottom nav tab 1.

---

## Layout Structure

```
┌────────────────────────────────┐
│  CollegeLinkr     🔔  [Avatar] │  ← Top bar
├────────────────────────────────┤
│  [⚠ Revert Alert Banner     ] │  ← Conditional, highest priority
│  [Profile Incomplete Banner  ] │  ← OR KYC Pending banner
├────────────────────────────────┤
│  ┌──────────────┐ ┌──────────┐ │
│  │ ₹ Balance    │ │ Revenue  │ │  ← 2×2 metric cards
│  │ [Add Fund]   │ │          │ │
│  └──────────────┘ └──────────┘ │
│  ┌──────────────┐ ┌──────────┐ │
│  │ Leads Picked │ │ Active   │ │
│  │              │ │ Apps     │ │
│  └──────────────┘ └──────────┘ │
├────────────────────────────────┤
│  Complete Profile (conditional)│
│  [Name] [Email] [Company] Save │
├────────────────────────────────┤
│  Recent Activity               │
│  • Notification 1  12:30 PM   │
│  • Notification 2  Yesterday  │
│  • Notification 3  ...        │
│                    View All → │
├────────────────────────────────┤
│  Tutorial Video                │
│  [▶ Play ──────────────────]   │
├────────────────────────────────┤
│  [Raise Concern]               │
└────────────────────────────────┘
```

## Key Widget Rules

**Metric Cards:**
- Available Balance negative → show in red
- "Add Fund" button opens `WalletRechargeBottomSheet`
- Active Applications shows sub-count: "3 with payment pending"

**Banner Priority (show only highest):**
1. Revert alert (if `activeReverts.isNotEmpty`)
2. KYC pending
3. Profile incomplete

**Tutorial Video:** Chewie player, no sharing, graceful error state.

**Raise Concern:** `showModalBottomSheet` with concern form.

## Navigation
- 🔔 → Notifications page
- Avatar → `/profile`
- "View All" notifications → `/notifications`
- "Raise Concern" success → link to `/profile/concerns`
- "Add Fund" → opens bottom sheet inline
- Bottom nav: Dashboard | Colleges | Leads | Applications | Billings
