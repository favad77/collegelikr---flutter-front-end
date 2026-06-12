# Screen: Profile (`/profile`)

Accessible via avatar icon in top bar. Menu of all profile sections.

---

## Layout Structure

```
┌────────────────────────────────┐
│  ← Back          Profile       │
│                                │
│  ┌──────────────────────────┐  │
│  │  [Avatar]  Favad T.      │  │
│  │  COLKr482931  [📋]       │  │
│  └──────────────────────────┘  │
│                                │
│  ▸ Edit Profile                │
│  ▸ Update Password             │
│  ▸ Payment Info                │
│  ─────────────────────         │
│  ▸ KYC Documents  (badge?)     │  ← Only if docs pending/error
│  ─────────────────────         │
│  ▸ Concern Tickets             │
│  ▸ FAQ                         │
│  ─────────────────────         │
│  ▸ About Us                    │
│  ▸ Terms & Conditions          │  ← url_launcher
│  ▸ Privacy Policy              │  ← url_launcher
│  ▸ Rate Us                     │  ← Play Store / App Store
│  ▸ Share App                   │  ← Copy link to clipboard
│  ─────────────────────         │
│  ▸ Delete Account              │
│  ▸ Logout                      │
└────────────────────────────────┘
```

---

# Screen: Edit Profile (`/profile/edit`)

```
┌────────────────────────────────┐
│  ← Back        Edit Profile    │
│                                │
│  [Avatar Circle]  [Change]     │
│                                │
│  Full Name *                   │
│  [Favad Thottathil          ]  │
│                                │
│  Member ID                     │
│  [COLKr482931           📋]    │  ← Greyed out
│                                │
│  Email ID                      │
│  [favad@email.com           ]  │  ← Greyed if verified
│                                │
│  Phone Number                  │
│  [+91 98765 43210           ]  │  ← Greyed if verified
│                                │
│  WhatsApp Number               │
│  [+91 98765 43210           ]  │
│  ☑ Same as phone number        │
│                                │
│      [Update Profile]          │
└────────────────────────────────┘
```

---

# Screen: Update/Set Password (`/profile/password`)

```
┌────────────────────────────────┐
│  ← Back      Update Password   │
│                                │
│  New Password               *  │
│  [                        👁 ] │
│                                │
│  Confirm Password           *  │
│  [                        👁 ] │
│                                │
│      [Update Password]         │
└────────────────────────────────┘
```
Set Password flow (no existing password): same but with label "Set Password".
On success → logout → navigate to `/login`.

---

# Screen: Payment Info (`/profile/payment-info`)

```
┌──────────────────────────────────┐
│  ← Back        Payment Info      │
│  [Bank Account] [Invoice Info]   │
├──────────────────────────────────┤
│  BANK ACCOUNT TAB:               │
│  ┌────────────────────────────┐  │
│  │ ⭐ HDFC Bank (Primary)     │  │
│  │ A/C: ****4567              │
│  │ IFSC: HDFC0001234          │
│  │ Branch: MG Road             │
│  │ [Edit]  [Delete]           │
│  └────────────────────────────┘  │
│  ┌────────────────────────────┐  │
│  │ SBI Savings                │
│  │ A/C: ****8901              │
│  │ [Set Primary] [Edit] [Del] │
│  └────────────────────────────┘  │
│  [+ Add more Bank Details]       │
│                                  │
│  INVOICE INFO TAB:               │
│  Name *        [Favad T.      ]  │
│  Address 1 *   [123 Main St.  ]  │
│  Address 2 *   [Near Market   ]  │
│  Pincode *     [682001        ]  │
│  City          [Ernakulam     ]  │  ← Auto-filled, locked
│  State         [Kerala        ]  │  ← Auto-filled, locked
│  Country       [India         ]  │  ← Always locked
│                                  │
│      [Save Invoice Info]         │
└──────────────────────────────────┘
```

---

# Screen: Delete Account (`/profile/delete`)

```
┌────────────────────────────────┐
│  ← Back       Delete Account   │
│                                │
│  Why are you leaving?          │
│                                │
│  Q1: [Single-select options ▼] │
│  Q2: [Single-select options ▼] │
│  Q3: [Single-select options ▼] │
│  Q4: [Single-select options ▼] │
│  Q5: [Single-select options ▼] │
│                                │
│  (If "Other" selected:)        │
│  [Tell us more...           ]  │
│                                │
│  Type "DELETE" to confirm:     │
│  [                          ]  │
│                                │
│  ☐ I understand this action    │
│    is permanent and cannot     │
│    be undone.                  │
│                                │
│    [Delete My Account]         │
└────────────────────────────────┘
```

Confirmation dialog on submit:
- "Yes, Delete Permanently" → delete + logout + `/login`
- "No, keep my account" → dismiss

---

# Screen: Concern Tickets (`/profile/concerns`)

```
┌────────────────────────────────┐
│  ← Back      Concern Tickets   │
│                                │
│  ┌──────────────────────────┐  │
│  │ #TKT-00123    12/05/2026 │
│  │ Status: Open             │
│  │ [▼ Expand]               │
│  │                          │
│  │ Type: Commission         │
│  │ Comment: My commission   │
│  │ for App CL-00123 has not │
│  │ been processed...        │
│  │ Document: receipt.pdf    │
│  └──────────────────────────┘  │
│                                │
│  ┌──────────────────────────┐  │
│  │ #TKT-00098    05/04/2026 │
│  │ Status: Resolved         │
│  └──────────────────────────┘  │
└────────────────────────────────┘
```

- Status colours: Open → amber, Resolved → green, Rejected → red
- No action available on Resolved/Rejected — must raise new concern
