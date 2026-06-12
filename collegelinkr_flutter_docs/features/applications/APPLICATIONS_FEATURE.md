# Feature: Applications (`features/applications/`)

Tracks student applications across 4 tabs: Applications, Processing, Conflict, and Revert.

---

## Folder Structure

```
features/applications/
├── data/
│   ├── datasources/
│   │   └── applications_remote_data_source.dart
│   ├── models/
│   │   ├── application_model.dart
│   │   └── revert_model.dart
│   └── repositories/
│       └── applications_repository_impl.dart
│
├── domain/
│   ├── entities/
│   │   ├── application_entity.dart
│   │   └── revert_entity.dart
│   ├── repositories/
│   │   └── applications_repository.dart
│   └── usecases/
│       ├── get_applications_usecase.dart
│       ├── get_processing_applications_usecase.dart
│       ├── get_conflict_applications_usecase.dart
│       ├── get_revert_applications_usecase.dart
│       ├── upload_fee_receipt_usecase.dart
│       ├── generate_payment_link_usecase.dart
│       └── submit_revert_refund_usecase.dart
│
└── presentation/
    ├── bloc/
    │   ├── applications_bloc.dart
    │   ├── applications_event.dart
    │   └── applications_state.dart
    ├── pages/
    │   └── applications_page.dart    ← TabBar with 4 tabs
    └── widgets/
        ├── application_card.dart
        ├── processing_card.dart
        ├── conflict_card.dart
        ├── revert_card.dart
        ├── fee_receipt_upload_widget.dart
        ├── expert_help_bottom_sheet.dart
        ├── payment_link_share_sheet.dart
        └── return_commission_bottom_sheet.dart
```

---

## BLoC: Events & States

### Events

```dart
abstract class ApplicationsEvent extends Equatable {}

class ApplicationsTabLoaded extends ApplicationsEvent {
  final ApplicationsTab tab; // applications | processing | conflict | revert
}

class ApplicationsFilterApplied extends ApplicationsEvent {
  final ApplicationStatus? status; // for Applications tab filter
}

class ProcessingFilterApplied extends ApplicationsEvent {
  final ProcessingStatus? status;
}

class FeeReceiptUploadRequested extends ApplicationsEvent {
  final String applicationId;
  final String filePath;
}

class PaymentLinkGenerateRequested extends ApplicationsEvent {
  final String applicationId;
}

class ExpertHelpRequested extends ApplicationsEvent {
  final String applicationId;
}

class RevertWalletAdjustRequested extends ApplicationsEvent {
  final String revertId;
}

class RevertAccountTransferSubmitted extends ApplicationsEvent {
  final String revertId;
  final String transactionId;
  final DateTime paymentDate;
  final double refundAmount;
}
```

### States

```dart
abstract class ApplicationsState extends Equatable {}

class ApplicationsInitial extends ApplicationsState {}
class ApplicationsLoading extends ApplicationsState {}

class ApplicationsLoaded extends ApplicationsState {
  final List<ApplicationEntity> applications;
  final ApplicationStatus? activeFilter;
}

class ProcessingLoaded extends ApplicationsState {
  final List<ApplicationEntity> processingApps;
  final ProcessingStatus? activeFilter;
}

class ConflictLoaded extends ApplicationsState {
  final List<ApplicationEntity> conflictApps;
}

class RevertLoaded extends ApplicationsState {
  final List<RevertEntity> reverts;
}

class FeeReceiptUploaded extends ApplicationsState {
  final String applicationId;
}

class PaymentLinkGenerated extends ApplicationsState {
  final String applicationId;
  final String paymentLink;
}

class RevertRefundSubmitted extends ApplicationsState {}
class ApplicationsError extends ApplicationsState { final String message; }
```

---

## Application Entity

