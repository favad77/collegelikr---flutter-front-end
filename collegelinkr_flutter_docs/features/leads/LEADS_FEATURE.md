# Feature: Leads (`features/leads/`)

Manages lead browsing (Locked tab), lead purchasing (wallet or Razorpay), lead management (Unlocked tab), wallet recharge, and lead export.

---

## Folder Structure

```
features/leads/
├── data/
│   ├── datasources/
│   │   └── leads_remote_data_source.dart
│   ├── models/
│   │   ├── lead_model.dart
│   │   └── wallet_transaction_model.dart
│   └── repositories/
│       └── leads_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── lead_entity.dart
│   │   └── wallet_entity.dart
│   ├── repositories/
│   │   └── leads_repository.dart
│   └── usecases/
│       ├── get_locked_leads_usecase.dart
│       ├── get_unlocked_leads_usecase.dart
│       ├── pick_lead_usecase.dart
│       ├── recharge_wallet_usecase.dart
│       ├── export_leads_usecase.dart
│       └── apply_lead_filters_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── leads_bloc.dart
    │   ├── leads_event.dart
    │   └── leads_state.dart
    ├── pages/
    │   └── leads_page.dart               ← TabBar: Locked | Unlocked
    └── widgets/
        ├── locked_lead_card.dart         ← Masked phone/email
        ├── unlocked_lead_card.dart       ← Unmasked + contact CTAs
        ├── lead_filter_bottom_sheet.dart ← Multi-select filters
        ├── wallet_balance_chip.dart      ← Shown at top of page
        ├── wallet_recharge_bottom_sheet.dart
        ├── recharge_confirmation_sheet.dart  ← Shows tier, credit breakdown
        ├── contact_action_sheet.dart     ← WhatsApp | Call Now
        └── lead_invoice_icon.dart        ← Tap to download invoice PDF
```

---

## BLoC: Events & States

### Events

```dart
abstract class LeadsEvent extends Equatable {}

class LockedLeadsLoaded extends LeadsEvent {
  final LeadFilters? filters;
}

class UnlockedLeadsLoaded extends LeadsEvent {
  final LeadFilters? filters;
}

class LeadPickRequested extends LeadsEvent {
  final String leadId;
}

class LeadPickConfirmedViaWallet extends LeadsEvent {
  final String leadId;
}

class LeadPickConfirmedViaRazorpay extends LeadsEvent {
  final String leadId;
  final String razorpayPaymentId;
}

class WalletRechargeInitiated extends LeadsEvent {
  final int amount; // rupees
}

class WalletRechargeCompleted extends LeadsEvent {
  final String razorpayPaymentId;
}

class LeadFiltersApplied extends LeadsEvent {
  final LeadFilters filters;
}

class LeadFiltersReset extends LeadsEvent {}

class LeadsSentToEmail extends LeadsEvent {} // export

class LeadPhoneTapped extends LeadsEvent {
  final String leadId;
}

class LeadInvoiceDownloadRequested extends LeadsEvent {
  final String leadId;
}
```

### States

```dart
abstract class LeadsState extends Equatable {}

class LeadsInitial extends LeadsState {}
class LeadsLoading extends LeadsState {}

class LockedLeadsLoaded extends LeadsState {
  final List<LeadEntity> leads;
  final LeadFilters activeFilters;
  final int totalCount;
  final double walletBalance;
}

class UnlockedLeadsLoaded extends LeadsState {
  final List<LeadEntity> leads;
  final LeadFilters activeFilters;
  final int totalCount;
}

class LeadPickInsufficientBalance extends LeadsState {
  final LeadEntity lead;
  final double shortfall;
}

class LeadPickSuccess extends LeadsState {
  final String leadId;
}

class WalletRechargeReady extends LeadsState {
  final int baseAmount;
  final int extraCredit;
  final int totalCredit;
  final String tierLabel;
}

class WalletRechargeSuccess extends LeadsState {
  final int baseAmount;
  final String invoiceNumber;
  final String paymentMethod;
  final DateTime dateTime;
}

class LeadsExportInitiated extends LeadsState {} // email sent
class LeadsError extends LeadsState { final String message; }
```

