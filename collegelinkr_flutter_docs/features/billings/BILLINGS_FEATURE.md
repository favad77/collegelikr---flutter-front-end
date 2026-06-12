# Feature: Billings (`features/billings/`)

Displays all financial records: wallet transactions, paid applications, commissions earned, and refunds processed.

---

## Folder Structure

```
features/billings/
├── data/
│   ├── datasources/
│   │   └── billings_remote_data_source.dart
│   ├── models/
│   │   ├── wallet_transaction_model.dart
│   │   ├── paid_application_model.dart
│   │   ├── commission_model.dart
│   │   └── refund_model.dart
│   └── repositories/
│       └── billings_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── wallet_transaction_entity.dart
│   │   ├── paid_application_entity.dart
│   │   ├── commission_entity.dart
│   │   └── refund_entity.dart
│   ├── repositories/
│   │   └── billings_repository.dart
│   └── usecases/
│       ├── get_wallet_transactions_usecase.dart
│       ├── get_paid_applications_usecase.dart
│       ├── get_commissions_usecase.dart
│       └── get_refunds_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── billings_bloc.dart
    │   ├── billings_event.dart
    │   └── billings_state.dart
    ├── pages/
    │   └── billings_page.dart           ← TabBar with 4 tabs
    └── widgets/
        ├── wallet_transaction_card.dart ← Handles 4 sub-types
        ├── paid_application_card.dart
        ├── commission_card.dart
        ├── refund_card.dart
        ├── invoice_share_button.dart
        ├── credit_note_download_button.dart
        └── payment_info_cta.dart        ← Top section shortcut → Profile > Payment Info
```

---

## BLoC: Events & States

### Events

```dart
abstract class BillingsEvent extends Equatable {}

class BillingsTabLoaded extends BillingsEvent {
  final BillingsTab tab;
  // walletTransaction | paidApplications | commissions | refundProcessed
}

class InvoiceShareRequested extends BillingsEvent {
  final String invoiceUrl;
}

class CreditNoteDownloadRequested extends BillingsEvent {
  final String creditNoteUrl;
}
```

### States

```dart
abstract class BillingsState extends Equatable {}

class BillingsInitial extends BillingsState {}
class BillingsLoading extends BillingsState {}

class WalletTransactionsLoaded extends BillingsState {
  final List<WalletTransactionEntity> transactions;
}

class PaidApplicationsLoaded extends BillingsState {
  final List<PaidApplicationEntity> applications;
}

class CommissionsLoaded extends BillingsState {
  final List<CommissionEntity> commissions;
}

class RefundsLoaded extends BillingsState {
  final List<RefundEntity> refunds;
}

class BillingsError extends BillingsState {
  final String message;
}
```

---

## Wallet Transaction Types & Card Logic

The Wallet Transaction tab renders 4 different card types. Use a sealed class or discriminated union:

```dart
abstract class WalletTransactionEntity extends Equatable {
  final DateTime date;
  final String status;
}

class WalletRechargeTransaction extends WalletTransactionEntity {
  final int baseAmount;          // ex-GST
  final String invoiceNumber;
  // Status: "Account Recharge"
  // CTA: Share Payment Invoice
}

class LeadPickedWalletTransaction extends WalletTransactionEntity {
  final String leadName;
  final double amountPaid;
  final String paymentMethod;   // "Wallet"
  final DateTime pickedDate;
  // Status: "Lead Picked"
}

class LeadPickedOnlineTransaction extends WalletTransactionEntity {
  final String leadName;
  final double amountPaid;       // base, ex-GST
  final String invoiceNumber;
  // Status: "Lead Picked"
  // CTA: Share Invoice
}

class CommissionRefundWalletTransaction extends WalletTransactionEntity {
  final double amountDeducted;
  final String applicationNumber;
  final String creditNoteNumber;
  final String invoiceNumber;
  // Status: "Account Deducted"
  // CTAs: Download Credit Note
}
```

The `WalletTransactionCard` widget checks the runtime type and renders the appropriate layout.

---

## Invoice & Credit Note Sharing

Use `share_plus` for native share sheet:
```dart
await Share.share(
  invoiceUrl,
  subject: 'CollegeLinkr Invoice - ${invoice.number}',
);
```

For PDF download (Credit Note):
```dart
// Download to temp directory, then open
final response = await dio.download(creditNoteUrl, tempPath);
await OpenFilex.open(tempPath);
```

---

## Key Business Rules

### 1. Wallet-Adjusted Refunds vs Account Transfer Refunds
- **Wallet-adjusted** refunds → appear in **Wallet Transaction tab** as `CommissionRefundWalletTransaction`
- **Account transfer** refunds → appear in **Refund Processed tab** as `RefundEntity`
- They are **never** shown in both places

### 2. Pagination / Load More
For production, implement cursor-based pagination. For V1 MVP, load all records with a reasonable server-side limit (e.g., 50 per tab). Add pull-to-refresh on each tab.

### 3. Payment Info CTA
Always visible at the top of the Billings page. Tapping navigates to `Profile > Payment Info` via `context.push('/profile/payment-info')`.

### 4. Date Format
All dates shown as `DD/MM/YYYY`. DateTime shown as `DD/MMM/YYYY HH:MM AM/PM` (e.g., `15/May/2026 03:45 PM`). Use the `intl` package:
```dart
DateFormat('dd/MM/yyyy').format(date)
DateFormat('dd/MMM/yyyy hh:mm a').format(dateTime)
```

---

## Commission Tab Note

The Commission Invoice is generated by Admin when marking an application as "Eligible for Commission". It appears in:
- **Processing tab** (Applications feature) at `paymentInProgress` status
- **Commissions tab** (Billings feature) once payment is completed

The frontend simply renders what the API returns in both places.

---

## Screens Reference

- See [`/screens/billings_screen.md`](../../screens/billings_screen.md)