```dart
class ApplicationEntity extends Equatable {
  final String id;
  final String applicationNumber;
  final String leadName;
  final String collegeName;
  final String stream;
  final String subStream;
  final String phone;
  final String email;
  final ApplicationStatus status;
  final DateTime createdAt;

  // Processing tab fields
  final DateTime? receiptSubmittedDate;
  final String? receiptFileName;
  final int? receiptFileSize;
  final ProcessingStatus? processingStatus;

  // Conflict tab fields
  final DateTime? receiptRejectedDate;
  final String? conflictReason;

  // Expert help
  final ExpertEntity? assignedExpert;
}

enum ApplicationStatus { inProgress, actionRequired, completed }
enum ProcessingStatus { inReview, initiatedToCollege, paymentInProgress }
```

---

## Revert Entity

```dart
class RevertEntity extends Equatable {
  final String id;
  final String applicationNumber;
  final String studentName;
  final String collegeName;
  final String stream;
  final String subStream;
  final double amountToRevert;
  final String reason;
  final DateTime revertMarkedAt;   // Admin timestamp — countdown starts here
  final RevertStatus status;

  int get daysRemaining {
    final deadline = revertMarkedAt.add(const Duration(days: 7));
    return deadline.difference(DateTime.now()).inDays.clamp(0, 7);
  }
}

enum RevertStatus { revert, inReview, error, refundReceived }
```

---

## Key Business Rules

### 1. Application Card Creation Trigger
An application card appears **only when** the student has:
1. Registered on the Student Dashboard via the member's link
2. Verified **both** email AND phone

This is backend-driven. The member app just renders what the API returns.

### 2. Application Status Flow

```
In Progress
    ↓ (member clicks "Need Expert Help?")
Action Required
    ↓ (student completes form + payment)
Completed → Member can upload Fee Receipt
    ↓
→ Card moves to Processing tab
```

### 3. Fee Receipt Upload
Only available when status is `completed`. After upload, the card disappears from the Applications tab and appears in Processing with `inReview` status.

Use `file_picker` for file selection. Validate: PDF/JPG/PNG, max 5MB, one file only.

### 4. Processing → Conflict Transition
Driven entirely by Admin action. The member app should poll (or use FCM push notifications, V2 scope) to update the tab. For V1, a pull-to-refresh on each tab is sufficient.

### 5. Revert 7-Day Countdown
Display the countdown dynamically in the `RevertCard`. The `daysRemaining` getter on `RevertEntity` computes this in real time.

The Dashboard's `DashboardBloc` independently fetches active reverts and shows the day-specific banner. Use the same messages from the PRD section 4.7.4.

### 6. Return Commission Options

**Option A — Adjust Wallet Amount:**
- Check `walletBalance >= amountToRevert`
- If insufficient, show shortfall and prompt to Add Fund first
- Confirm → POST `/reverts/{revertId}/adjust-wallet`
- Status → `refundReceived`

**Option B — Account Transfer:**
- Show form: Transaction ID (text), Payment Date (date picker), Refund Amount (pre-filled, non-editable)
- Submit → POST `/reverts/{revertId}/account-transfer`
- Status → `inReview`
- If Admin rejects: status → `error` with reason shown; member can Re-submit or switch to Wallet Adjust

### 7. Auto-Deduction (Day 0+)
This is triggered by the Admin/backend. From the frontend perspective, the wallet balance simply goes negative. The `DashboardBloc` will show the negative balance in red on the metric card.

---

## Fee Receipt Upload → Processing Flow

```dart
// In ApplicationsBloc
on<FeeReceiptUploadRequested>((event, emit) async {
  emit(ApplicationsLoading());
  final result = await uploadFeeReceiptUseCase(
    UploadFeeReceiptParams(
      applicationId: event.applicationId,
      filePath: event.filePath,
    ),
  );
  result.fold(
    (failure) => emit(ApplicationsError(failure.message)),
    (_) => emit(FeeReceiptUploaded(event.applicationId)),
  );
  // After upload, reload Applications tab — card should have moved to Processing
  add(ApplicationsTabLoaded(ApplicationsTab.applications));
});
```

---

## Screens Reference

- See [`/screens/applications_screen.md`](../../screens/applications_screen.md)