---

## Lead Entity

```dart
class LeadEntity extends Equatable {
  final String id;
  final String name;
  final String currentLocationCity;
  final String preferredLocationCity;
  final String stream;
  final String subStream;
  final double budget;         // displayed as course fee
  final double costToPick;     // lead purchase price
  final String? phone;         // null/masked in Locked tab
  final String? email;         // null/masked in Locked tab
  final bool isPicked;
  final DateTime? pickedDate;  // Unlocked only
  final String? invoiceNumber; // Unlocked only
}
```

---

## Key Business Rules

### 1. Lead Pick Flow

```
User taps "Pick Lead"
    ↓
Check: walletBalance >= lead.costToPick?
    ↓ YES                          ↓ NO
Deduct from wallet              Show "Insufficient balance" sheet
Move to Unlocked tab            Options: Add Fund | Pay Online (Razorpay)
Create billing card
```

### 2. Wallet Recharge Tier Logic
The first-ever recharge has no bonus. From second onwards, the bonus tier is determined by `firstRechargeAmount` stored on the member record.

```dart
int calculateExtraCredit(int amount, int firstRechargeAmount) {
  // Only applies from 2nd recharge onwards
  // Tier is determined by CURRENT recharge amount, NOT firstRechargeAmount
  if (amount >= 500000) return (amount * 0.50).toInt(); // 50%
  if (amount >= 400000) return (amount * 0.30).toInt(); // 30%
  if (amount >= 300000) return (amount * 0.25).toInt(); // 25%
  if (amount >= 200000) return (amount * 0.20).toInt(); // 20%
  if (amount >= 100000) return (amount * 0.15).toInt(); // 15%
  if (amount >= 10000)  return (amount * 0.10).toInt(); // 10%
  return 0;
}
```

### 3. Lead Slot Limit (3 members per lead)
Backend enforces this. If a pick fails due to slot full, show: "This lead is no longer available."

### 4. Phone Contact Actions
Tapping the phone number on an unlocked card opens a bottom action sheet:
- **WhatsApp**: `url_launcher` → `https://wa.me/91XXXXXXXXXX`
- **Call Now**: `url_launcher` → `tel:+91XXXXXXXXXX`

### 5. Lead Export
`Send All Leads to My Mail` posts to a backend endpoint with the currently active filters. Backend generates the Excel and sends it to the member's registered email. Show a success toast: "Export sent to your registered email."

---

## Filter Model

```dart
class LeadFilters extends Equatable {
  final LeadSortOrder? sortByCost;           // highToLow | lowToHigh
  final LeadSortOrder? sortByBudget;
  final List<String> streams;                // multi-select
  final List<String> subStreams;             // multi-select, stream-dependent
  final List<String> preferredLocations;    // multi-select cities
  final DateTimeRange? pickedDateRange;     // Unlocked only

  int get activeFilterCount {
    int count = 0;
    if (sortByCost != null) count++;
    if (sortByBudget != null) count++;
    count += streams.length;
    count += subStreams.length;
    count += preferredLocations.length;
    if (pickedDateRange != null) count++;
    return count;
  }
}
```

The filter badge on the filter icon shows `activeFilterCount`.

---

## Razorpay Integration

Use `razorpay_flutter` package. After creating an order on the backend:
```dart
Razorpay razorpay = Razorpay();
razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);

razorpay.open({
  'key': 'rzp_live_xxx',
  'order_id': order.id,
  'amount': order.amountPaise,
  'name': 'CollegeLinkr',
  'description': 'Lead Purchase - ${lead.name}',
  'prefill': { 'contact': member.phone, 'email': member.email },
});
```

On success, dispatch `LeadPickConfirmedViaRazorpay` with the payment ID.

---

## Screens Reference

- See [`/screens/leads_screen.md`](../../screens/leads_screen.md)
- See [`/screens/wallet_recharge_screen.md`](../../screens/wallet_recharge_screen.md)
