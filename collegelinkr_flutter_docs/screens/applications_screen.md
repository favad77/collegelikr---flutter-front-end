# Screen: Applications (`/home/applications`)

Bottom nav tab 4. Four-tab view tracking student application lifecycle.

---

## Layout Structure

```
┌────────────────────────────────────────────┐
│  Applications                              │
│  [Apps(8)] [Processing(3)] [Conflict(1)] [Revert(2)] │
├────────────────────────────────────────────┤
│  APPLICATIONS TAB:                         │
│  Filter: [All] [In Progress] [Action Req.] [Completed] │
│  ┌──────────────────────────────────────┐  │
│  │ Priya Mehta               In Progress│  │
│  │ IIM Bangalore | MBA | Marketing      │
│  │ 📞 +91 xxx  ✉ xxx   App# CL-00123 📋│
│  │ [View App] [Payment Link] [Share]    │
│  │ [Need Expert Help?]                  │
│  └──────────────────────────────────────┘  │
│                                            │
│  PROCESSING TAB:                           │
│  ┌──────────────────────────────────────┐  │
│  │ Priya Mehta             In Review    │
│  │ App# CL-00123                        │
│  │ Receipt: 12/May/2026                 │
│  │ fee_receipt.pdf  (2.1 MB)            │
│  │ [Need Expert Help?]                  │
│  └──────────────────────────────────────┘  │
│                                            │
│  CONFLICT TAB:                             │
│  ┌──────────────────────────────────────┐  │
│  │ Priya Mehta               Conflict   │
│  │ Rejected: 15/May/2026                │
│  │ Reason: Receipt submitted by another │
│  └──────────────────────────────────────┘  │
│                                            │
│  REVERT TAB:                               │
│  ┌──────────────────────────────────────┐  │
│  │ Priya Mehta                 Revert   │
│  │ Amount: ₹15,000                      │
│  │ Reason: Student Reverted Admission   │
│  │ ⏰ 4 days remaining                  │
│  │ [Return Commission]                  │
│  └──────────────────────────────────────┘  │
└────────────────────────────────────────────┘
```

## Tab Details

### Applications Tab
- Status filter chips at top
- "Completed" status → shows "Upload Fee Receipt" button
- Receipt upload: PDF/JPG/PNG, max 5MB, one file
- On upload → card moves to Processing tab

### Processing Tab
- Status filter: In Review | Initiated to College | Payment In Progress
- All cards show Expert Help CTA

### Conflict Tab
- Read-only, no member actions
- Shows rejection reason clearly

### Revert Tab
- Countdown badge on each card
- "Return Commission" → opens `ReturnCommissionBottomSheet`
  - Option A: Adjust Wallet Amount
  - Option B: Account Transfer (Transaction ID, Date, Amount)

## Expert Help Bottom Sheet
```
Account Manager: Rajesh Kumar
📞 +91 98765 00001
✉ rajesh@collegelinkr.com
```
If no expert assigned → "No expert assigned yet. Please raise a concern for assistance."
