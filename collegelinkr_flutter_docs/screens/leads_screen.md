# Screen: Leads (`/home/leads`)

Bottom nav tab 3. Manage lead discovery and purchases.

---

## Layout Structure

```
┌────────────────────────────────┐
│  Leads              [Add Fund] │
│  Wallet: ₹4,200                │
│  [🔍 Search...  ] [🔽 Filter 2]│
├────────────────────────────────┤
│  [Locked (48)]  [Unlocked (12)]│
├────────────────────────────────┤
│  LOCKED TAB:                   │
│  ┌──────────────────────────┐  │
│  │ Rahul Sharma             │  │
│  │ 📍 Pune → Delhi          │  │
│  │ Stream: Engineering      │  │
│  │ Sub: Computer Science    │  │
│  │ Budget: ₹80,000          │  │
│  │ Cost: ₹500    [Pick Lead]│  │
│  └──────────────────────────┘  │
│                                │
│  UNLOCKED TAB:                 │
│  ┌──────────────────────────┐  │
│  │ Rahul Sharma             │  │
│  │ 📞 +91 98765 43210 [📋]  │  ← Unmasked + copy
│  │ ✉ rahul@email.com  [📋]  │
│  │ ... same fields ...      │  │
│  │ [📄] Picked: 12/May/2026 │  ← Invoice icon
│  └──────────────────────────┘  │
│  [Send All Leads to My Mail]   │
└────────────────────────────────┘
```

## Pick Lead Flow
1. Tap "Pick Lead"
2. Sufficient balance → confirm dialog → deduct from wallet → move to Unlocked
3. Insufficient → bottom sheet: "Add Fund" | "Pay ₹500 Online" (Razorpay)

## Filter Bottom Sheet
- Lead Cost Sort: High to Low / Low to High
- Lead Budget Sort: High to Low / Low to High
- Stream: Multi-select chips
- Sub-stream: Multi-select, depends on selected streams
- Preferred Location: Multi-select city chips
- (Unlocked only) Picked Date Range: date range picker
- Filter count badge shown on filter icon

## Contact Actions (Unlocked, Phone tap)
Bottom action sheet:
- WhatsApp → `https://wa.me/91XXXXXXXXXX`
- Call Now → `tel:+91XXXXXXXXXX`

## Export
- "Send All Leads to My Mail" → sends Excel to registered email
- Uses currently active filters
