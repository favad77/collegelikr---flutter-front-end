# Screen: Billings (`/home/billings`)

Bottom nav tab 5. Four-tab financial records view.

---

## Layout Structure

```
┌────────────────────────────────────┐
│  Billings           [Payment Info →]│
│  [Wallet Tx] [Paid Apps] [Comm] [Refunds] │
├────────────────────────────────────┤
│  WALLET TRANSACTION TAB:           │
│                                    │
│  ┌──────────────────────────────┐  │
│  │ Prepaid Top-up               │  │  ← Recharge card
│  │ ₹10,000 + ₹1,000 extra      │
│  │ Date: 12/May/2026            │
│  │ Invoice: INV-00123           │
│  │ Status: Account Recharge     │
│  │ [📤 Share Invoice]           │
│  └──────────────────────────────┘  │
│                                    │
│  ┌──────────────────────────────┐  │
│  │ Lead Picked                  │  │  ← Lead via wallet
│  │ Rahul Sharma                 │
│  │ ₹500  |  Wallet  |  12/May  │
│  │ Status: Lead Picked          │
│  └──────────────────────────────┘  │
│                                    │
│  ┌──────────────────────────────┐  │
│  │ Commission Refund            │  │  ← Wallet deduction
│  │ ₹15,000 deducted             │
│  │ App# CL-00123                │
│  │ Credit Note: CN-00045        │
│  │ Status: Account Deducted     │
│  │ [⬇ Download Credit Note]    │
│  └──────────────────────────────┘  │
│                                    │
│  PAID APPLICATIONS TAB:            │
│  ┌──────────────────────────────┐  │
│  │ Priya Mehta                  │
│  │ App# CL-00123  Invoice#...   │
│  │ Fee Paid: 10/May/2026        │
│  │ [📤 Share] [👁 View App]     │
│  └──────────────────────────────┘  │
│                                    │
│  COMMISSIONS TAB:                  │
│  ┌──────────────────────────────┐  │
│  │ Priya Mehta                  │
│  │ Commission: ₹8,000           │
│  │ Via: Account Transfer        │
│  │ Received: 20/May/2026        │
│  │ Invoice: COM-00089           │
│  │ Status: Payment Completed    │
│  │ [📤 Share Commission Invoice]│
│  └──────────────────────────────┘  │
│                                    │
│  REFUND PROCESSED TAB:             │
│  ┌──────────────────────────────┐  │
│  │ CollegeLinkr                 │
│  │ App# CL-00123                │
│  │ Txn ID: TXN123456            │
│  │ Refund: ₹15,000              │
│  │ Date: 18/May/2026            │
│  │ Credit Note: CN-00046        │
│  │ Status: Refund Processed     │
│  │ [📤 Share Credit Note]       │
│  └──────────────────────────────┘  │
└────────────────────────────────────┘
```

## Key Rules
- "Payment Info →" at top always navigates to `/profile/payment-info`
- Share → `share_plus` native sheet with PDF URL
- Credit Note download → download to temp dir, open with `open_filex`
- Empty states shown per tab if no records
- Date format: `DD/MM/YYYY` for dates, `DD/MMM/YYYY HH:MM AM/PM` for datetimes
