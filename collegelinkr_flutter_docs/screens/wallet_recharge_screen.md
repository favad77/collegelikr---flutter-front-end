# Screen: Wallet Recharge (Bottom Sheet)

Shown as a `showModalBottomSheet` — not a full screen. Triggered from Dashboard "Add Fund" or Leads page.

---

## Step 1 — Enter Amount

```
┌────────────────────────────────┐
│  Add Funds                  ✕ │
│  Current Balance: ₹4,200       │
│                                │
│  Enter Amount (₹)              │
│  [10000                     ]  │
│                                │
│  💡 Recharge ₹10,000+ to get  │
│     10% extra credit           │
│                                │
│      [Proceed]                 │
└────────────────────────────────┘
```

## Step 2 — Confirmation Sheet

```
┌────────────────────────────────┐
│  Payment Summary            ✕ │
│                                │
│  Recharge Amount:   ₹10,000   │
│  Extra Credit (10%): +₹1,000  │
│  ─────────────────────────    │
│  Total to be Added: ₹11,000   │
│                                │
│  GST will be charged on        │
│  the base amount at checkout.  │
│                                │
│      [Pay via Razorpay]        │
└────────────────────────────────┘
```

## Step 3 — Success Dialog

```
┌────────────────────────────────┐
│  ✓ Payment Successful!         │
│                                │
│  Amount:    ₹10,000 + ₹1,000  │
│  Invoice:   INV-00456          │
│  Method:    UPI                │
│  Date:      12/May/2026 3:45 PM│
│                                │
│      [Done]                    │
└────────────────────────────────┘
```

## Business Rules
- First recharge: no extra credit — don't show tier messaging
- Second+ recharge: show applicable tier based on current recharge amount
- Negative balance: recharge adds arithmetically (e.g., -₹30k + ₹20k = -₹10k)
- On Razorpay failure: dismiss back to Step 1, show error toast
